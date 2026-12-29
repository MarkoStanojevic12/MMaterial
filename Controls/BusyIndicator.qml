import QtQuick

import MMaterial.UI as UI
import MMaterial.Media as Media

Item {
    id: root

    property alias animation: animation
    property bool show: false
    property real size: 150 * UI.Size.scale

    implicitHeight: root.size
    implicitWidth: root.size

    visible: opacity > 0 // Change the "show" property instead of "visible" to animate the component properly

    layer.enabled: root.visible && root.opacity < 1
    layer.smooth: true

    states: [
        State {
            name: "show"
            when: root.show

            PropertyChanges {
                target: root

                opacity: 1
                scale: 1
            }
        },
        State {
            name: "hide"
            when: !root.show

            PropertyChanges {
                target: root

                opacity: 0
                scale: 1.2
            }
        }
    ]

    transitions: [
        Transition {
            from: "show"
            to: "hide"

            ParallelAnimation {
				UI.EasedAnimation {
                    target: root
                    property: "opacity"
                    duration: 250
                }

				UI.EasedAnimation {
                    target: root
                    property: "scale"
                    duration: 350
                }
            }
        },

        Transition {
            from: "hide"
            to: "show"

            SequentialAnimation {
                PropertyAction {
                    target: root
                    property: "scale"
                    value: 1.2
                }

                NumberAnimation {
                    target: root
                    property: "opacity"
                    duration: 550
                    easing.type: Easing.InQuad
                }

				UI.EasedAnimation {
                    target: root
                    property: "scale"
                    duration: 350
                }
            }
        }
    ]

    QtObject {
		id: d

        property real radius: root.height * 0.26
    }

    Rectangle {
        id: thinRect

        color: "transparent"
		radius: d.radius * 1.35
        anchors.fill: root
        opacity: 0.1

        border {
            width: UI.Size.pixel8 * (root.size / (150 * UI.Size.scale))
            color: UI.Theme.primary.light
        }
    }

    Rectangle {
        id: thickRect

        color: "transparent"
		radius: d.radius
        opacity: 0.2

        anchors {
            fill: root
            margins: root.height * 0.14
        }

        border {
            width: 3 * UI.Size.scale  * (root.size / (150 * UI.Size.scale))
            color: UI.Theme.primary.light
        }
    }

    Media.Icon {
        id: _logo

        size: root.width * 0.3
        anchors.centerIn: root

        iconData: Media.Icons.heavy.logo
		color: UI.Theme.primary.main.toString()
    }

    // No Animator types here: a looping Animator keeps the render thread drawing on its own,
    // and every other GUI-thread animation in the window then only updates every second vsync.
	ParallelAnimation {
		id: animation

		property real duration: 1900

        loops: Animation.Infinite
		running: root.visible

        SequentialAnimation {
            NumberAnimation {
                id: scaleAnimator1
                target: _logo
                property: "scale"

                from: 1
                to: 0.75
                duration: animation.duration * 0.55
                easing.type: Easing.InOutQuart
            }

            NumberAnimation {
                id: scaleAnimator2
                target: _logo
                property: "scale"

                from: 0.75
                to: 1
                duration: animation.duration * 0.35
                easing.type: Easing.InOutQuart
            }
        }

        SequentialAnimation {
            ParallelAnimation {
                NumberAnimation {
                    target: thinRect
                    property: "scale"

                    from: 1
                    to: 0.6
                    duration: scaleAnimator1.duration
                    easing.type: Easing.InOutQuart
                }
                NumberAnimation {
                    target: thickRect
                    property: "scale"

                    from: 1
                    to: 1.3
                    duration: scaleAnimator1.duration
                    easing.type: Easing.InOutQuart
                }
                NumberAnimation {
                    target: _logo
                    property: "opacity"

                    from: 1
                    to: 0.45
                    duration: scaleAnimator1.duration
                    easing.type: scaleAnimator1.easing.type
                }
                NumberAnimation {
                    target: thinRect
                    property: "opacity"

                    from: 0.1
                    to: 0.45
                    duration: scaleAnimator1.duration
                    easing.type: scaleAnimator1.easing.type
                }
            }

            ParallelAnimation {
                NumberAnimation {
                    target: thinRect
                    property: "scale"

                    from: 0.6
                    to: 1
                    duration: scaleAnimator2.duration
                    easing.type: Easing.InOutQuart
                }
                NumberAnimation {
                    target: thickRect
                    property: "scale"

                    from: 1.3
                    to: 1
                    duration: scaleAnimator2.duration
                    easing.type: Easing.InOutQuart
                }
                NumberAnimation {
                    target: _logo
                    property: "opacity"

                    from: 0.45
                    to: 1
                    duration: scaleAnimator2.duration
                    easing.type: scaleAnimator2.easing.type
                }
                NumberAnimation {
                    target: thinRect
                    property: "opacity"

                    from: 0.45
                    to: 0.1
                    duration: scaleAnimator1.duration
                    easing.type: scaleAnimator1.easing.type
                }
            }
        }

        NumberAnimation {
            target: thickRect
            property: "rotation"

            from: 0
            to: 360
            duration: animation.duration
            easing.type: Easing.InOutQuart
        }

        NumberAnimation {
            target: thinRect
            property: "rotation"

            from: 0
            to: -360
            duration: animation.duration
            easing.type: Easing.InOutQuart
        }
    }
}
