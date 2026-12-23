#pragma once

#include <QObject>
#include <QQuickItem>
#include <qqmlintegration.h>

class QKeyEvent;

// Whether the user is navigating with the keyboard, for focus rings that show once Tab or an
// arrow key moves focus but not after a click or the focus a dialog gives its default button. Only Controls
// have visualFocus; plain Items such as MButton cannot tell the two apart.
class FocusTracker : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool keyboardFocus READ keyboardFocus NOTIFY keyboardFocusChanged FINAL)

public:
    explicit FocusTracker(QObject *parent = nullptr);
    ~FocusTracker() override;

    bool keyboardFocus() const;

    // Arrow keys inside a group (tabs, a list, a grid): moves focus to the next or previous item
    // of the Tab chain, but only if it is still inside group. Returns whether focus moved.
    Q_INVOKABLE bool moveFocus(QQuickItem *group, bool forward);

signals:
    void keyboardFocusChanged();

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private:
    void setKeyboardFocus(bool keyboardFocus);
    // Scrolls every Flickable around item so the keyboard never moves focus out of sight.
    void scrollIntoView(QQuickItem *item) const;
    // Page keys, Home/End and Up/Down that nothing inside a Flickable used scroll it.
    bool scrollByKey(QQuickItem *flickable, const QKeyEvent *event) const;

    bool m_keyboardFocus = false;
    bool m_navigationKeyPending = false;
};
