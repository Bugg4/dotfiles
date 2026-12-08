import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts

ShellRoot {
    PanelWindow {
        id: panel
        anchors {
            bottom: true
            left: true
            right: true
        }
        margins {
            left: 10
            right: 10
            bottom: 10
            top: 0
        }
        implicitHeight: 150
        exclusiveZone: 40
        color: Colors.transparent

        mask: Region {
            item: barBackground
        }

        QtObject {
            id: globals
            readonly property string fontFamily: "Inter"
            readonly property string iconFont: "JetBrainsMono Nerd Font"
        }

        // Active media player: prefer the one currently playing
        readonly property var player: Mpris.players.values.find(p => p.isPlaying) || Mpris.players.values[0] || null

        // Window class -> icon (keys lowercase, lookup is case-insensitive)
        function getIcon(cls) {
            const icons = {
                "brave-browser": "󰈹",
                "alacritty": "󰆍",
                "code-oss": "󰨞",
                "discord": "󰙯",
                "spotify": "",
                "thunar": "󰉋",
                "pavucontrol": "󰓃",
                "com.microsoft.vscode": "󰨞",
                "org.kde.dolphin": "󰉋",
                "dolphin": "󰉋",
                "fsearch": "󰍉",
                "mpv": "󰐹"
            };
            return icons[(cls || "").toLowerCase()] || "󰖲";
        }

        // Helper to format tooltips with styled keys
        function formatTooltip(text, isAudio) {
            if (!text) return "";
            var lines = text.split("\n");
            for (var i = 0; i < lines.length; i++) {
                var line = lines[i];
                if (isAudio && i === 0 && line.indexOf(":") === -1) {
                    lines[i] = "<font color='" + Colors.accent + "'><b>" + line + "</b></font>";
                } else {
                    lines[i] = line.replace(/^([^:\n]+:)/, "<font color='" + Colors.accent + "'><b>$1</b></font>");
                }
            }
            return lines.join("<br>");
        }

        // Helper to capitalize first letter
        function capitalize(str) {
            if (!str) return "";
            return str.charAt(0).toUpperCase() + str.slice(1);
        }

        // Border + Background Rectangle
        Rectangle {
            id: barBackground
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 40
            color: Colors.base
            border.color: Colors.accent
            border.width: 1
            radius: 10
        }

        Item {
            id: barContainer
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 40

            // Logo
            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 20
                text: ""
                color: Colors.accent
                font.pixelSize: 24
                font.family: globals.iconFont
            }

            // Separator after logo
            Rectangle {
                id: logoSeparator
                anchors.left: parent.left
                anchors.leftMargin: 54
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: parent.height - 10
                color: Colors.separator
            }

            // Media Controls Container (properly sized to center controls)
            Item {
                id: mediaControlsContainer
                anchors.left: logoSeparator.right
                anchors.verticalCenter: parent.verticalCenter
                width: 130
                height: parent.height

                property var currentPlayer: panel.player

                Row {
                    spacing: 24
                    anchors.centerIn: parent
                    visible: mediaControlsContainer.currentPlayer !== null

                    // Previous button
                    Text {
                        readonly property bool enabled_: !!mediaControlsContainer.currentPlayer && mediaControlsContainer.currentPlayer.canGoPrevious
                        text: "󰒮"
                        color: Colors.accent
                        font.pixelSize: 20
                        font.family: globals.iconFont
                        anchors.verticalCenter: parent.verticalCenter
                        verticalAlignment: Text.AlignVCenter
                        opacity: !enabled_ ? 0.5 : (previousMouse.containsMouse ? 0.8 : 1.0)

                        MouseArea {
                            id: previousMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            hoverEnabled: true
                            onClicked: if (parent.enabled_) mediaControlsContainer.currentPlayer.previous()
                        }
                    }

                    // Play/Pause button
                    Text {
                        text: mediaControlsContainer.currentPlayer && mediaControlsContainer.currentPlayer.playbackState === MprisPlaybackState.Playing ? "󰏤" : "󰐊"
                        color: Colors.accent
                        font.pixelSize: 20
                        font.family: globals.iconFont
                        anchors.verticalCenter: parent.verticalCenter
                        verticalAlignment: Text.AlignVCenter
                        opacity: playMouse.containsMouse ? 0.8 : 1.0

                        MouseArea {
                            id: playMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (mediaControlsContainer.currentPlayer) {
                                    if (mediaControlsContainer.currentPlayer.playbackState === MprisPlaybackState.Playing) {
                                        if (mediaControlsContainer.currentPlayer.canPause) {
                                            mediaControlsContainer.currentPlayer.pause();
                                        }
                                    } else {
                                        if (mediaControlsContainer.currentPlayer.canPlay) {
                                            mediaControlsContainer.currentPlayer.play();
                                        }
                                    }
                                }
                            }
                            hoverEnabled: true
                        }
                    }

                    // Next button
                    Text {
                        readonly property bool enabled_: !!mediaControlsContainer.currentPlayer && mediaControlsContainer.currentPlayer.canGoNext
                        text: "󰒭"
                        color: Colors.accent
                        font.pixelSize: 20
                        font.family: globals.iconFont
                        anchors.verticalCenter: parent.verticalCenter
                        verticalAlignment: Text.AlignVCenter
                        opacity: !enabled_ ? 0.5 : (nextMouse.containsMouse ? 0.8 : 1.0)

                        MouseArea {
                            id: nextMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            hoverEnabled: true
                            onClicked: if (parent.enabled_) mediaControlsContainer.currentPlayer.next()
                        }
                    }
                }
            }

            // Separator after media controls
            Rectangle {
                id: mediaControlsSeparator
                anchors.left: mediaControlsContainer.right
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: parent.height - 10
                color: Colors.separator
                visible: mediaControlsContainer.currentPlayer !== null
            }

            // Media Info (song text)
            Item {
                id: mediaInfo
                anchors.left: mediaControlsSeparator.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 10
                width: parent.width / 3 - 20
                height: parent.height

                property var currentPlayer: panel.player

                Row {
                    spacing: 10
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 5

                    Text {
                        text: "󰎈"
                        color: Colors.accent
                        font.pixelSize: 20
                        font.family: globals.iconFont
                        anchors.verticalCenter: parent.verticalCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Text {
                        text: {
                            const p = mediaInfo.currentPlayer;
                            if (!p) return "No media playing";
                            const artist = p.trackArtist || "";
                            const title = p.trackTitle || "";
                            if (artist && title) return artist + " - " + title;
                            return title || p.identity || "";
                        }
                        width: mediaInfo.width - 45
                        elide: Text.ElideRight
                        color: Colors.text
                        font.pixelSize: 16
                        font.family: globals.fontFamily
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Workspaces
            Row {
                id: workspaces
                anchors.centerIn: parent
                anchors.leftMargin: 0
                spacing: 12

                Repeater {
                    model: 4 // Number of workspaces (matches SUPER+1..4)

                    Rectangle {
                        width: (Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === (index + 1)) ? 40 : 20
                        height: 20
                        radius: 10
                        color: (Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === (index + 1)) ? Colors.accent : Colors.separator

                        // Smooth animation for width changes
                        Behavior on width {
                            NumberAnimation {
                                duration: 200
                                easing.type: Easing.OutCubic
                            }
                        }

                        // Smooth animation for color changes
                        Behavior on color {
                            ColorAnimation {
                                duration: 200
                                easing.type: Easing.OutCubic
                            }
                        }

                        MouseArea {
                            id: wsMouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + (index + 1) + " })")
                        }

                        // Peek Popup (Uniform Style)
                        Rectangle {
                            visible: wsMouseArea.containsMouse
                            anchors.bottom: parent.top
                            anchors.bottomMargin: 12
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Math.max(120, peekCol.implicitWidth + 24)
                            height: peekCol.implicitHeight + 16
                            color: Colors.base
                            border.color: Colors.accent
                            border.width: 1
                            radius: 8
                            z: 100

                            Column {
                                id: peekCol
                                anchors.centerIn: parent
                                spacing: 8

                                Text {
                                    text: "Workspace " + (index + 1)
                                    color: Colors.accent
                                    font.bold: true
                                    font.pixelSize: 12
                                    font.family: globals.fontFamily
                                }

                                Repeater {
                                    model: Hyprland.toplevels.values.filter(t => t.workspace && t.workspace.id === (index + 1))

                                    Row {
                                        spacing: 8
                                        Text {
                                            text: panel.getIcon(modelData.class)
                                            color: Colors.accent
                                            font.pixelSize: 14
                                            font.family: globals.iconFont
                                        }
                                        Text {
                                            text: modelData.title.length > 20 ? modelData.title.substring(0, 20) + "..." : modelData.title
                                            color: Colors.text
                                            font.pixelSize: 12
                                            font.family: globals.fontFamily
                                        }
                                    }
                                }

                                // Show message if empty
                                Text {
                                    visible: Hyprland.toplevels.values.filter(t => t.workspace && t.workspace.id === (index + 1)).length === 0
                                    text: "Empty"
                                    color: Colors.separator
                                    font.pixelSize: 11
                                    font.family: globals.fontFamily
                                    font.italic: true
                                }
                            }
                        }
                    }
                }
            }

            // Right Side Widgets (Audio, Date, Time)
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                spacing: 15

                SystemClock {
                    id: clock
                    precision: SystemClock.Seconds
                }

                // System Tray
                Row {
                    id: tray
                    spacing: 10
                    visible: SystemTray.items.values.length > 0
                    anchors.verticalCenter: parent.verticalCenter

                    Repeater {
                        model: SystemTray.items

                        Item {
                            id: trayItem
                            required property var modelData
                            width: 22
                            height: 40

                            IconImage {
                                anchors.centerIn: parent
                                implicitSize: 18
                                opacity: trayMouse.containsMouse ? 0.6 : 1.0
                                source: {
                                    // Some apps (e.g. Steam) pass an icon theme path; load the file directly
                                    const icon = trayItem.modelData.icon;
                                    if (icon.includes("?path=")) {
                                        const [name, path] = icon.split("?path=");
                                        return "file://" + path + "/" + name.slice(name.lastIndexOf("/") + 1);
                                    }
                                    return icon;
                                }
                            }

                            MouseArea {
                                id: trayMouse
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                                cursorShape: Qt.PointingHandCursor
                                hoverEnabled: true
                                onClicked: mouse => {
                                    const item = trayItem.modelData;
                                    if (mouse.button === Qt.MiddleButton) {
                                        item.secondaryActivate();
                                    } else if (mouse.button === Qt.RightButton || item.onlyMenu) {
                                        if (item.hasMenu) {
                                            const pos = trayItem.mapToItem(null, 0, 0);
                                            item.display(panel, pos.x, pos.y);
                                        }
                                    } else {
                                        item.activate();
                                    }
                                }
                                onWheel: wheel => trayItem.modelData.scroll(wheel.angleDelta.y, false)
                            }

                            // Tray Tooltip (Uniform Style)
                            Rectangle {
                                readonly property string label: trayItem.modelData.tooltipTitle || trayItem.modelData.title || trayItem.modelData.id
                                visible: trayMouse.containsMouse && label !== ""
                                anchors.bottom: parent.top
                                anchors.bottomMargin: 12
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: trayTooltipText.implicitWidth + 24
                                height: trayTooltipText.implicitHeight + 16
                                color: Colors.base
                                border.color: Colors.accent
                                border.width: 1
                                radius: 8
                                z: 100

                                Text {
                                    id: trayTooltipText
                                    anchors.centerIn: parent
                                    text: parent.label
                                    color: Colors.text
                                    font.pixelSize: 12
                                    font.family: globals.fontFamily
                                }
                            }
                        }
                    }
                }

                // Separator (hidden with an empty tray)
                Rectangle {
                    visible: tray.visible
                    width: 2
                    height: 30
                    color: Colors.separator
                    anchors.verticalCenter: parent.verticalCenter
                }

                // Network
                Item {
                    id: networkMonitor
                    width: netRow.implicitWidth + 20
                    height: 40
                    anchors.verticalCenter: parent.verticalCenter

                    property string netText: "󰌙 Disconnected"
                    property string netIcon: ""
                    property string netClass: "disconnected"
                    property string netTooltip: ""

                    Process {
                        id: netProcess
                        running: true
                        command: ["python3", Quickshell.shellDir + "/network.py"]
                        stdout: SplitParser {
                            onRead: data => {
                                try {
                                    var parsed = JSON.parse(data);
                                    networkMonitor.netText = parsed.text || "󰌙 Disconnected";
                                    networkMonitor.netIcon = parsed.alt || "";
                                    networkMonitor.netClass = parsed.class || "disconnected";
                                    networkMonitor.netTooltip = parsed.tooltip || "";
                                } catch (e) {}
                            }
                        }
                    }

                    Row {
                        id: netRow
                        spacing: 8
                        anchors.centerIn: parent

                        Text {
                            text: networkMonitor.netIcon
                            color: Colors.accent
                            font.pixelSize: 20
                            font.family: globals.iconFont
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: networkMonitor.netText
                            color: Colors.text
                            font.pixelSize: 14
                            font.family: "Mono"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        id: netMouseArea
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: true
                        onClicked: {
                            netSelectProcess.running = true;
                        }
                        onEntered: netRow.opacity = 0.8
                        onExited: netRow.opacity = 1.0
                    }

                    // Network Tooltip (Uniform Style)
                    Rectangle {
                        visible: netMouseArea.containsMouse && networkMonitor.netTooltip !== ""
                        anchors.bottom: parent.top
                        anchors.bottomMargin: 12
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: netTooltipText.implicitWidth + 24
                        height: netTooltipText.implicitHeight + 16
                        color: Colors.base
                        border.color: Colors.accent
                        border.width: 1
                        radius: 8
                        z: 100

                        Text {
                            id: netTooltipText
                            anchors.centerIn: parent
                            text: panel.formatTooltip(networkMonitor.netTooltip, false)
                            textFormat: Text.StyledText
                            color: Colors.text
                            font.pixelSize: 12
                            font.family: globals.fontFamily
                            lineHeight: 1.2
                        }
                    }

                    Process {
                        id: netSelectProcess
                        command: ["python3", Quickshell.shellDir + "/network.py", "--select"]
                    }
                }

                // Separator
                Rectangle {
                    width: 2
                    height: 30
                    color: Colors.separator
                    anchors.verticalCenter: parent.verticalCenter
                }

                // Blue light filter (hyprsunset), only visible when enabled
                Item {
                    id: sunsetWidget
                    visible: enabled_
                    width: sunsetRow.implicitWidth
                    height: 40
                    anchors.verticalCenter: parent.verticalCenter

                    property bool enabled_: false
                    property int temperature: 0

                    function parseStatus(raw) {
                        var parts = (raw || "").trim().split(" ");
                        sunsetWidget.enabled_ = parts[0] === "on";
                        sunsetWidget.temperature = parseInt(parts[1]) || 0;
                    }

                    // Status file written by ~/.local/bin/hyprsunset-ctl
                    FileView {
                        id: sunsetStatus
                        path: Quickshell.env("XDG_RUNTIME_DIR") + "/hyprsunset-status"
                        watchChanges: true
                        onFileChanged: reload()
                        onLoaded: sunsetWidget.parseStatus(text())
                        onLoadFailed: sunsetWidget.enabled_ = false
                    }

                    Process {
                        id: sunsetCtl
                        property string action: "status"
                        command: ["hyprsunset-ctl", action]
                    }

                    function run(action) {
                        sunsetCtl.action = action;
                        sunsetCtl.running = true;
                    }

                    Component.onCompleted: run("status")

                    Row {
                        id: sunsetRow
                        spacing: 5
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            text: "󰖔"
                            color: Colors.accent
                            font.pixelSize: 20
                            font.family: globals.iconFont
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: sunsetWidget.temperature + "K"
                            color: Colors.text
                            font.pixelSize: 16
                            font.family: globals.fontFamily
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    // Click: toggle off, scroll: adjust temperature
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: true
                        onClicked: sunsetWidget.run("toggle")
                        onWheel: wheel => sunsetWidget.run(wheel.angleDelta.y > 0 ? "up" : "down")
                        onEntered: sunsetRow.opacity = 0.6
                        onExited: sunsetRow.opacity = 1.0
                    }
                }

                // Separator (hidden together with the hyprsunset widget)
                Rectangle {
                    visible: sunsetWidget.visible
                    width: 2
                    height: 30
                    color: Colors.separator
                    anchors.verticalCenter: parent.verticalCenter
                }

                // Audio (Volume)
                Item {
                    id: audioContainer
                    width: audioWidget.implicitWidth
                    height: 40
                    anchors.verticalCenter: parent.verticalCenter

                    property string btTooltip: ""

                    Row {
                        id: audioWidget
                        spacing: 8
                        anchors.centerIn: parent

                        // Volume / mute from PipeWire (default output, follows device changes)
                        readonly property var sink: Pipewire.defaultAudioSink
                        readonly property bool muted: !!sink && !!sink.audio && sink.audio.muted
                        readonly property int volumePercent: sink && sink.audio ? Math.round(sink.audio.volume * 100) : -1

                        PwObjectTracker {
                            objects: [audioWidget.sink]
                        }

                        // Bluetooth: connected device, preferring the one picked via bluetooth.py --select
                        property string btPreferred: ""
                        readonly property var btDevice: {
                            const connected = Bluetooth.devices.values.filter(d => d.connected);
                            return connected.find(d => d.address === btPreferred) || connected[0] || null;
                        }
                        readonly property bool btConnected: btDevice !== null
                        readonly property int btBattery: btDevice && btDevice.batteryAvailable ? Math.round(btDevice.battery * 100) : -1
                        readonly property string btText: !btDevice ? "" : (btBattery >= 0 ? btBattery + "%" : btDevice.name)
                        readonly property string btIcon: {
                            if (btBattery < 0) return "";
                            if (btBattery >= 90) return "";
                            if (btBattery >= 60) return "";
                            if (btBattery >= 40) return "";
                            if (btBattery >= 10) return "";
                            return "";
                        }

                        FileView {
                            path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/quickshell/bluetooth.lastdev"
                            watchChanges: true
                            onFileChanged: reload()
                            onLoaded: audioWidget.btPreferred = text().trim()
                        }

                        Binding {
                            target: audioContainer
                            property: "btTooltip"
                            value: !audioWidget.btDevice ? "" : audioWidget.btDevice.name + "\nBattery: " + (audioWidget.btBattery >= 0 ? audioWidget.btBattery + "%" : "unavailable")
                        }

                        Process {
                            id: btSelectProcess
                            command: ["python3", Quickshell.shellDir + "/bluetooth.py", "--select"]
                        }

                        // Volume Section
                        Item {
                            width: volRowInternal.implicitWidth
                            height: 40
                            anchors.verticalCenter: parent.verticalCenter

                            Row {
                                id: volRowInternal
                                spacing: 5
                                anchors.verticalCenter: parent.verticalCenter

                                Text {
                                    id: volumeIcon
                                    width: 28
                                    height: 28
                                    text: audioWidget.muted ? "󰖁" : "󰕾"
                                    color: Colors.accent
                                    font.pixelSize: 20
                                    font.family: globals.iconFont
                                    anchors.verticalCenter: parent.verticalCenter
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }

                                Text {
                                    id: volumeText
                                    text: audioWidget.volumePercent >= 0 ? audioWidget.volumePercent + "%" : "--"
                                    color: Colors.text
                                    font.pixelSize: 16
                                    font.family: globals.fontFamily
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            MouseArea {
                                id: volMouseArea
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                hoverEnabled: true

                                onClicked: mouse => {
                                    if (mouse.button === Qt.RightButton) {
                                        if (audioWidget.sink && audioWidget.sink.audio)
                                            audioWidget.sink.audio.muted = !audioWidget.sink.audio.muted;
                                    } else {
                                        Quickshell.execDetached(["pavucontrol"]);
                                    }
                                }

                                onEntered: parent.opacity = 0.6
                                onExited: parent.opacity = 1.0
                            }
                        }

                        // Bluetooth Section
                        Item {
                            width: btRowInternal.implicitWidth
                            height: 40
                            visible: audioWidget.btConnected
                            anchors.verticalCenter: parent.verticalCenter

                            Row {
                                id: btRowInternal
                                spacing: 5
                                anchors.verticalCenter: parent.verticalCenter

                                Text {
                                    text: audioWidget.btIcon
                                    color: Colors.accent
                                    font.pixelSize: 20
                                    font.family: globals.iconFont
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Text {
                                    text: audioWidget.btText
                                    color: Colors.text
                                    font.pixelSize: 16
                                    font.family: globals.fontFamily
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            MouseArea {
                                id: btMouseArea
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: btSelectProcess.running = true
                                hoverEnabled: true
                                onEntered: parent.opacity = 0.6
                                onExited: parent.opacity = 1.0
                            }
                        }
                    }

                    // Audio Tooltip (Uniform Style)
                    Rectangle {
                        visible: (volMouseArea.containsMouse || btMouseArea.containsMouse) && audioContainer.btTooltip !== ""
                        anchors.bottom: parent.top
                        anchors.bottomMargin: 12
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: btTooltipText.implicitWidth + 24
                        height: btTooltipText.implicitHeight + 16
                        color: Colors.base
                        border.color: Colors.accent
                        border.width: 1
                        radius: 8
                        z: 100

                        Text {
                            id: btTooltipText
                            anchors.centerIn: parent
                            text: panel.formatTooltip(audioContainer.btTooltip, true)
                            textFormat: Text.StyledText
                            color: Colors.text
                            font.pixelSize: 12
                            font.family: globals.fontFamily
                            lineHeight: 1.2
                        }
                    }
                }

                // Separator
                Rectangle {
                    width: 2
                    height: 30
                    color: Colors.separator
                    anchors.verticalCenter: parent.verticalCenter
                }

                // Clock Area (Date + Time)
                Item {
                    id: clockArea
                    width: clockRow.implicitWidth
                    height: 40
                    anchors.verticalCenter: parent.verticalCenter

                    Row {
                        id: clockRow
                        spacing: 15
                        anchors.verticalCenter: parent.verticalCenter

                        // Date
                        Text {
                            id: timeText
                            text: panel.capitalize(clock.date.toLocaleString(Qt.locale("it_IT"), "dddd dd/MM/yy"))
                            color: Colors.text
                            font.pixelSize: 16
                            font.family: globals.fontFamily
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        // Separator
                        Rectangle {
                            width: 2
                            height: 30
                            color: Colors.separator
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        // Time
                        Row {
                            spacing: 10
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                text: "󰥔"
                                color: Colors.accent
                                font.pixelSize: 20
                                font.family: globals.iconFont
                                anchors.verticalCenter: parent.verticalCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            Text {
                                id: timeHour
                                text: clock.date.toLocaleString(Qt.locale("it_IT"), "HH:mm:ss")
                                color: Colors.text
                                font.pixelSize: 16
                                font.family: globals.fontFamily
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Quickshell.execDetached(["alacritty", "-e", "sh", "-c", "cal; read"]);
                        }
                        hoverEnabled: true
                        onEntered: clockArea.opacity = 0.8
                        onExited: clockArea.opacity = 1.0
                    }
                }
            }
        }
    }
}
