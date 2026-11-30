import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs

// One quote a day from quotes.txt ("text|author" per line), picked by day of year;
// the button steps to the next one (cross-fade).
ColumnLayout {
    id: root
    spacing: 12

    property var quotes: []
    property int offset: 0
    readonly property var quote: {
        if (!quotes.length) return ["", ""];
        const d = clock.date;
        const day = Math.floor((d - new Date(d.getFullYear(), 0, 0)) / 86400000);
        return quotes[(day + offset) % quotes.length];
    }

    SystemClock { id: clock; precision: SystemClock.Hours }
    Reveal { target: root; delay: 80 }

    FileView {
        path: Quickshell.shellDir + "/quotes.txt"
        onLoaded: root.quotes = text().split("\n").filter(l => l.includes("|")).map(l => l.split("|"))
    }

    SequentialAnimation {
        id: next
        NumberAnimation { target: words; property: "opacity"; to: 0; duration: 160; easing.type: Easing.InCubic }
        ScriptAction { script: root.offset++ }
        NumberAnimation { target: words; property: "opacity"; to: 1; duration: 320; easing.type: Easing.OutCubic }
    }

    ColumnLayout {
        id: words
        Layout.fillWidth: true
        spacing: 12

        Text {
            Layout.fillWidth: true
            Layout.leftMargin: 8
            Layout.rightMargin: 8
            text: root.quote[0]
            wrapMode: Text.WordWrap
            lineHeight: 1.45
            font.family: Theme.display
            font.pixelSize: 19
            color: Theme.text
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 8
            Text {
                Layout.fillWidth: true
                text: root.quote[1]
                font.family: Theme.display
                font.pixelSize: 14
                color: Theme.dim
            }
            IconButton { icon: "󰑐"; label: "Next quote"; onClicked: if (!next.running) next.start() }
        }
    }
}
