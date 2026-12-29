pragma Singleton

import QtQuick

import MMaterial.Controls as Controls

// What BaseText builds on demand. Shared, because a Component inside BaseText would itself cost
// an object in every text.
QtObject {
    readonly property Component hoverHandler: Component {
        HoverHandler {}
    }

    readonly property Component toolTip: Component {
        Controls.MToolTip {}
    }
}
