import QtQuick
import QtQuick.Layouts
import qs

// Widget card: header (icon, title, subtitle, extra buttons, reload) over a column of content.
// Fades in on creation; the border lifts on hover.
Rectangle {
    id: card
    property string icon
    property string title
    property string subtitle
    property color iconColor: Theme.muted
    property color subtitleColor: Theme.dim
    property bool reloadable: true
    property bool busy: false          // spins the reload glyph
    property int revealDelay: 0
    default property alias content: body.data
    property alias buttons: extra.data
    signal reload

    implicitWidth: 400
    implicitHeight: col.implicitHeight + 38
    color: Theme.surface
    radius: 16
    border.width: 2   // matches waybar
    border.color: hover.hovered ? Theme.border : Theme.divider
    Behavior on border.color { ColorAnimation { duration: 200 } }

    HoverHandler { id: hover }
    Reveal { target: card; delay: card.revealDelay }

    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 20; topMargin: 18 }
        spacing: 16

        RowLayout {
            spacing: 10
            Text {
                text: card.icon; font.family: Theme.ui; font.pixelSize: 18; color: card.iconColor
                Behavior on color { ColorAnimation { duration: 200 } }
            }
            Text { text: card.title; font.family: Theme.ui; font.pixelSize: 15; font.bold: true; color: Theme.text }
            Text {
                Layout.fillWidth: true
                text: card.subtitle
                elide: Text.ElideRight
                font.family: Theme.ui
                font.pixelSize: 13
                color: card.subtitleColor
                Behavior on color { ColorAnimation { duration: 200 } }
            }
            Row { id: extra; spacing: 4 }
            IconButton {
                visible: card.reloadable
                icon: "󰑐"
                label: "Reload " + card.title
                spinning: card.busy
                onClicked: card.reload()
            }
        }

        ColumnLayout { id: body; Layout.fillWidth: true; spacing: 14 }
    }
}
