import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects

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
        exclusiveZone: Style.barHeight
        color: Colors.transparent

        mask: Region {
            item: barBackground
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
        function capitalize(str) {
            if (!str) return "";
            return str.charAt(0).toUpperCase() + str.slice(1);
        }

        function dispatch(lua) {
            Hyprland.dispatch(lua);
        }

        SystemClock {
            id: clock
            precision: SystemClock.Seconds
        }

        // Border + Background
        Rectangle {
            id: barBackground
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: Style.barHeight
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
            height: Style.barHeight

            // ───────────────────────── Left: logo + media ─────────────────────────
            Row {
                id: leftGroup
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                // Logo: click opens the launcher
                BarModule {
                    tooltip: "Launcher"
                    onClicked: Quickshell.execDetached(["fuzzel"])

                    Text {
                        text: ""
                        color: Colors.accent
                        font.pixelSize: 22
                        font.family: Style.iconFont
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Separator {
                    visible: panel.player !== null
                }

                // Media controls
                Row {
                    id: mediaControls
                    visible: panel.player !== null
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0

                    BarModule {
                        hpad: 7
                        interactive: !!panel.player && panel.player.canGoPrevious
                        opacity: interactive ? 1 : 0.4
                        onClicked: if (interactive) panel.player.previous()

                        Text {
                            text: "󰒮"
                            color: Colors.accent
                            font.pixelSize: Style.iconSize
                            font.family: Style.iconFont
                        }
                    }

                    BarModule {
                        hpad: 7
                        onClicked: {
                            const p = panel.player;
                            if (!p) return;
                            if (p.isPlaying) {
                                if (p.canPause) p.pause();
                            } else if (p.canPlay) {
                                p.play();
                            }
                        }

                        Text {
                            text: panel.player && panel.player.isPlaying ? "󰏤" : "󰐊"
                            color: Colors.accent
                            font.pixelSize: Style.iconSize
                            font.family: Style.iconFont
                        }
                    }

                    BarModule {
                        hpad: 7
                        interactive: !!panel.player && panel.player.canGoNext
                        opacity: interactive ? 1 : 0.4
                        onClicked: if (interactive) panel.player.next()

                        Text {
                            text: "󰒭"
                            color: Colors.accent
                            font.pixelSize: Style.iconSize
                            font.family: Style.iconFont
                        }
                    }
                }

                // Track info (elided to stay clear of the workspaces)
                BarModule {
                    id: mediaInfo
                    visible: panel.player !== null
                    interactive: false
                    spacing: 8

                    readonly property string artist: panel.player ? panel.player.trackArtist || "" : ""
                    readonly property string title: panel.player ? panel.player.trackTitle || "" : ""
                    readonly property string label: artist && title ? artist + " - " + title : (title || (panel.player ? panel.player.identity : ""))

                    tooltip: panel.player ? (title ? title + "\n" : "") + (artist ? "Artist: " + artist + "\n" : "") + "Player: " + panel.player.identity : ""
                    tooltipHeading: title !== ""

                    Text {
                        text: "󰎈"
                        color: Colors.accent
                        font.pixelSize: Style.iconSize
                        font.family: Style.iconFont
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        // Room left between the controls and the centered workspaces
                        readonly property real maxWidth: Math.max(80, workspaces.x - mediaInfo.x - leftGroup.x - 60)
                        text: mediaInfo.label
                        width: Math.min(implicitWidth, maxWidth)
                        elide: Text.ElideRight
                        color: Colors.text
                        font.pixelSize: Style.fontSize
                        font.family: Style.fontFamily
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            // ───────────────────────── Center: workspaces ─────────────────────────
            Row {
                id: workspaces
                anchors.centerIn: parent
                spacing: 0

                Repeater {
                    model: 4 // Number of workspaces (matches SUPER+1..4)

                    Item {
                        id: ws
                        required property int index
                        readonly property int wsId: index + 1
                        readonly property bool active: !!Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === wsId
                        readonly property var windows: Hyprland.toplevels.values.filter(t => t.workspace && t.workspace.id === wsId)
                        readonly property bool occupied: windows.length > 0

                        width: pill.width + 14
                        height: Style.barHeight

                        Rectangle {
                            id: pill
                            anchors.centerIn: parent
                            height: 10
                            radius: 5
                            width: ws.active ? 30 : 10
                            color: ws.active || ws.occupied ? Colors.accent : Colors.separator
                            opacity: ws.active ? 1 : (ws.occupied ? (wsMouse.containsMouse ? 0.8 : 0.5) : (wsMouse.containsMouse ? 0.8 : 1))

                            Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.OutCubic } }
                            Behavior on opacity { NumberAnimation { duration: 120 } }
                        }

                        MouseArea {
                            id: wsMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: panel.dispatch("hl.dsp.focus({ workspace = " + ws.wsId + " })")
                            onWheel: wheel => panel.dispatch("hl.dsp.focus({ workspace = \"" + (wheel.angleDelta.y > 0 ? "e-1" : "e+1") + "\" })")
                        }

                        // Peek popup: windows on this workspace
                        Rectangle {
                            visible: opacity > 0
                            opacity: wsMouse.containsMouse ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 120 } }
                            anchors.bottom: parent.top
                            anchors.bottomMargin: 10
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Math.max(120, peekCol.implicitWidth + 24)
                            height: peekCol.implicitHeight + 16
                            color: Colors.base
                            border.color: Colors.accent
                            border.width: 1
                            radius: Style.radius
                            z: 100

                            Column {
                                id: peekCol
                                anchors.centerIn: parent
                                spacing: 8

                                Text {
                                    text: "Workspace " + ws.wsId
                                    color: Colors.accent
                                    font.bold: true
                                    font.pixelSize: 12
                                    font.family: Style.fontFamily
                                }

                                Repeater {
                                    model: ws.windows

                                    Row {
                                        required property var modelData
                                        spacing: 8

                                        Text {
                                            text: panel.getIcon(modelData.wayland ? modelData.wayland.appId : (modelData.lastIpcObject || {}).class)
                                            color: Colors.accent
                                            font.pixelSize: 14
                                            font.family: Style.iconFont
                                        }
                                        Text {
                                            text: modelData.title
                                            width: Math.min(implicitWidth, 220)
                                            elide: Text.ElideRight
                                            color: Colors.text
                                            font.pixelSize: 12
                                            font.family: Style.fontFamily
                                        }
                                    }
                                }

                                Text {
                                    visible: !ws.occupied
                                    text: "Empty"
                                    color: Colors.textDim
                                    font.pixelSize: 11
                                    font.family: Style.fontFamily
                                    font.italic: true
                                }
                            }
                        }
                    }
                }
            }

            // ───────────────────────── Right: status ─────────────────────────
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                // System tray
                Row {
                    id: tray
                    visible: SystemTray.items.values.length > 0
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0

                    Repeater {
                        model: SystemTray.items

                        BarModule {
                            id: trayItem
                            required property var modelData
                            hpad: 7
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                            tooltip: modelData.tooltipTitle || modelData.title || modelData.id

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
                            onScrolled: wheel => trayItem.modelData.scroll(wheel.angleDelta.y, false)

                            IconImage {
                                implicitSize: Style.iconSize

                                // Recolor known dark monochrome icons so they show on the dark bar
                                layer.enabled: Style.monoTrayIcons.includes(trayItem.modelData.id)
                                layer.effect: MultiEffect {
                                    brightness: 1.0
                                    colorization: 1.0
                                    colorizationColor: Colors.text
                                }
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
                        }
                    }
                }

                Separator {
                    visible: tray.visible
                }

                // Network: click to pick interface / Wi-Fi network
                BarModule {
                    id: networkMonitor
                    spacing: 8
                    tooltip: netTooltip

                    property string netIcon: ""
                    property string netDown: ""
                    property string netUp: ""
                    property string netTooltip: ""
                    property bool netConnected: false

                    onClicked: Quickshell.execDetached(["python3", Quickshell.shellDir + "/network.py", "--select"])

                    Process {
                        running: true
                        command: ["python3", Quickshell.shellDir + "/network.py"]
                        stdout: SplitParser {
                            onRead: data => {
                                try {
                                    const parsed = JSON.parse(data);
                                    networkMonitor.netConnected = parsed.down !== undefined;
                                    networkMonitor.netIcon = parsed.alt || "󰌙";
                                    networkMonitor.netDown = parsed.down || "";
                                    networkMonitor.netUp = parsed.up || "";
                                    networkMonitor.netTooltip = parsed.tooltip || "";
                                } catch (e) {}
                            }
                        }
                    }

                    // Widest expected value, so the widget doesn't jitter as speeds change
                    TextMetrics {
                        id: speedMetrics
                        font.pixelSize: Style.fontSize
                        font.family: Style.fontFamily
                        font.features: { "tnum": 1 }
                        text: "000.0 KB/s"
                    }

                    Text {
                        text: networkMonitor.netIcon
                        color: Colors.accent
                        font.pixelSize: Style.iconSize
                        font.family: Style.iconFont
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        visible: !networkMonitor.netConnected
                        text: "Disconnected"
                        color: Colors.textDim
                        font.pixelSize: Style.fontSize
                        font.family: Style.fontFamily
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Repeater {
                        model: networkMonitor.netConnected ? [["", networkMonitor.netDown], ["", networkMonitor.netUp]] : []

                        Row {
                            required property var modelData
                            spacing: 4
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                text: modelData[0]
                                color: Colors.textDim
                                font.pixelSize: 12
                                font.family: Style.iconFont
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: modelData[1]
                                width: speedMetrics.advanceWidth
                                horizontalAlignment: Text.AlignRight
                                color: Colors.text
                                font.pixelSize: Style.fontSize
                                font.family: Style.fontFamily
                                font.features: { "tnum": 1 }
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                    }
                }

                Separator {}

                // Blue light filter (hyprsunset), only visible when enabled
                BarModule {
                    id: sunsetWidget
                    visible: enabled_
                    tooltip: "Blue light filter\nClick: turn off\nScroll: adjust"
                    tooltipHeading: true

                    property bool enabled_: false
                    property int temperature: 0

                    function parseStatus(raw) {
                        const parts = (raw || "").trim().split(" ");
                        enabled_ = parts[0] === "on";
                        temperature = parseInt(parts[1]) || 0;
                    }

                    function run(action) {
                        sunsetCtl.action = action;
                        sunsetCtl.running = true;
                    }

                    onClicked: run("toggle")
                    onScrolled: wheel => run(wheel.angleDelta.y > 0 ? "up" : "down")
                    Component.onCompleted: run("status")

                    // Status file written by ~/.local/bin/hyprsunset-ctl
                    FileView {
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

                    Text {
                        text: "󰖔"
                        color: Colors.accent
                        font.pixelSize: Style.iconSize
                        font.family: Style.iconFont
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: sunsetWidget.temperature + "K"
                        color: Colors.text
                        font.pixelSize: Style.fontSize
                        font.family: Style.fontFamily
                        font.features: { "tnum": 1 }
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Separator {
                    visible: sunsetWidget.visible
                }

                // Volume: click opens pavucontrol, right-click mutes, scroll adjusts
                BarModule {
                    id: volume
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    tooltip: sink ? (sink.description || sink.nickname || sink.name) + "\nClick: mixer\nRight-click: mute\nScroll: volume" : ""
                    tooltipHeading: true

                    readonly property var sink: Pipewire.defaultAudioSink
                    readonly property bool muted: !!sink && !!sink.audio && sink.audio.muted
                    readonly property int percent: sink && sink.audio ? Math.round(sink.audio.volume * 100) : -1

                    PwObjectTracker {
                        objects: [volume.sink]
                    }

                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton) {
                            if (sink && sink.audio)
                                sink.audio.muted = !sink.audio.muted;
                        } else {
                            Quickshell.execDetached(["pavucontrol"]);
                        }
                    }
                    onScrolled: wheel => {
                        if (!sink || !sink.audio) return;
                        const step = wheel.angleDelta.y > 0 ? 0.02 : -0.02;
                        sink.audio.volume = Math.max(0, Math.min(1, sink.audio.volume + step));
                    }

                    Text {
                        text: volume.muted ? "󰖁" : volume.percent < 30 ? "󰕿" : volume.percent < 70 ? "󰖀" : "󰕾"
                        color: volume.muted ? Colors.textDim : Colors.accent
                        font.pixelSize: Style.iconSize
                        font.family: Style.iconFont
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: volume.percent >= 0 ? volume.percent + "%" : "--"
                        color: volume.muted ? Colors.textDim : Colors.text
                        font.pixelSize: Style.fontSize
                        font.family: Style.fontFamily
                        font.features: { "tnum": 1 }
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                // Bluetooth audio device: click to pick a device
                BarModule {
                    id: btWidget
                    visible: btDevice !== null
                    tooltip: btDevice ? btDevice.name + "\nBattery: " + (btBattery >= 0 ? btBattery + "%" : "unavailable") : ""
                    tooltipHeading: true

                    // Connected device, preferring the one picked via bluetooth.py --select
                    property string btPreferred: ""
                    readonly property var btDevice: {
                        const connected = Bluetooth.devices.values.filter(d => d.connected);
                        return connected.find(d => d.address === btPreferred) || connected[0] || null;
                    }
                    readonly property int btBattery: btDevice && btDevice.batteryAvailable ? Math.round(btDevice.battery * 100) : -1
                    readonly property string btIcon: {
                        if (btBattery < 0) return "";
                        if (btBattery >= 90) return "";
                        if (btBattery >= 60) return "";
                        if (btBattery >= 40) return "";
                        if (btBattery >= 10) return "";
                        return "";
                    }
                    onClicked: Quickshell.execDetached(["python3", Quickshell.shellDir + "/bluetooth.py", "--select"])

                    FileView {
                        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/quickshell/bluetooth.lastdev"
                        watchChanges: true
                        onFileChanged: reload()
                        onLoaded: btWidget.btPreferred = text().trim()
                    }

                    Text {
                        text: btWidget.btIcon
                        color: Colors.accent
                        font.pixelSize: Style.iconSize
                        font.family: Style.iconFont
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: btWidget.btBattery >= 0 ? btWidget.btBattery + "%" : (btWidget.btDevice ? btWidget.btDevice.name : "")
                        color: Colors.text
                        font.pixelSize: Style.fontSize
                        font.family: Style.fontFamily
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Separator {}

                // Date + time: click opens a calendar
                BarModule {
                    spacing: 10
                    tooltip: panel.capitalize(clock.date.toLocaleString(Qt.locale("it_IT"), "dddd d MMMM yyyy"))
                    onClicked: Quickshell.execDetached(["alacritty", "-e", "sh", "-c", "cal -3; read"])

                    Text {
                        text: panel.capitalize(clock.date.toLocaleString(Qt.locale("it_IT"), "dddd dd/MM"))
                        color: Colors.textDim
                        font.pixelSize: Style.fontSize
                        font.family: Style.fontFamily
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Row {
                        spacing: 6
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            text: "󰥔"
                            color: Colors.accent
                            font.pixelSize: Style.iconSize
                            font.family: Style.iconFont
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: clock.date.toLocaleString(Qt.locale("it_IT"), "HH:mm:ss")
                            color: Colors.text
                            font.pixelSize: Style.fontSize
                            font.family: Style.fontFamily
                            font.features: { "tnum": 1 }
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }
        }
    }
}
