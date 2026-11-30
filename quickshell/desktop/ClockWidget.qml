import QtQuick
import Quickshell
import qs

// Analog dial (12 bar ticks, hour + minute hands) over a digital time and the date.
// Minute precision: one wakeup a minute; the hands glide to each new minute.
Column {
    id: root
    spacing: 18

    Reveal { target: root }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Item {
        width: 260
        height: 260
        anchors.horizontalCenter: parent.horizontalCenter
        Accessible.role: Accessible.Graphic
        Accessible.name: "Analog clock"

        Repeater {
            model: 12
            Item {
                required property int index
                anchors.fill: parent
                rotation: index * 30
                Rectangle { x: 127; y: 4; width: 6; height: 26; radius: 3; color: Theme.text }
            }
        }
        Item {
            anchors.fill: parent
            rotation: (clock.hours % 12 + clock.minutes / 60) * 30
            Behavior on rotation { RotationAnimation { duration: 700; direction: RotationAnimation.Shortest; easing.type: Easing.OutBack; easing.overshoot: 0.8 } }
            Rectangle { x: 127; y: 66; width: 6; height: 68; radius: 3; color: Theme.text }
        }
        Item {
            anchors.fill: parent
            rotation: clock.minutes * 6
            Behavior on rotation { RotationAnimation { duration: 700; direction: RotationAnimation.Shortest; easing.type: Easing.OutBack; easing.overshoot: 0.8 } }
            Rectangle { x: 128; y: 26; width: 4; height: 108; radius: 2; color: Theme.text }
        }
        Rectangle { x: 122; y: 122; width: 16; height: 16; radius: 8; color: Theme.text }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatTime(clock.date, "HH:mm")
        font.family: Theme.display
        font.pixelSize: 104
        font.weight: Font.Bold
        font.letterSpacing: -2
        color: Theme.text
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDate(clock.date, "dddd, d MMMM yyyy")
        font.family: Theme.display
        font.pixelSize: 18
        color: Theme.muted
    }
}
