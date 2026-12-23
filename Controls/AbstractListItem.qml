import QtQuick

import MMaterial.UI as UI

Rectangle {
    id: _root

    property bool containsMouse: _mouseArea.containsMouse
    property alias mouseArea: _mouseArea
    property bool selected: ListView.isCurrentItem
    readonly property UI.FocusRing focusRing: _focusRing

    signal clicked
    signal doubleClicked

    opacity: 1
    radius: 8
    color: UI.Theme.background.main

    Accessible.role: Accessible.ListItem
    Accessible.selected: _root.selected
    Accessible.onPressAction: _root.clicked()

    onClicked: {
        if(typeof index !== "undefined" && ListView.view)
            ListView.view.currentIndex = index;
        else if(typeof ObjectModel.index !== "undefined" && ListView.view)
            ListView.view.currentIndex = ObjectModel.index;
    }

    states: [
        //states based on this _mouseArea.pressed || selected ? UI.Theme.action.selected : _root.containsMouse ? UI.Theme.action.hover : UI.Theme.background.main
        State {
            name: "disabled"
            when: !_root.enabled
            PropertyChanges {
                target: _root
                color: UI.Theme.action.disabled
                opacity: 0.4
            }
        },
        State {
            name: "pressed"
            when: _mouseArea.pressed
            PropertyChanges {
                target: _root
                color: UI.Theme.action.selected
            }
        },
        State {
            name: "hovered"
            when: _root.containsMouse && !_mouseArea.pressed
            PropertyChanges {
                target: _root
                color: UI.Theme.action.hover
            }
        },
        State {
            name: "selected"
            when: _root.selected
            PropertyChanges {
                target: _root
                color: UI.Theme.action.selected
            }
        }
    ]

    MouseArea {
        id: _mouseArea

        anchors.fill: _root

        hoverEnabled: _root.enabled
        cursorShape: Qt.PointingHandCursor

        onClicked: _root.clicked()
        onDoubleClicked: _root.doubleClicked()
    }

    // The item is not a Tab stop: its list is, and the ring marks the list's current item.
    UI.FocusRing {
        id: _focusRing

        visible: _root.ListView.view
                 ? _root.selected && _root.ListView.view.activeFocus && UI.FocusTracker.keyboardFocus
                 : _root.activeFocus && UI.FocusTracker.keyboardFocus
        targetRadius: _root.radius
        gap: 0
    }
}
