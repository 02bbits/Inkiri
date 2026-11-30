import QtQuick
import qs

// Square Nerd Font glyph button. `active` = selected look (hover fill + border);
// `spinning` turns the glyph while something loads.
Rectangle {
    id: btn
    property string icon
    property string label
    property bool active: false
    property bool spinning: false
    property int size: 36
    signal clicked

    implicitWidth: size
    implicitHeight: size
    radius: 10
    color: active || mouse.containsMouse ? Theme.hover : "transparent"
    border.width: 1
    border.color: active ? Theme.border : "transparent"
    scale: mouse.pressed ? 0.9 : 1
    Accessible.role: Accessible.Button
    Accessible.name: label

    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on border.color { ColorAnimation { duration: 140 } }
    Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

    Text {
        id: glyph
        anchors.centerIn: parent
        text: btn.icon
        font.family: Theme.ui
        font.pixelSize: 16
        color: btn.active || mouse.containsMouse ? Theme.text : Theme.dim
        Behavior on color { ColorAnimation { duration: 140 } }
    }

    RotationAnimator {
        target: glyph
        from: 0
        to: 360
        duration: 700
        loops: Animation.Infinite
        alwaysRunToEnd: true
        running: btn.spinning
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }
}
