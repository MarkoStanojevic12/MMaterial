import QtQuick

import MMaterial.Media as Media
import MMaterial.UI as UI

Item {
    id: _root

    property Media.IconData iconData

    property real size: UI.Size.pixel20

    property string color: ""
    property bool interactive: false
    property bool hoverable: false
    property bool containsMouse: _root.hoverable ? hoverHandler.hovered : false
    property string accessibleName: ""

    signal clicked

    function press() : bool {
        if (!_root.interactive || !_root.enabled || !_root.visible)
            return false
        _root.clicked();
        return true
    }

    implicitHeight: size
    implicitWidth: size

    focusPolicy: _root.interactive ? Qt.TabFocus : Qt.NoFocus

    Accessible.role: _root.interactive ? Accessible.Button : Accessible.Graphic
    Accessible.name: _root.accessibleName
    Accessible.ignored: !_root.interactive && _root.accessibleName === ""
    Accessible.onPressAction: _root.press()

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
            event.accepted = event.isAutoRepeat || _root.press()
    }

    UI.FocusRing {
        targetRadius: _root.width / 2
        gap: UI.Size.pixel2
    }

    states: [
        State {
            when: tapHandler.pressed && _root.interactive
            name: "pressed"
            PropertyChanges { target: _root; scale: 0.8; }
        },
        State {
            when: _root.interactive
            name: "default"
            PropertyChanges { target: _root; scale: 1; }
        }
    ]

    transitions: [
        Transition {
            from: "pressed"
            NumberAnimation { id: _clickedAnimation; target: _root; properties: "scale"; duration: 1150; easing.type: Easing.OutElastic; }
        },
        Transition {
            from: "default"
            NumberAnimation { target: _root; properties: "scale"; duration: 70; }
        }
    ]

    TapHandler {
        id: tapHandler

        enabled: _root.interactive
        gesturePolicy: TapHandler.ReleaseWithinBounds
        cursorShape: containsMouse && _root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor

        onTapped: _root.press()
    }

    Item {
        height: _root.hoverable || _root.interactive ? _root.height : 0
        width: _root.hoverable || _root.interactive ? _root.width : 0

        HoverHandler {
            id: hoverHandler

            enabled: _root.hoverable || _root.interactive
            grabPermissions: PointerHandler.CanTakeOverFromAnything
            cursorShape: _root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        }
    }

}
