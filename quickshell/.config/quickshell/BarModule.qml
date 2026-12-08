import QtQuick

// A bar widget: padded row of content with a rounded hover highlight,
// click/scroll handling and an optional tooltip.
Item {
    id: root

    default property alias content: row.data
    property alias spacing: row.spacing
    property alias acceptedButtons: mouse.acceptedButtons
    property int hpad: Style.padding
    property bool interactive: true
    property string tooltip: ""
    property bool tooltipHeading: false
    readonly property bool hovered: mouse.containsMouse

    signal clicked(var mouse)
    signal scrolled(var wheel)

    implicitWidth: row.implicitWidth + hpad * 2
    implicitHeight: Style.barHeight
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 6
        anchors.bottomMargin: 6
        radius: Style.radius
        color: Colors.hover
        opacity: root.interactive && root.hovered ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: m => root.clicked(m)
        onWheel: w => root.scrolled(w)
    }

    Tooltip {
        text: root.tooltip
        shown: root.hovered
        highlightFirstLine: root.tooltipHeading
    }
}
