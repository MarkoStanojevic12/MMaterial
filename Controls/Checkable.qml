import QtQuick

import MMaterial.UI as UI

Item {
    id: _root

    property bool checked: false
    property bool customCheckImplementation: false

    property alias mouseArea: mouseArea
    readonly property UI.FocusRing focusRing: _focusRing

    signal clicked

    function toggle() : bool {
        if (!_root.enabled || !_root.visible || !mouseArea.enabled)
            return false
        _root.clicked();
        if(!_root.customCheckImplementation)
            _root.checked = !_root.checked;
        return true
    }

    focusPolicy: Qt.TabFocus

    Accessible.role: Accessible.CheckBox
    Accessible.checkable: true
    Accessible.checked: _root.checked
    Accessible.onPressAction: _root.toggle()
    Accessible.onToggleAction: _root.toggle()

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
            event.accepted = event.isAutoRepeat || _root.toggle()
    }

    MouseArea {
        id: mouseArea

        anchors.fill: _root

        hoverEnabled: _root.enabled
        cursorShape: containsMouse ? Qt.PointingHandCursor : Qt.ArrowCursor

        onClicked: _root.toggle()
    }

    UI.FocusRing {
        id: _focusRing

        targetRadius: UI.Size.pixel6
    }
}
