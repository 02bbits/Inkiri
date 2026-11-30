import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import Quickshell.Wayland
import qs

Scope {
	id: root

	// Highest volume your setup allows (150%)
	readonly property real maxVolume: 1.5

	PwObjectTracker {
		objects: [ Pipewire.defaultAudioSink ]
	}

	Connections {
		target: Pipewire.defaultAudioSink?.audio

		function onVolumeChanged() {
			root.shouldShowOsd = true;
			hideTimer.restart();
		}
	}

	property bool shouldShowOsd: false

	Timer {
		id: hideTimer
		interval: 1000
		onTriggered: root.shouldShowOsd = false
	}

	LazyLoader {
		active: root.shouldShowOsd

        PanelWindow {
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
						implicitSize: 30
						source: Qt.resolvedUrl("volume-3.svg")
					}

					Rectangle {
						id: track
						Layout.fillWidth: true

						implicitHeight: 10
						radius: 20
						color: "#50ffffff"

						readonly property real volume: Pipewire.defaultAudioSink?.audio.volume ?? 0
						// Fraction of the bar filled, scaled against maxVolume, clamped to [0,1]
						readonly property real fillFraction: Math.min(Math.max(volume / root.maxVolume, 0), 1)

						// Fill bar
						Rectangle {
							anchors {
								left: parent.left
								top: parent.top
								bottom: parent.bottom
							}

							implicitWidth: track.width * track.fillFraction
							radius: parent.radius

							// Turn a warning color once past 100%
							color: track.volume > 1.0 ? Theme.accent : "#ffffff"

							Behavior on implicitWidth {
								NumberAnimation { duration: 100 }
							}
						}

						// Tick mark showing where 100% sits, since max is now 150%
						Rectangle {
							visible: root.maxVolume > 1.0
							width: 2
							height: parent.height
							color: "#80ffffff"
							x: parent.width * (1.0 / root.maxVolume) - width / 2
						}
					}
				}
			}
		}
	}
}
