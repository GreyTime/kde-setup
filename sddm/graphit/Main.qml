import QtQuick
import QtQuick.Effects

// SDDM-Theme "Graphit". Masse fuer 1440 Zeilen, s skaliert auf den Bildschirm.
// background und accent kommen aus theme.conf.user, das theme-sync bei jedem Wallpaper-Wechsel schreibt.
Rectangle {
    id: root
    width: 2560
    height: 1440
    color: "#16171a"
    readonly property real s: height / 1440
    readonly property color accent: config.accent || "#6bc2d1"
    property int session: sessionModel.lastIndex
    property bool busy: false
    property string info: ""
    property date now: new Date()
    readonly property var locale_: Qt.locale("de_DE")
    readonly property string font_: "Geist"

    function login() {
        if (busy) return
        busy = true
        info = ""
        sddm.login(user.text, password.text, session)
    }
    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false
            root.info = "Passwort falsch"
            password.text = ""
            password.forceActiveFocus()
            shake.restart()
        }
        function onInformationMessage(message) { root.info = message }
    }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Image {
        id: bg
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
    }
    // Abdunkeln links, damit die Uhr lesbar bleibt
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#8c000000" }
            GradientStop { position: 0.55; color: "#00000000" }
        }
    }

    Column {
        x: 120 * root.s
        anchors { bottom: parent.bottom; bottomMargin: 120 * root.s }
        Text {
            text: Qt.formatTime(root.now, "HH:mm")
            color: "#f2f2f3"
            font { family: root.font_; weight: Font.ExtraLight; pixelSize: 280 * root.s; letterSpacing: -10 * root.s }
        }
        Text {
            x: 10 * root.s
            text: root.now.toLocaleDateString(root.locale_, "dddd, d. MMMM")
            color: "#d9dadc"
            font { family: root.font_; pixelSize: 36 * root.s }
        }
    }

    // Glas-Karte
    Item {
        id: card
        width: 600 * root.s
        height: content.implicitHeight + 100 * root.s
        x: parent.width - width - 120 * root.s
        y: parent.height - height - 120 * root.s

        ShaderEffectSource {
            id: behind
            anchors.fill: parent
            sourceItem: bg
            sourceRect: Qt.rect(card.x, card.y, card.width, card.height)
            visible: false
        }
        MultiEffect {
            anchors.fill: parent
            source: behind
            blurEnabled: true
            blur: 1.0
            blurMax: 64
            autoPaddingEnabled: false
            saturation: 0.3
            maskEnabled: true
            maskSource: mask
        }
        Rectangle {
            id: mask
            anchors.fill: parent
            radius: 36 * root.s
            visible: false
            layer.enabled: true
        }
        Rectangle {
            anchors.fill: parent
            radius: 36 * root.s
            color: "#8c1a1b1f"
            border { color: "#26ffffff"; width: Math.max(1, 2 * root.s) }
        }

        Column {
            id: content
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 50 * root.s }
            width: parent.width - 100 * root.s
            spacing: 26 * root.s

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 140 * root.s; height: width; radius: width / 2
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.lighter(root.accent, 1.15) }
                    GradientStop { position: 1; color: Qt.darker(root.accent, 1.9) }
                }
                border { color: "#33ffffff"; width: 3 * root.s }
                Text {
                    anchors.centerIn: parent
                    text: (user.text || "?").charAt(0).toUpperCase()
                    color: "#ffffff"
                    font { family: root.font_; weight: Font.Medium; pixelSize: 58 * root.s }
                }
            }
            TextInput {
                id: user
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(contentWidth + 4 * root.s, parent.width)
                horizontalAlignment: TextInput.AlignHCenter
                text: userModel.lastUser
                color: "#f2f2f3"
                font { family: root.font_; weight: Font.Medium; pixelSize: 34 * root.s }
                KeyNavigation.tab: password
                onAccepted: password.forceActiveFocus()
            }
            Item {
                id: field
                width: parent.width
                height: 84 * root.s
                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    color: "#14ffffff"
                    border { color: password.activeFocus ? Qt.alpha(root.accent, 0.7) : "#1fffffff"; width: Math.max(1, 2 * root.s) }
                }
                TextInput {
                    id: password
                    anchors { left: parent.left; leftMargin: 34 * root.s; right: go.left; rightMargin: 16 * root.s; verticalCenter: parent.verticalCenter }
                    clip: true
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    color: "#ffffff"
                    enabled: !root.busy
                    font { family: root.font_; pixelSize: 32 * root.s; letterSpacing: 6 * root.s }
                    onAccepted: root.login()
                    Text {
                        visible: !password.text
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Passwort"
                        color: "#8d8e94"
                        font { family: root.font_; pixelSize: 28 * root.s }
                    }
                }
                Rectangle {
                    id: go
                    anchors { right: parent.right; rightMargin: 10 * root.s; verticalCenter: parent.verticalCenter }
                    width: 64 * root.s; height: width; radius: width / 2
                    color: root.accent
                    Text {
                        anchors.centerIn: parent
                        text: root.busy ? "…" : "→"
                        color: "#101113"
                        font { family: root.font_; weight: Font.DemiBold; pixelSize: 32 * root.s }
                    }
                    TapHandler { onTapped: root.login() }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                }
                SequentialAnimation {
                    id: shake
                    NumberAnimation { target: field; property: "x"; to: 18 * root.s; duration: 60 }
                    NumberAnimation { target: field; property: "x"; to: -18 * root.s; duration: 90 }
                    NumberAnimation { target: field; property: "x"; to: 0; duration: 70 }
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.info || (keyboard.capsLock ? "Feststelltaste ist an" : " ")
                color: "#ffb3a6"
                font { family: root.font_; pixelSize: 22 * root.s }
            }

            // Sitzungsnamen stehen nur im Modell, darum ein unsichtbarer Repeater
            Repeater {
                id: sessions
                model: sessionModel
                Item { required property string name }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 40 * root.s
                Link {
                    s: root.s
                    text: sessions.count > root.session && sessions.itemAt(root.session) ? sessions.itemAt(root.session).name : ""
                    onActivated: root.session = (root.session + 1) % sessions.count
                }
                Link { s: root.s; text: "Standby"; visible: sddm.canSuspend; onActivated: sddm.suspend() }
                Link { s: root.s; text: "Neustart"; visible: sddm.canReboot; onActivated: sddm.reboot() }
                Link { s: root.s; text: "Aus"; visible: sddm.canPowerOff; onActivated: sddm.powerOff() }
            }
        }
    }

    Component.onCompleted: user.text ? password.forceActiveFocus() : user.forceActiveFocus()
}
