import QtQuick

import MMaterial.UI as UI
import MMaterial.Controls.Inputs as Inputs
import MMaterial.Media as Media

Rectangle {
	id: root

	required property var rootItem
	required property Media.Icon leftIcon
	required property Item iconContainer

	property UI.ThemeBase theme: UI.Theme.currentTheme
	property UI.PaletteBasic errorAccent: root.theme.error

	property bool ignoreDisabledColoring: false
	property bool showPlaceholder: true
	property bool acceptableInput: (rootItem && rootItem.acceptableInput !== undefined) ? rootItem.acceptableInput : true

	enum Mode {
		Disabled,
		Error,
		Focused,
		Hovered,
		Normal
	}

	radius: UI.Size.pixel8

	border {
		width: root.rootItem.type === TextField.Type.Outlined ? 1 : 0
		color: {
			switch (d.mode) {
			case InputsBackground.Mode.Error:
				return root.errorAccent.main
			case InputsBackground.Mode.Focused:
			case InputsBackground.Mode.Hovered:
				return root.theme.text.primary
			default:
				return root.theme.action.disabledBackground
			}
		}
	}

	color: {
		if (root.rootItem.type == TextField.Type.Outlined)
			return root.theme.background.paper
		if (root.rootItem.type != TextField.Type.Filled)
			return "transparent"

		switch (d.mode) {
		case InputsBackground.Mode.Disabled:
			return root.theme.action.disabledBackground
		case InputsBackground.Mode.Error:
			return root.errorAccent.transparent.p8
		case InputsBackground.Mode.Normal:
			return root.theme.main.transparent.p8
		default:
			return root.theme.main.transparent.p16
		}
	}

	Binding {
		target: root.rootItem
		property: "color"
		value: d.mode === InputsBackground.Mode.Disabled ? root.theme.text.disabled : root.theme.text.primary
	}

	Binding {
		target: root.rootItem
		property: "placeholderTextColor"
		value: {
			if (d.mode === InputsBackground.Mode.Error)
				return root.errorAccent.main
			return d.mode === InputsBackground.Mode.Focused ? root.theme.text.primary : root.theme.text.disabled
		}
	}

	QtObject {
		id: d

		property real fontSize: 0

		readonly property int mode: {
			if (!root.rootItem.enabled && !root.ignoreDisabledColoring)
				return InputsBackground.Mode.Disabled
			if (!root.acceptableInput && !(root.rootItem instanceof Inputs.TextArea))
				return InputsBackground.Mode.Error
			if (root.rootItem.type == TextField.Type.Filled ? root.rootItem.focus : root.rootItem.activeFocus)
				return InputsBackground.Mode.Focused
			return root.rootItem.hovered ? InputsBackground.Mode.Hovered : InputsBackground.Mode.Normal
		}

		Component.onCompleted: fontSize = root.rootItem.font.pixelSize
	}

	Rectangle {
		anchors.bottom: root.bottom

		width: root.width
		height: 1

		color: root.border.color
		visible: root.rootItem.type !== TextField.Type.Outlined && root.rootItem.type !== TextField.Type.Filled
	}

	Rectangle {
		id: _labelContainer

		scale: _label.scale

		height: 4
		width: _label.width
		visible: _label.text !== "" && root.rootItem.type === TextField.Outlined
		color: root.color
		radius: UI.Size.pixel8

		anchors {
			top: root.top
			topMargin: -0.5
			left: _label.left
			right: _label.right
			leftMargin: -UI.Size.pixel4
			rightMargin: UI.Size.pixel4
		}
	}

	UI.B2 {
		id: _label

		verticalAlignment: Qt.AlignVCenter
		horizontalAlignment: root.type === Inputs.TextField.Type.Outlined ? Qt.AlignHCenter : Qt.AlignLeft

		width: Math.min(implicitWidth + UI.Size.pixel8, root.rootItem.width - (_label.x * 2))
		height: implicitHeight

		font.pixelSize: root.rootItem.font.pixelSize
		text: root.rootItem.placeholderText
		color: root.rootItem.placeholderTextColor

		lineHeight: 1

		state: root.showPlaceholder ? "foreground" : "background"
		states: [
			State {
				name: "foreground"
				when: root.showPlaceholder
				PropertyChanges { target: _labelContainer; opacity: 0.0; }
				PropertyChanges { target: root.iconContainer; anchors { topMargin: 0; } }
				PropertyChanges{
					target: _label;
					font.pixelSize: d.fontSize
					opacity: root.acceptableInput ? 1 : 0.62
					y: {
						if (root.rootItem instanceof Inputs.TextArea) {
							if (root.rootItem.type == Inputs.TextField.Filled)
								return root.rootItem.topPadding / 2
							else
								return root.rootItem.topPadding
						}
						return root.rootItem.height / 2 - _label.height / 2
					}

					x: root.rootItem instanceof Inputs.ComboBox ?
						root.rootItem.leftPadding :
						root.rootItem instanceof Inputs.TextArea ? root.rootItem.leftPadding :
						(root.rootItem.type === Inputs.TextField.Type.Standard ?
							 (root.leftIcon.visible ? root.leftIcon.size / 2 + root.rootItem.leftPadding : 0) :
							 (root.leftIcon.visible ? (root.leftIcon.size / 2 + root.rootItem.leftPadding ) : root.rootItem.leftPadding))
				}
			},
			State {
				name: "background"
				when: true
				PropertyChanges { target: _labelContainer; opacity: 1.0; }
				PropertyChanges { target: root.iconContainer; anchors { topMargin: root.rootItem.type === TextField.Type.Outlined ? 0 : UI.Size.pixel16; } }
				PropertyChanges{
					target: _label;
					font.pixelSize: d.fontSize * 0.7
					x: root.rootItem.type === Inputs.TextField.Type.Standard ? 0 : root.rootItem.leftPadding - (root.leftIcon && root.leftIcon.visible ? root.leftIcon.width + UI.Size.pixel8 : 0)
					y: root.rootItem.type === Inputs.TextField.Type.Outlined ? -height/2 : height/2;
				}
			}
		]

		transitions: [
			Transition {
				NumberAnimation { properties: "x,y,font.pixelSize,opacity,anchors.topMargin"; duration: 100; easing.type: Easing.InOutQuad }
			}
		]
	}
}
