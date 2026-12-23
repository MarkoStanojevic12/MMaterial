pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Material
import QtQuick.Templates as T

import MMaterial.UI as UI
import MMaterial.Controls as Controls
import MMaterial.Controls.Inputs as Inputs
import MMaterial.Media as Media

T.ComboBox {
	id: root

	readonly property bool isValid: _textField.acceptableInput

	property int delegateCount: 5
	property int type: Inputs.TextField.Type.Outlined
	property UI.ThemeBase theme: UI.Theme.currentTheme
	property UI.PaletteBasic accent: root.theme.primary
	property UI.PaletteBasic errorAccent: root.theme.error
	property Media.IconData iconData: null
	property string placeholderText: qsTr("Placeholder")
	property color placeholderTextColor: root.theme.text.primary
	property real delegateHeight: UI.Size.pixel46
	property bool checkable: false
	property var showPlaceholder: null
	property bool forceErrorState: false

	property alias color: _textField.color
	property alias leftIcon: _leftIcon

	function findByRole(role, value) {
		if (!root.model)
			return -1;

		const model = root.model;

		// Case 1: Model is a QAbstractListModel (C++ model or ListModel)
		if (typeof model.get === "function") {
			for (let j = 0; j < root.count; ++j) {
				const item = model.get(j);
				if (item && item[role] === value)
					return j;
			}
			return -1;
		}

		// Case 2: Model is a plain JS array
		for (let i = 0; i < model.length; ++i) {
			const item = model[i];
			if (item && item[role] === value)
				return i;
		}
		return -1;

	}


	implicitHeight: 48 * UI.Size.scale
	implicitWidth: (UI.Size.format == UI.Size.Format.Extended ? 319 : 200) * UI.Size.scale
	down: _contextMenu.opened
	selectTextByMouse: true

	model: ["Label 1", "Label 2", "Label 3", "Label 4", "Label 5"]

	leftPadding: (root.type === Inputs.TextField.Type.Standard ? 0 : d.horizontalPadding) + (_leftIcon.visible ? _leftIcon.width + UI.Size.pixel8 : 0) + (!root.mirrored || !indicator || !indicator.visible ? 0 : indicator.width + spacing)
	rightPadding: d.horizontalPadding + (root.mirrored || !indicator || !indicator.visible ? 0 : indicator.width + spacing)

	font {
		family: UI.Font.normal
		pixelSize: UI.Size.pixel14
	}

	QtObject {
		id: d

		readonly property real horizontalPadding: UI.Size.pixel16
	}

	Item {
		id: _mainContainer

		anchors {
			fill: root
			topMargin: root.type === Inputs.TextField.Type.Outlined ? 0 : (root.activeFocus ? UI.Size.pixel16 : 0)
		}

		Media.Icon {
			id: _leftIcon

			anchors {
				left: _mainContainer.left; leftMargin: root.type === Inputs.TextField.Type.Standard ? 0 : d.horizontalPadding;
				verticalCenter: _mainContainer.verticalCenter
			}

			interactive: true
			iconData: root.iconData
			color: root.theme.action.active.toString()
			visible: iconData
			size: !visible ? 0 : bg.height * 0.3
		}
	}

	// Interactive by default but mostly decoration; only a named icon does something and is a Tab stop.
	Binding {
		target: _leftIcon.item
		property: "focusPolicy"
		value: _leftIcon.interactive && _leftIcon.accessibleName !== "" ? Qt.TabFocus : Qt.NoFocus
		when: !!_leftIcon.item
	}

	background: Inputs.InputsBackground {
		id: bg

		theme: root.theme
		rootItem: root
		ignoreDisabledColoring: root.enabled
		showPlaceholder: root.showPlaceholder === null ? (!root.focus && (root.editable ? root.editText : root.currentText) === "" && !root.down && root.placeholderText !== "") : root.showPlaceholder
		leftIcon: _leftIcon
		iconContainer: _mainContainer
		errorAccent: root.errorAccent
		acceptableInput: _textField.acceptableInput && !root.forceErrorState
	}

	contentItem: T.TextField {
		id: _textField

		text: root.editable ? root.editText : root.displayText
		placeholderText: ""
		enabled: root.editable
		autoScroll: root.editable || root.checkable
		readOnly: root.down
		inputMethodHints: root.inputMethodHints
		validator: root.validator
		selectByMouse: root.selectTextByMouse
		verticalAlignment: Text.AlignVCenter

		implicitHeight: 52 * UI.Size.scale
		implicitWidth: (UI.Size.format == UI.Size.Format.Extended ? 319 : 200) * UI.Size.scale

		color: root.theme.text.primary.toString()
		selectedTextColor: acceptableInput ? root.accent.contrastText : root.errorAccent.contrastText
		selectionColor: acceptableInput ? root.accent.main : root.errorAccent.main
		placeholderTextColor: root.theme.text.primary.toString()

		topPadding: root.type === Inputs.TextField.Type.Standard || root.type === Inputs.TextField.Type.Filled ? root.height * 0.3 : 0
	}

	indicator: Media.Icon {
		x: root.mirrored ? root.padding : (root.width - width) - UI.Size.pixel8
		y: root.topPadding + (root.availableHeight - height) / 2
		rotation: root.down ? 180 : 0
		iconData: Media.Icons.light.keyboardArrowDown
		size: UI.Size.pixel22
		color: root.enabled ? root.theme.action.active.toString() : root.theme.action.disabled.toString()

		Behavior on rotation { NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
	}

	delegate: Controls.MenuItem {
		required property int index
		required property var model

		checkable: root.checkable
		implicitHeight: root.delegateHeight
		horizontalPadding: UI.Size.pixel12
		width: ListView.view.width
		useIcons: false
		highlighted: root.highlightedIndex === index
		hoverEnabled: root.hoverEnabled
		color: highlighted || root.currentIndex === index ? root.theme.text.primary : root.theme.text.secondary

		text: model[root.textRole]
	}

	popup: Controls.Menu {
		id: _contextMenu

		width: root.width
		height: Math.min(contentItem.implicitHeight + verticalPadding * 2, root.Window.height - topMargin - bottomMargin)
		transformOrigin: Item.Top
		verticalPadding: UI.Size.pixel8

		y: root.height + 1
		// A Menu takes focus and only navigates its own items, never the combo's rows; the combo handles the keys.
		focus: false
		closePolicy: Controls.Menu.CloseOnEscape | Controls.Menu.CloseOnReleaseOutsideParent

		onAboutToShow: root.down = true
		onAboutToHide: root.down = false

		background: Rectangle {
			implicitWidth: root.width

			radius: UI.Size.pixel12
			color: root.theme.background.main
			border.color: root.theme.action.disabledBackground
		}

		contentItem: ListView {
			id: _listView

			implicitHeight: count > root.delegateCount ? root.delegateCount * root.delegateHeight : contentHeight

			model: root.delegateModel

			clip: true
			currentIndex: root.highlightedIndex

			ScrollBar.vertical: Controls.ScrollBar {
				policy: _listView.contentHeight > height ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
			}
		}
	}
}
