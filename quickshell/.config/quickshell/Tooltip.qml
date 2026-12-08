import QtQuick

// Popup shown above its parent. "Key:" prefixes are highlighted with the accent color;
// with highlightFirstLine the first line is used as a heading.
Rectangle {
    id: tip

    property string text: ""
    property bool shown: false
    property bool highlightFirstLine: false

    function format(raw) {
        const accent = "<font color='" + Colors.accent + "'><b>";
        return raw.split("\n").map((line, i) => {
            if (highlightFirstLine && i === 0)
                return accent + line + "</b></font>";
            return line.replace(/^([^:]+:)/, accent + "$1</b></font>");
        }).join("<br>");
    }

    visible: opacity > 0
    opacity: shown && text !== "" ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 120 } }

    anchors.bottom: parent.top
    anchors.bottomMargin: 10
    anchors.horizontalCenter: parent.horizontalCenter
    width: label.implicitWidth + 24
    height: label.implicitHeight + 16
    color: Colors.base
    border.color: Colors.accent
    border.width: 1
    radius: Style.radius
    z: 100

    Text {
        id: label
        anchors.centerIn: parent
        text: tip.format(tip.text)
        textFormat: Text.StyledText
        color: Colors.text
        font.pixelSize: 12
        font.family: Style.fontFamily
        lineHeight: 1.2
    }
}
