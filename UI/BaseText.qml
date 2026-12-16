import QtQuick

import MMaterial.Controls as Controls
import MMaterial.UI as UI

Text {
    id: _root

    property string tooltipText: _root.text
    property bool showTooltip: _root.truncated

    // The popup is built the first time it is shown and then kept, so its exit fade still
    // plays: a view full of texts that are never hovered creates no popups at all.
    property UI.TextToolTipSettings tooltip: UI.TextToolTipSettings {
        id: _tooltip

        text: _root.tooltipText
        visible: _hoverHandler.hovered && _root.showTooltip

        onVisibleChanged: if (_tooltip.visible) _tooltipLoader.active = true
        Component.onCompleted: if (_tooltip.visible) _tooltipLoader.active = true
    }
    property alias hovered: _hoverHandler.hovered

	color: UI.Theme.text.primary
    font.family: UI.Font.normal

    HoverHandler{
        id: _hoverHandler

        enabled: _root.showTooltip
    }

    Loader {
        id: _tooltipLoader

        active: false

        sourceComponent: Controls.MToolTip {
            parent: _root
            text: _tooltip.text
            delay: _tooltip.delay
            visible: _tooltip.visible
        }
    }
}
