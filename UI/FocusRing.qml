import QtQuick

// A ring around target while it has focus from the keyboard. A ring rather than a colour change,
// so icon-only and borderless controls show focus too.
Rectangle {
    id: root

    property Item target: root.parent
    property real targetRadius: 0
    property real gap: Size.pixel4
    property color ringColor: Theme.primary.main

    anchors {
        fill: root.target
        margins: -root.gap
    }

    visible: !!root.target && root.target.activeFocus && FocusTracker.keyboardFocus
    radius: root.targetRadius + root.gap
    color: "transparent"
    border {
        width: Size.pixel2
        color: root.ringColor
    }
}
