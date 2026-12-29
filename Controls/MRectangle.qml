import QtQuick

import MMaterial.UI as UI

Item {
    id: _root

    property color color: UI.Theme.primary.main
    property MBorder border: MBorder {}
    property CornerRadii radius: CornerRadii {}

    implicitHeight: 50
    implicitWidth: 50

    Rectangle {
        id: _shape

        // The border is centered on the item's edge, so half of it lies outside.
        readonly property real borderWidth: Math.max(0, _root.border.width)
        readonly property real overhang: _shape.borderWidth / 2
        // An odd border would put the edges on half pixels, which draws uneven lines.
        readonly property real wideOverhang: Math.ceil(_shape.overhang)
        readonly property real narrowOverhang: _shape.borderWidth - _shape.wideOverhang

        function outerRadius(radius: real) : real {
            const inner = Math.min(radius, Math.min(_root.width, _root.height) / 2)
            return inner > 0 ? inner + _shape.overhang : 0
        }

        anchors {
            fill: _root
            leftMargin: -_shape.wideOverhang
            topMargin: -_shape.narrowOverhang
            rightMargin: -_shape.narrowOverhang
            bottomMargin: -_shape.wideOverhang
        }

        color: _root.color
        topLeftRadius: _shape.outerRadius(_root.radius.topLeft)
        topRightRadius: _shape.outerRadius(_root.radius.topRight)
        bottomLeftRadius: _shape.outerRadius(_root.radius.bottomLeft)
        bottomRightRadius: _shape.outerRadius(_root.radius.bottomRight)

        border {
            width: _shape.borderWidth
            color: _root.border.color
        }
    }
}
