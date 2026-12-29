pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import MMaterial.UI as UI
import MMaterial.Media as Media

Loader {
    id: _root

	property Media.IconData iconData
    readonly property bool containsMouse: _root.item?.containsMouse ?? false

	property real size: UI.Size.pixel30
    property string color

    property bool interactive: false
    property bool hoverable: false
    // Names an interactive icon for screen readers, which can't read a glyph.
    property string accessibleName: ""

    signal clicked

    height: _root.size
    width: _root.size

    Layout.preferredHeight: _root.size
    Layout.preferredWidth: _root.size

	sourceComponent: !iconData ? null : iconData.type == Media.IconData.Light ? lightIcon : heavyIcon
    asynchronous: true
    // visible: _root.status == Loader.Ready

    Component {
        id: lightIcon

		Media.LightIcon {
            iconData: _root.iconData
            size: _root.size
            color: _root.color
            interactive: _root.interactive
            hoverable: _root.hoverable
            accessibleName: _root.accessibleName

            onClicked: _root.clicked()
        }
    }

    Component {
        id: heavyIcon

		Media.HeavyIcon {
            iconData: _root.iconData
            size: _root.size
            color: _root.color
            interactive: _root.interactive
            hoverable: _root.hoverable
            accessibleName: _root.accessibleName

            onClicked: _root.clicked()
        }
    }
}
