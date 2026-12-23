#include "FocusTracker.h"

#include <QCoreApplication>
#include <QFocusEvent>
#include <QKeyEvent>
#include <QQuickItem>
#include <QQuickWindow>
#include <QTimer>

#include <algorithm>

namespace {

constexpr qreal kRevealMargin = 16;
constexpr qreal kArrowStep = 40;
constexpr qreal kPageOverlap = 0.1;

bool isFlickable(const QObject *object)
{
    return object->inherits("QQuickFlickable");
}

// Views move their current item into sight themselves and use the arrows to change it.
bool isItemView(const QObject *object)
{
    return object->inherits("QQuickItemView");
}

struct Axis
{
    const char *position;
    const char *origin;
    const char *size;
    const char *startMargin;
    const char *endMargin;
};

constexpr Axis kVertical{"contentY", "originY", "contentHeight", "topMargin", "bottomMargin"};
constexpr Axis kHorizontal{"contentX", "originX", "contentWidth", "leftMargin", "rightMargin"};

qreal minPosition(const QQuickItem *flickable, const Axis &axis)
{
    return flickable->property(axis.origin).toReal() - flickable->property(axis.startMargin).toReal();
}

qreal maxPosition(const QQuickItem *flickable, const Axis &axis, qreal viewSize)
{
    return std::max(minPosition(flickable, axis),
                    flickable->property(axis.origin).toReal() + flickable->property(axis.size).toReal()
                        + flickable->property(axis.endMargin).toReal() - viewSize);
}

void reveal(QQuickItem *flickable, const Axis &axis, qreal start, qreal end, qreal viewSize)
{
    const qreal current = flickable->property(axis.position).toReal();
    qreal position = current;
    if (start < current)
        position = start;
    else if (end > current + viewSize)
        position = std::min(start, end - viewSize);

    position = std::clamp(position, minPosition(flickable, axis), maxPosition(flickable, axis, viewSize));
    if (!qFuzzyCompare(position, current))
        flickable->setProperty(axis.position, position);
}

} // namespace

FocusTracker::FocusTracker(QObject *parent)
    : QObject(parent)
{
    QCoreApplication::instance()->installEventFilter(this);
}

FocusTracker::~FocusTracker()
{
    if (auto *app = QCoreApplication::instance())
        app->removeEventFilter(this);
}

bool FocusTracker::keyboardFocus() const
{
    return m_keyboardFocus;
}

bool FocusTracker::moveFocus(QQuickItem *group, bool forward)
{
    if (!group || !group->window())
        return false;

    QQuickItem *current = group->window()->activeFocusItem();
    if (!current || !group->isAncestorOf(current))
        return false;

    QQuickItem *next = current->nextItemInFocusChain(forward);
    if (!next || next == current || !group->isAncestorOf(next))
        return false;

    next->forceActiveFocus(forward ? Qt::TabFocusReason : Qt::BacktabFocusReason);
    return true;
}

void FocusTracker::setKeyboardFocus(bool keyboardFocus)
{
    if (keyboardFocus == m_keyboardFocus)
        return;

    m_keyboardFocus = keyboardFocus;
    emit keyboardFocusChanged();
}

void FocusTracker::scrollIntoView(QQuickItem *item) const
{
    for (QQuickItem *flickable = item->parentItem(); flickable; flickable = flickable->parentItem()) {
        if (!isFlickable(flickable))
            continue;

        auto *content = flickable->property("contentItem").value<QQuickItem *>();
        if (!content)
            continue;

        if (isItemView(flickable)) {
            auto *current = flickable->property("currentItem").value<QQuickItem *>();
            if (current && (current == item || current->isAncestorOf(item)))
                continue;
        }

        const QRectF rect = item->mapRectToItem(content, item->boundingRect());
        reveal(flickable, kVertical, rect.top() - kRevealMargin, rect.bottom() + kRevealMargin, flickable->height());
        reveal(flickable, kHorizontal, rect.left() - kRevealMargin, rect.right() + kRevealMargin, flickable->width());
    }
}

bool FocusTracker::scrollByKey(QQuickItem *flickable, const QKeyEvent *event) const
{
    if ((event->modifiers() & ~Qt::KeypadModifier) != Qt::NoModifier || isItemView(flickable)
        || !flickable->property("interactive").toBool())
        return false;

    const qreal current = flickable->property(kVertical.position).toReal();
    const qreal min = minPosition(flickable, kVertical);
    const qreal max = maxPosition(flickable, kVertical, flickable->height());
    const qreal page = flickable->height() * (1 - kPageOverlap);

    qreal position = current;
    switch (event->key()) {
    case Qt::Key_Up:
    case Qt::Key_Down: {
        // A field that ignores the arrow at its first or last line still owns them.
        const QQuickItem *focusItem = flickable->window() ? flickable->window()->activeFocusItem() : nullptr;
        if (focusItem && (focusItem->inherits("QQuickTextInput") || focusItem->inherits("QQuickTextEdit")))
            return false;
        position += event->key() == Qt::Key_Down ? kArrowStep : -kArrowStep;
        break;
    }
    case Qt::Key_PageUp:
        position -= page;
        break;
    case Qt::Key_PageDown:
        position += page;
        break;
    case Qt::Key_Home:
        position = min;
        break;
    case Qt::Key_End:
        position = max;
        break;
    default:
        return false;
    }

    position = std::clamp(position, min, max);
    // At the edge the key goes on to an outer panel that can still scroll.
    if (qFuzzyCompare(position, current))
        return false;

    flickable->setProperty(kVertical.position, position);
    return true;
}

bool FocusTracker::eventFilter(QObject *watched, QEvent *event)
{
    switch (event->type()) {
    case QEvent::KeyPress:
        // A key reaches a Flickable only after everything inside it let the key pass.
        if (isFlickable(watched) && scrollByKey(static_cast<QQuickItem *>(watched), static_cast<QKeyEvent *>(event)))
            return true;

        switch (static_cast<QKeyEvent *>(event)->key()) {
        case Qt::Key_Tab:
        case Qt::Key_Backtab:
            // Even when the only Tab stop already has focus, the ring shows where Enter acts.
            setKeyboardFocus(true);
            break;
        case Qt::Key_Left:
        case Qt::Key_Right:
        case Qt::Key_Up:
        case Qt::Key_Down:
            // Only a focus change the arrow causes counts, so moving a text caret leaves the
            // rings off. The filter sees the press once per item it propagates to.
            if (!m_navigationKeyPending) {
                m_navigationKeyPending = true;
                QTimer::singleShot(0, this, [this] { m_navigationKeyPending = false; });
            }
            break;
        default:
            break;
        }
        break;
    case QEvent::FocusIn: {
        const Qt::FocusReason reason = static_cast<QFocusEvent *>(event)->reason();
        if (m_navigationKeyPending || reason == Qt::TabFocusReason
            || reason == Qt::BacktabFocusReason || reason == Qt::ShortcutFocusReason)
            setKeyboardFocus(true);
        if (m_keyboardFocus)
            if (auto *item = qobject_cast<QQuickItem *>(watched))
                scrollIntoView(item);
        break;
    }
    case QEvent::MouseButtonPress:
    case QEvent::TouchBegin:
    case QEvent::TabletPress:
        setKeyboardFocus(false);
        break;
    default:
        break;
    }

    return QObject::eventFilter(watched, event);
}
