// Desktop widgets + volume/brightness OSDs, all in one quickshell process.
// Run: quickshell -p ~/.config/quickshell/desktop   (niri starts it at login)
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Niri
import qs.osd

ShellRoot {
    id: root

    // the main display = niri's `output "X" { … focus-at-startup }`
    property string mainOutput: ""
    property bool ready: false
    readonly property var mainScreen: Quickshell.screens.find(s => s.name === mainOutput) ?? Quickshell.screens[0]

    // Widgets show only on the main output's last workspace (the always-empty one, Mod+0).
    // Niri's event stream drives this; no niri IPC answer yet = show them.
    readonly property bool onDesk: {
        const ws = Niri.workspaces.values.filter(w => w.output === mainScreen?.name);
        if (!ws.length) return true;
        return ws.reduce((last, w) => w.idx > last.idx ? w : last).active;
    }

    Process {
        running: true
        command: ["awk", '/^output /{o=$2} /focus-at-startup/{gsub(/"/,"",o); print o; exit}',
            Quickshell.env("HOME") + "/.config/niri/config.kdl"]
        stdout: StdioCollector { onStreamFinished: root.mainOutput = text.trim() }
        onExited: root.ready = true
    }

    BrightnessOSD {}
    VolumeOSD {}

    // Bottom layer: windows cover the widgets, and covered surfaces get no frame callbacks.
    component Desk: PanelWindow {
        screen: root.mainScreen
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "quickshell-desktop"
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: 0
        color: "transparent"
        visible: root.onDesk
        anchors.top: true
        margins.top: 88
    }

    LazyLoader {
        active: root.ready
        Desk {
            id: leftDesk
            anchors.left: true
            anchors.bottom: true
            margins.left: 96
            margins.bottom: 48
            // the journal's input takes the keyboard only after a click
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
            implicitWidth: 440

            Column {
                id: left
                width: 440
                spacing: 40
                ClockWidget { id: clockW; anchors.horizontalCenter: parent.horizontalCenter }
                QuoteWidget { id: quoteW; width: parent.width }
            }
        }
    }

    LazyLoader {
        active: root.ready
        Desk {
            anchors.right: true
            margins.right: 96
            implicitWidth: 400
            implicitHeight: right.implicitHeight

            Column {
                id: right
                width: 400
                spacing: 24
                FocusWidget { width: parent.width }
            }
        }
    }
}
