import QtQuick

import MMaterial.UI as UI

// A MouseArea that acts as a button: Tab reaches it and Enter or Space presses it. Handle
// activated rather than clicked, which only a mouse emits.
MouseArea {
    id: root

    property string accessibleName: ""
    readonly property UI.FocusRing focusRing: _focusRing

    signal activated

    function press() : bool {
        if (!root.enabled || !root.visible)
            return false
        root.activated()
        return true
    }

    cursorShape: Qt.PointingHandCursor
    focusPolicy: Qt.TabFocus

    Accessible.role: Accessible.Button
    Accessible.name: root.accessibleName
    Accessible.onPressAction: root.press()

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
            event.accepted = event.isAutoRepeat || root.press()
    }

    onClicked: root.activated()

    UI.FocusRing {
        id: _focusRing
    }
}
