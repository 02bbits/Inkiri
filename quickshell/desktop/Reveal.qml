import QtQuick

// Entrance: fade in while settling from 97% scale. Runs once, on creation.
SequentialAnimation {
    id: anim
    required property Item target
    property int delay: 0
    running: true

    PropertyAction { target: anim.target; property: "opacity"; value: 0 }
    PropertyAction { target: anim.target; property: "scale"; value: 0.97 }
    PauseAnimation { duration: anim.delay }
    ParallelAnimation {
        NumberAnimation { target: anim.target; property: "opacity"; to: 1; duration: 450; easing.type: Easing.OutCubic }
        NumberAnimation { target: anim.target; property: "scale"; to: 1; duration: 600; easing.type: Easing.OutCubic }
    }
}
