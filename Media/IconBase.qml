pragma ComponentBehavior: Bound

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
    property bool containsMouse: _root.hoverable ? _interaction.item?.hovered ?? false : false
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

    onInteractiveChanged: if (_root.interactive) _interaction.active = true
    onHoverableChanged: if (_root.hoverable) _interaction.active = true

    Accessible.role: _root.interactive ? Accessible.Button : Accessible.Graphic
    Accessible.name: _root.accessibleName
    Accessible.ignored: !_root.interactive && _root.accessibleName === ""
    Accessible.onPressAction: _root.press()

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
            event.accepted = event.isAutoRepeat || _root.press()
    }

    // Most icons only show a glyph, so this is built the first time an icon needs it. It is then
    // kept: a click can turn interactive off while the press animation is still running.
    Loader {
        id: _interaction

        active: false

        sourceComponent: Item {
            id: _area

            readonly property bool hovered: _hoverHandler.hovered

            height: _root.hoverable || _root.interactive ? _root.height : 0
            width: _root.hoverable || _root.interactive ? _root.width : 0

            states: [
                State {
                    when: _tapHandler.pressed && _root.interactive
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
                    NumberAnimation { target: _root; properties: "scale"; duration: 1150; easing.type: Easing.OutElastic; }
                },
                Transition {
                    from: "default"
                    NumberAnimation { target: _root; properties: "scale"; duration: 70; }
                }
            ]

            UI.FocusRing {
                parent: _root
                targetRadius: _root.width / 2
                gap: UI.Size.pixel2
            }

            TapHandler {
                id: _tapHandler

                parent: _root
                enabled: _root.interactive
                gesturePolicy: TapHandler.ReleaseWithinBounds
                cursorShape: _root.containsMouse && _root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor

                onTapped: _root.press()
            }

            HoverHandler {
                id: _hoverHandler

                enabled: _root.hoverable || _root.interactive
                grabPermissions: PointerHandler.CanTakeOverFromAnything
                cursorShape: _root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
            }
        }
    }
}
