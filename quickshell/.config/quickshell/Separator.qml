import QtQuick

// Thin vertical divider between bar groups
Rectangle {
    width: 1
    height: 18
    color: Colors.separator
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
}
