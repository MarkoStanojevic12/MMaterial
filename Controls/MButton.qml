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
	// A button with its mouse area off is a label (sidebar chips and the like), not a Tab stop.
	focusPolicy: _root.mouseArea.enabled ? Qt.StrongFocus : Qt.NoFocus

	Accessible.role: Accessible.Button
	Accessible.name: _root.text
	Accessible.onPressAction: _root.press()

	Keys.onPressed: event => {
		if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
			event.accepted = event.isAutoRepeat || _root.press()
	}

	state: "contained"
	states: [
		State{
			when: _root.type == MButton.Type.Contained
			name: "contained"
			PropertyChanges { target: _root; border.width: 0 }
			PropertyChanges {
				target: _private;
				containsMouseColor: _root.accent.dark
				backgroundColor: _root.enabled ? (mouseArea.containsMouse ? _private.containsMouseColor : _root.accent.main) : UI.Theme.action.disabledBackground
				textColor: _root.enabled ? _root.accent.contrastText : UI.Theme.action.disabled
				borderColor: "transparent"
			}
			PropertyChanges{ target: _leftIcon; color: _private.textColor }
			PropertyChanges{ target: _rightIcon; color: _private.textColor }
		},
		State{
			when: _root.type == MButton.Type.Outlined
			name: "outlined"
			PropertyChanges { target: _root; border.width: 1; }
			PropertyChanges {
				target: _private;
				containsMouseColor: _root.accent.transparent.p8
				backgroundColor: _root.enabled ? (mouseArea.containsMouse ? _private.containsMouseColor : "transparent") : "transparent"
				textColor: _root.enabled ? _root.accent.main : UI.Theme.action.disabled
				borderColor:  _root.enabled ? (_root.mouseArea.containsMouse ? _root.accent.main : _root.accent.transparent.p24) : UI.Theme.action.disabled
			}
			PropertyChanges{ target: _leftIcon; color: _private.textColor }
			PropertyChanges{ target: _rightIcon; color: _private.textColor }
		},
		State{
			when: _root.type == MButton.Type.Text
			name: "text"
			PropertyChanges { target: _root;  border.width: 0; }
			PropertyChanges {
				target: _private;
				backgroundColor: mouseArea.containsMouse ? _root.accent.transparent.p8 : "transparent"
				textColor:  _root.enabled ? _root.accent.main : UI.Theme.action.disabled
				borderColor: "transparent"
			}
			PropertyChanges{ target: _leftIcon; color: _private.textColor }
			PropertyChanges{ target: _rightIcon; color: _private.textColor }
		},
		State{
			when: _root.type == MButton.Type.Soft
			name: "soft"
			PropertyChanges { target: _root; border.width: 0; }
			PropertyChanges {
				target: _private;
				containsMouseColor: _root.accent.transparent.p32
				backgroundColor: _root.enabled ? (mouseArea.containsMouse ? _private.containsMouseColor : _root.accent.transparent.p16) : UI.Theme.action.disabledBackground
				textColor:  _root.enabled ? _root.accent.dark : UI.Theme.action.disabled
				borderColor: "transparent"
			}
			PropertyChanges{ target: _leftIcon; color: _private.textColor }
			PropertyChanges{ target: _rightIcon; color: _private.textColor }
		},
		State{
			when: true
			name: "custom"
		}
	]

	QtObject{
		id: _private

		property color backgroundColor: _root.enabled ? UI.Theme.text.primary : UI.Theme.action.disabledBackground
		property color textColor: _root.enabled ? UI.Theme.background.main : UI.Theme.action.disabled
		property color borderColor: "transparent"
		property bool oneOrLessChildrenVisible: !_title.visible && (!_leftIcon.visible || !_rightIcon.visible)
		property color containsMouseColor: UI.Theme.text.secondary
	}

	Behavior on implicitWidth {
		NumberAnimation { duration: 200; easing.type: Easing.InOutQuad }
	}

	UI.FocusRing {
		targetRadius: _root.radius
		ringColor: _root.accent.main
	}

	Rectangle {
		id: _pressAndHoldAnimator

		visible: _root.animatePressAndHold && width > 0
		color: _private.containsMouseColor
		radius: _root.radius

		anchors {
			top: _root.top
			bottom: _root.bottom
			left: _root.left
		}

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
