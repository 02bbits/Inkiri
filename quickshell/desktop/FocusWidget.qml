import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import qs

// Pomodoro on the same timer as rofi/timer.sh: reads its state file (rewritten only on
// start/pause/resume/stop), drives it with `timer.sh start|toggle|stop`.
Card {
    id: card
    icon: "󱎫"
    title: "Focus"
    subtitle: phase === "idle" ? "" : phase
    onReload: file.reload()
    revealDelay: 160

    readonly property string script: Quickshell.env("HOME") + "/.config/scripts/rofi/timer.sh"
    property string phase: "idle"   // idle | running | paused
    property int arg: 0             // running: end epoch; paused: seconds left
    property int total: 0
    property int preset: 25

    // seconds tick only while a countdown runs
    SystemClock { id: clock; precision: SystemClock.Seconds; enabled: card.phase === "running" }

    readonly property int secs: phase === "running" ? Math.max(0, arg - Math.floor(clock.date.getTime() / 1000))
                              : phase === "paused" ? arg : preset * 60
    // the drawn ring eases to each new value (once a second while running)
    property real ring: progress
    Behavior on ring { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
    readonly property real progress: phase === "idle" || total <= 0 ? 0 : secs / total

    FileView {
        id: file
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/timer.state"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const [s, a, t] = text().trim().split(" ");
            card.phase = s === "running" && +a <= Date.now() / 1000 ? "idle" : (s || "idle");
            card.arg = +a || 0;
            card.total = +t || 0;
        }
        // first run: create the file so there is something to watch
        onLoadFailed: setText("idle 0 0\n")
    }

    function run(...args) { Quickshell.execDetached(["bash", script, ...args]); }

    Item {
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: 168
        implicitHeight: 168

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Theme.divider
                strokeWidth: 6
                fillColor: "transparent"
                PathAngleArc { centerX: 84; centerY: 84; radiusX: 74; radiusY: 74; startAngle: 0; sweepAngle: 360 }
            }
            ShapePath {
                strokeColor: card.phase === "paused" ? Theme.accentDim : Theme.accent
                Behavior on strokeColor { ColorAnimation { duration: 250 } }
                strokeWidth: card.ring > 0.001 ? 6 : 0
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc { centerX: 84; centerY: 84; radiusX: 74; radiusY: 74; startAngle: -90; sweepAngle: 360 * card.ring }
            }
        }

        Text {
            anchors.centerIn: parent
            text: Math.floor(card.secs / 60) + ":" + String(card.secs % 60).padStart(2, "0")
            font.family: Theme.display
            font.pixelSize: 40
            font.weight: Font.Light
            font.letterSpacing: -1
            color: card.phase === "running" ? Theme.text : Theme.muted
            Behavior on color { ColorAnimation { duration: 250 } }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Repeater {
            model: card.phase === "paused" ? [] : [25, 10, 5]
            Rectangle {
                required property int modelData
                readonly property bool on: card.preset === modelData
                implicitWidth: label.implicitWidth + 24
                implicitHeight: 36
                radius: 10
                color: on || chip.containsMouse ? Theme.hover : "transparent"
                border.width: 1
                border.color: on ? Theme.border : "transparent"
                scale: chip.pressed ? 0.92 : 1
                Behavior on color { ColorAnimation { duration: 140 } }
                Behavior on border.color { ColorAnimation { duration: 140 } }
                Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                Accessible.role: Accessible.Button
                Accessible.name: modelData + " minutes"
                Text {
                    id: label
                    anchors.centerIn: parent
                    text: modelData
                    font.family: Theme.ui
                    font.pixelSize: 13
                    color: parent.on ? Theme.text : Theme.muted
                }
                MouseArea {
                    id: chip
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        card.preset = modelData;
                        if (card.phase === "running") card.run("start", modelData);
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }

        Rectangle {
            implicitWidth: 44
            implicitHeight: 44
            radius: 12
            color: Theme.text
            opacity: play.containsMouse ? 0.88 : 1
            scale: play.pressed ? 0.92 : 1
            Behavior on opacity { NumberAnimation { duration: 140 } }
            Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
            Accessible.role: Accessible.Button
            Accessible.name: card.phase === "running" ? "Pause timer" : card.phase === "paused" ? "Resume timer" : "Start timer"
            Text {
                anchors.centerIn: parent
                text: card.phase === "running" ? "󰏤" : "󰐊"
                font.family: Theme.ui
                font.pixelSize: 20
                color: Theme.base
            }
            MouseArea {
                id: play
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: card.phase === "idle" ? card.run("start", card.preset) : card.run("toggle")
            }
        }

        Rectangle {
            visible: card.phase !== "idle"
            implicitWidth: 44
            implicitHeight: 44
            radius: 12
            color: stop.containsMouse ? Theme.hover : "transparent"
            border.width: 1
            border.color: Theme.border
            scale: stop.pressed ? 0.92 : 1
            Behavior on color { ColorAnimation { duration: 140 } }
            Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
            Accessible.role: Accessible.Button
            Accessible.name: "Stop timer"
            Text {
                anchors.centerIn: parent
                text: "󰓛"
                font.family: Theme.ui
                font.pixelSize: 18
                color: Theme.muted
            }
            MouseArea {
                id: stop
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: card.run("stop")
            }
        }
    }
}
