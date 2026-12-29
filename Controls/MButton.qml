pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import MMaterial.UI as UI
import MMaterial.Media as Media

Rectangle {
	id: _root

	default property alias container: _mainLayout.data

	property alias mouseArea: mouseArea
	property alias title: _title
	property UI.PaletteBasic accent: UI.Theme.primary //Needs to be PaletteBasic type

	property int pixelSize: {
		if(_root.size == UI.Size.Grade.L)
			return UI.Size.pixel15
		if(_root.size == UI.Size.Grade.M)
			return UI.Size.pixel14
		if(_root.size == UI.Size.Grade.S)
			return UI.Size.pixel13
		return UI.Size.pixel12
	}
	property real horizontalPadding: {
		if(_root.size == UI.Size.Grade.L)
			return UI.Size.pixel22;
		if(_root.size == UI.Size.Grade.M)
			return UI.Size.pixel16;
		if(_root.size == UI.Size.Grade.S)
			return UI.Size.pixel10;
		return UI.Size.pixel8;
	}
	property real verticalPadding: {
		if(_root.size == UI.Size.Grade.L)
			return UI.Size.pixel12;
		if(_root.size == UI.Size.Grade.M)
			return UI.Size.pixel6;
		if(_root.size == UI.Size.Grade.S)
			return UI.Size.pixel4;
		return UI.Size.pixel2;
	}

	property bool isLoading: false
	property bool backgroundVisible: true
	property string text: "Button"
	property bool animatePressAndHold: false

	property int type: MButton.Type.Contained
	property int size: UI.Size.Grade.L
	property real spacing: UI.Size.pixel8

	property alias leftIcon: _leftIcon
	property alias rightIcon: _rightIcon

	signal clicked
	signal rightClicked
	signal pressAndHold

	function press() : bool {
		if (!_root.enabled || !_root.visible || _root.isLoading || !_root.mouseArea.enabled)
			return false
		_root.clicked()
		return true
	}

	enum Type {
		Contained,
		Outlined,
		Text,
		Soft,
		Custom
	}

	implicitHeight: _private.oneOrLessChildrenVisible ? _title.contentHeight + _root.verticalPadding * 2 : _title.contentHeight + _root.verticalPadding * 2
	implicitWidth:  _mainLayout.implicitWidth + _root.horizontalPadding * 2

	radius: UI.Size.pixel8
	opacity: mouseArea.pressed ? 0.7 : 1 //TODO replace with ripple effect when OpacityMask is fixed in Qt6
	color: _private.backgroundColor
	border.color: _private.borderColor
	border.width: _root.type == MButton.Type.Outlined || _root.type == MButton.Type.Custom ? 1 : 0
	// A button with its mouse area off is a label (sidebar chips and the like), not a Tab stop.
	focusPolicy: _root.mouseArea.enabled ? Qt.StrongFocus : Qt.NoFocus

	Accessible.role: Accessible.Button
	Accessible.name: _root.text
	Accessible.onPressAction: _root.press()

	Keys.onPressed: event => {
		if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
			event.accepted = event.isAutoRepeat || _root.press()
	}

	QtObject{
		id: _private

		property color backgroundColor: {
			switch (_root.type) {
			case MButton.Type.Outlined:
				return _root.enabled && mouseArea.containsMouse ? _private.containsMouseColor : "transparent"
			case MButton.Type.Text:
				return mouseArea.containsMouse ? _root.accent.transparent.p8 : "transparent"
			case MButton.Type.Contained:
			case MButton.Type.Soft:
				if (!_root.enabled)
					return UI.Theme.action.disabledBackground
				if (mouseArea.containsMouse)
					return _private.containsMouseColor
				return _root.type == MButton.Type.Soft ? _root.accent.transparent.p16 : _root.accent.main
			default:
				return _root.enabled ? UI.Theme.text.primary : UI.Theme.action.disabledBackground
			}
		}
		property color textColor: {
			if (!_root.enabled)
				return UI.Theme.action.disabled

			switch (_root.type) {
			case MButton.Type.Contained:
				return _root.accent.contrastText
			case MButton.Type.Outlined:
			case MButton.Type.Text:
				return _root.accent.main
			case MButton.Type.Soft:
				return _root.accent.dark
			default:
				return UI.Theme.background.main
			}
		}
		property color borderColor: {
			if (_root.type != MButton.Type.Outlined)
				return "transparent"
			if (!_root.enabled)
				return UI.Theme.action.disabled
			return mouseArea.containsMouse ? _root.accent.main : _root.accent.transparent.p24
		}
		property bool oneOrLessChildrenVisible: !_title.visible && (!_leftIcon.visible || !_rightIcon.visible)
		property color containsMouseColor: {
			switch (_root.type) {
			case MButton.Type.Contained:
				return _root.accent.dark
			case MButton.Type.Outlined:
				return _root.accent.transparent.p8
			case MButton.Type.Soft:
				return _root.accent.transparent.p32
			default:
				return UI.Theme.text.secondary
			}
		}
	}

	Behavior on implicitWidth {
		NumberAnimation { duration: 200; easing.type: Easing.InOutQuad }
	}

	UI.FocusRing {
		targetRadius: _root.radius
		ringColor: _root.accent.main
	}

	Loader {
		active: _root.animatePressAndHold
		height: _root.height

		sourceComponent: Rectangle {
			id: _pressAndHoldAnimator

			visible: _root.animatePressAndHold && width > 0
			color: _private.containsMouseColor
			radius: _root.radius

			states: [
				State {
					when: mouseArea.pressed && _root.animatePressAndHold
					name: "growing"

					PropertyChanges {
						target: _pressAndHoldAnimator
						width: _root.width
					}
				},
				State {
					when: !mouseArea.pressed && _root.animatePressAndHold
					name: "shrinking"

					PropertyChanges {
						target: _pressAndHoldAnimator
						width: 0
					}
				}
			]

			transitions: [
				Transition {
					from: "shrinking"
					to: "growing"

					NumberAnimation { target: _pressAndHoldAnimator; properties: "width"; duration: mouseArea.pressAndHoldInterval }
				}
			]
		}
	}

	RowLayout {
		id: _mainLayout

		anchors.centerIn: _root

		spacing: _root.spacing

		Media.Icon {
			id: _leftIcon

			Layout.alignment: _title.visible ? Qt.AlignLeft : Qt.AlignCenter
			size: _title.contentHeight * 0.8
			visible: iconData && !_root.isLoading
			color: _private.textColor
		}

		UI.H2{
			id: _title

			Layout.alignment: Qt.AlignCenter

			visible: text !== "" && !_root.isLoading
			font.pixelSize: _root.pixelSize
			text: _root.text
			color: _private.textColor

			horizontalAlignment: Qt.AlignHCenter
			verticalAlignment: Qt.AlignVCenter

			font{
				capitalization: Font.Capitalize
				bold: true
			}
		}

		Media.Icon {
			id: _rightIcon

			Layout.alignment: _title.visible ? Qt.AlignRight : Qt.AlignCenter

			visible: iconData && !_root.isLoading
			size: _title.contentHeight * 0.8
			color: _private.textColor
		}

		// Not Qt's BusyIndicator: it repaints from the render thread, which drops every other animation in
		// the window to 30 fps, and it never stops if it is turned off while one of its parents is hidden.
		Loader {
			id: _spinnerLoader

			Layout.alignment: Qt.AlignCenter

			Layout.preferredHeight: Math.max(_root.height * 0.7, UI.Size.pixel26)
			Layout.preferredWidth: height

			active: _root.isLoading
			visible: active

			sourceComponent: MCircularProgressBar {
				id: _spinner

				size: _spinnerLoader.height * 0.7
				lineWidth: 2
				primaryColor: _title.color
				animationDuration: 0

				// The arc is painted from onProgressChanged, which an initial value doesn't fire.
				Component.onCompleted: _spinner.progress = 28

				NumberAnimation on rotation {
					from: 0
					to: 360
					duration: 900
					loops: Animation.Infinite
					running: _spinner.visible
				}
			}
		}
	}


	MouseArea {
		id: mouseArea

		anchors.fill: _root

		acceptedButtons: Qt.LeftButton | Qt.RightButton
		hoverEnabled: _root.enabled
		cursorShape: containsMouse ? Qt.PointingHandCursor : Qt.ArrowCursor
		enabled: !_root.isLoading

		onPressAndHold: _root.pressAndHold()
		onClicked: (mouse) => {
			if (_root.focusPolicy == Qt.ClickFocus || _root.focusPolicy == Qt.StrongFocus)
				_root.forceActiveFocus()
			if (mouse.button === Qt.RightButton)
				_root.rightClicked();
			else
				_root.clicked();
		}
	}
}
