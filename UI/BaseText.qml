import QtQuick

import MMaterial.Controls as Controls
import MMaterial.UI as UI

Text {
    id: _root

    property string tooltipText: _root.text
    property bool showTooltip: _root.truncated
    readonly property bool hovered: _root._hoverHandler?.hovered ?? false

    // Most texts fit and are never hovered, so the hover handler is built the first time a tooltip
    // could be shown, and the popup the first time it is. Both are then kept, so its exit fade plays.
    property UI.TextToolTipSettings tooltip: UI.TextToolTipSettings {
        text: _root.tooltipText
        visible: _root.hovered && _root.showTooltip

        onVisibleChanged: _root._createToolTip()
    }

    property HoverHandler _hoverHandler: null
    property Controls.MToolTip _toolTip: null

    function _createHoverHandler() : void {
        if (_root.showTooltip && !_root._hoverHandler)
            _root._hoverHandler = UI.TextToolTipParts.hoverHandler.createObject(_root, {
                enabled: Qt.binding(() => _root.showTooltip)
            })
    }

    function _createToolTip() : void {
        if (_root.tooltip.visible && !_root._toolTip)
            _root._toolTip = UI.TextToolTipParts.toolTip.createObject(_root, {
                parent: _root,
                text: Qt.binding(() => _root.tooltip.text),
                delay: Qt.binding(() => _root.tooltip.delay),
                visible: Qt.binding(() => _root.tooltip.visible)
            })
    }

    onShowTooltipChanged: _root._createHoverHandler()

	color: UI.Theme.text.primary
    font.family: UI.Font.normal
}
