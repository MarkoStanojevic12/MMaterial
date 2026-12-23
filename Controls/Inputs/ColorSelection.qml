pragma ComponentBehavior: Bound

import QtQuick

import MMaterial.UI as UI
import MMaterial.Controls.Inputs as Inputs

GridView {
    id: root

    required property color parentBackgroundColor

    signal clicked(color color, int index, var mouseEvent)
    signal doubleClicked(color color)

    function activateCurrent(button: int) : void {
        const item = root.itemAtIndex(root.currentIndex)
        if (item)
            root.clicked(item.selectionColor, root.currentIndex, { button: button })
    }

    implicitHeight: root.count > 8 ? cellHeight * 2 : cellHeight
    interactive: false
    activeFocusOnTab: root.count > 0
    keyNavigationEnabled: true

    Accessible.role: Accessible.List
    Accessible.name: qsTr("Recent colours")

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            if (!event.isAutoRepeat)
                root.activateCurrent(Qt.LeftButton)
            event.accepted = true
        } else if (event.key === Qt.Key_Menu || (event.key === Qt.Key_F10 && (event.modifiers & Qt.ShiftModifier))) {
            if (!event.isAutoRepeat)
                root.activateCurrent(Qt.RightButton)
            event.accepted = true
        }
    }

    cellWidth: root.width / 8
    cellHeight: cellWidth

    add: Transition {
        NumberAnimation { properties: "opacity"; from: 0; to: 1; duration: 250; easing.type: Easing.OutQuart }
        NumberAnimation { properties: "scale"; from: 0; to: 1; duration: 250; easing.type: Easing.OutQuart }
    }
    remove: Transition {
        NumberAnimation { properties: "opacity"; from: 1; to: 0; duration: 250; easing.type: Easing.OutQuart }
        NumberAnimation { properties: "scale"; from: 1; to: 0; duration: 250; easing.type: Easing.OutQuart }
    }
    displaced: Transition {
        NumberAnimation { properties: "x,y"; duration: 250; easing.type: Easing.OutQuart }
    }

    delegate: Item {
        id: delegateRoot

        required property int index
		required property color selectionColor

        height: root.cellHeight
        width: root.cellWidth

        Rectangle {
            id: circle

            anchors.centerIn: delegateRoot

            height: root.cellHeight - UI.Size.pixel4
            width: root.cellWidth - UI.Size.pixel4
            radius: height / 2
			color: delegateRoot.selectionColor
            scale: mouseArea.containsMouse ? 1.1 : 1
            opacity: mouseArea.pressed ? 0.6 : 1

            border {
                color: UI.Theme.text.primary
                width: utils.isSimilar(circle.color, root.parentBackgroundColor) || circle.color.a < 0.3 ? UI.Size.pixel1 : 0
            }

            Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutQuart } }

            UI.FocusRing {
                visible: delegateRoot.GridView.isCurrentItem && root.activeFocus && UI.FocusTracker.keyboardFocus
                targetRadius: circle.radius
                gap: UI.Size.pixel2
            }

            MouseArea {
                id: mouseArea
                anchors.fill: parent

                acceptedButtons: Qt.LeftButton | Qt.RightButton
                hoverEnabled: true

                onDoubleClicked: root.doubleClicked(circle.color)

                onClicked: (_mouse) => {
                               root.currentIndex = delegateRoot.index
                               root.clicked(circle.color, delegateRoot.index, _mouse)
                           }
            }
        }
    }

	Inputs.ColorUtils { id: utils }
}
