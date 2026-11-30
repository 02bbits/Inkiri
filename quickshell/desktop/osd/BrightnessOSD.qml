import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Wayland
import qs

Scope {
	id: root

	property real current: 0
	property real max: 1
	property bool shouldShowOsd: false

	Timer {
		id: hideTimer
		interval: 1000
		onTriggered: root.shouldShowOsd = false
	}

	// brightness.sh writes "<output> <percent> <dimmed 0|1>" here on every change,
	// for the laptop panel and DDC monitors alike (brightnessctl only sees the panel).
	property string output: ""
	property bool dimmed: false

	FileView {
		path: Quickshell.env("XDG_RUNTIME_DIR") + "/brightness-osd"
		watchChanges: true
		onFileChanged: reload()
		onLoaded: {
			const parts = text().trim().split(" ");
			if (parts.length < 3) return;
			root.output = parts[0];
			root.current = parseInt(parts[1]);
			root.max = 100;
			root.dimmed = parts[2] === "1";
			if (root.ready) { root.shouldShowOsd = true; hideTimer.restart(); }
			root.ready = true;
		}
	}
	property bool ready: false

	LazyLoader {
		active: root.shouldShowOsd

        PanelWindow {
			screen: Quickshell.screens.find(s => s.name === root.output) ?? null
            WlrLayershell.layer: WlrLayer.Overlay
			anchors.bottom: true
			margins.bottom: screen.height / 12
			exclusiveZone: 0

			implicitWidth: 300
			implicitHeight: 50
			color: "transparent"

			mask: Region {}

			Rectangle {
				anchors.fill: parent
				radius: height / 2
				color: "#80000000"

				RowLayout {
					anchors {
						fill: parent
						leftMargin: 10
						rightMargin: 15
					}

					IconImage {
						implicitSize: 20
						source: Qt.resolvedUrl("brightness.png")
					}

					Rectangle {
						id: track
						Layout.fillWidth: true

						implicitHeight: 10
						radius: 20
						color: "#50ffffff"

						readonly property real fillFraction: Math.min(Math.max(root.current / root.max, 0), 1)

						Rectangle {
							anchors {
								left: parent.left
								top: parent.top
								bottom: parent.bottom
							}

							implicitWidth: track.width * track.fillFraction
							radius: parent.radius
							// below the monitor's hardware minimum (wl-gammarelay-rs dim)
							color: root.dimmed ? Theme.accent : "#ffffff"

							Behavior on implicitWidth {
								NumberAnimation { duration: 100 }
							}
						}
					}
				}
			}
		}
	}
}
