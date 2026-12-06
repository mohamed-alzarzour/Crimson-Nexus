/*
 * Crimson Nexus — Cyber-Telemetry SDDM Theme (Qt 6 / Theme-API 2.0)
 * Author: Eng. Mohamed Alzarzour (https://www.moha5o.me)
 * License: MIT
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Shapes

Item {
    id: root

    width: 1600
    height: 900

    // Safe theme.conf reader with fallback defaults
    function cfgStr(key, fallback) {
        return (typeof config !== "undefined" && config && config[key] !== undefined && String(config[key]).length > 0)
            ? String(config[key]) : fallback
    }

    function cfgBool(key, fallback) {
        if (typeof config === "undefined" || !config || config[key] === undefined)
            return fallback
        var val = String(config[key]).trim().toLowerCase()
        if (val === "true" || val === "1" || val === "yes") return true
        if (val === "false" || val === "0" || val === "no") return false
        return fallback
    }

    function cfgInt(key, fallback) {
        if (typeof config === "undefined" || !config || config[key] === undefined)
            return fallback
        var n = parseInt(String(config[key]), 10)
        return isNaN(n) ? fallback : n
    }

    readonly property string ownerName: cfgStr("OwnerName", "Eng. Mohamed Alzarzour")
    readonly property string ownerTitle: cfgStr("OwnerTitle", "Computer Engineer")
    readonly property string websiteUrl: cfgStr("WebsiteUrl", "https://www.moha5o.me")
    readonly property string ownerLogo: cfgStr("OwnerLogo", "assets/m-logo-crimson.png")
    readonly property string qrImage: cfgStr("QrImage", "assets/moha5o-qr.svg")
    readonly property bool showOwnerBadge: cfgBool("ShowOwnerBadge", true)
    readonly property bool showQR: cfgBool("ShowQR", true)
    readonly property bool showTelemetryStrip: cfgBool("ShowTelemetryStrip", true)
    readonly property bool showOrbitRings: cfgBool("ShowOrbitRings", true)
    readonly property bool showScanlines: cfgBool("ShowScanlines", true)
    readonly property bool clock24Hour: cfgBool("Clock24Hour", false)
    readonly property int idleClockSeconds: Math.max(3, cfgInt("IdleClockSeconds", 10))
    readonly property int screenSaverSeconds: Math.max(15, cfgInt("ScreenSaverSeconds", 60))
    readonly property string idleHintText: cfgStr("IdleHintText", "IDLE // MOVE MOUSE TO LOGIN")
    readonly property string awaitingText: cfgStr("AwaitingText", "AWAITING CREDENTIALS")

    // Cyber-Crimson & Obsidian Palette
    readonly property color bgBase: "#050305"
    readonly property color panelTop: "#1f080e"
    readonly property color panelMid: "#100508"
    readonly property color auroraTop: "#6b0d22"
    readonly property color auroraMid: "#2c0610"
    readonly property color gridColor: "#5c1724"
    readonly property color dividerColor: "#2e1017"
    readonly property color accent: cfgStr("AccentColor", "#ff2a4b")
    readonly property color accentHot: cfgStr("AccentSecondary", "#ff5c77")
    readonly property color accentDim: "#5e1c28"
    readonly property color accentHoverBg: "#2b0c14"
    readonly property color accentDownBg: "#42111d"
    readonly property color deckFill: "#d40b0508"
    readonly property color deckBorder: "#4d1924"
    readonly property color textPrimary: "#f4eef0"
    readonly property color textSecondary: "#ad9197"
    readonly property color textMuted: "#735960"
    readonly property color textPlaceholder: "#5c454b"
    readonly property color textList: "#ded0d4"
    readonly property color fieldLine: "#3d1d24"
    readonly property color popupBg: "#12070a"
    readonly property color popupBorder: "#5c202c"
    readonly property color popupHighlight: "#331018"
    readonly property color errorColor: "#ffaa33"
    readonly property color errorBg: "#331e08"
    readonly property color errorHoverBg: "#472a0b"
    readonly property color successColor: "#4be8ff"

    // Live UI & animation state
    property string message: ""
    property string hourText: ""
    property string minuteText: ""
    property string secondText: ""
    property string periodText: ""
    property string dateText: ""
    property string dayMetricsText: ""
    property bool screenActive: true
    property bool animationsEnabled: cfgBool("EnableEffects", true)
    property bool clockFocusIdle: false
    property bool showPassword: false
    property bool authFailed: false
    property bool leaving: false
    property bool authenticating: false
    property bool denied: false
    property real intro: 0
    property real pointerX: width / 2
    property real pointerY: height / 2
    property real smoothX: pointerX
    property real smoothY: pointerY
    property bool pointerDown: false
    property bool pointerSeen: false
    property int pointerMoves: 0
    property real gridPhase: 0
    property real secFrac: 0
    property real wavePhase: 0
    property real recoilScale: 1.0
    property string hexLine: "A4 7F 19 C0 3E 88 0B F2"
    property int statusTick: 0
    property int checkStep: 0
    property int spinStep: 0
    property int uptimeSeconds: 0
    property string idleFocusTarget: ""

    // Ripple click feedback pool
    property real rippleX: 0
    property real rippleY: 0
    property real rippleProgress: 1.0

    readonly property var checkMessages: [
        "HASHING CREDENTIALS",
        "PAM HANDSHAKE",
        "DECRYPTING KEYRING",
        "LAUNCHING SESSION"
    ]
    readonly property var diagMessages: [
        "KERNEL AUTH // READY",
        "PAM MODULE // ARMED",
        "SESSION GATE // ONLINE",
        "AWAITING INPUT"
    ]
    readonly property string diagLine: {
        var idx = Math.floor(statusTick / 8) % diagMessages.length
        return diagMessages[idx] + ["", ".", "..", "..."][statusTick % 4]
    }
    readonly property int gridCols: Math.ceil(width / 48) + 1
    readonly property int gridRows: Math.ceil(height / 48) + 1
    readonly property bool motionActive: screenActive && animationsEnabled
    readonly property bool compact: width < 960 || height < 680

    Behavior on smoothX { enabled: root.motionActive; NumberAnimation { duration: 360; easing.type: Easing.OutCubic } }
    Behavior on smoothY { enabled: root.motionActive; NumberAnimation { duration: 360; easing.type: Easing.OutCubic } }

    // Reusable cursor dash for terminal inputs
    component CursorDash: Item {
        property bool activeFocusFlag: false
        width: 10
        visible: activeFocusFlag

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 2
            color: root.accent
        }

        SequentialAnimation on opacity {
            loops: Animation.Infinite
            running: root.motionActive
            NumberAnimation { to: 0.15; duration: 420 }
            NumberAnimation { to: 1.0; duration: 420 }
        }
    }

    // Reusable power button with micro-zoom & corner ticks
    component PowerActionButton: Button {
        id: btn
        required property color accentTone
        required property color disabledText
        required property color disabledBg
        required property color disabledBorder
        required property color downBg

        width: root.compact ? 68 : 88
        height: root.compact ? 30 : 34
        scale: down ? 0.92 : (btnPointer.hovered && root.motionActive ? 1.06 : 1.0)
        hoverEnabled: true

        HoverHandler { id: btnPointer }
        Behavior on scale { enabled: root.motionActive; NumberAnimation { duration: 150; easing.type: Easing.OutBack } }

        contentItem: Text {
            text: btn.text
            color: !btn.enabled && !btnPointer.hovered ? btn.disabledText
                 : btnPointer.hovered || btn.down ? "#ffffff" : btn.accentTone
            font.family: "monospace"
            font.pixelSize: root.compact ? 9 : 10
            font.weight: Font.Bold
            font.letterSpacing: 0.8
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            Behavior on color { enabled: root.motionActive; ColorAnimation { duration: 120 } }
        }

        background: Rectangle {
            radius: 2
            color: !btn.enabled && !btnPointer.hovered ? btn.disabledBg
                 : btn.down ? btn.downBg
                 : btnPointer.hovered ? btn.accentTone : "#0d0608"
            border.color: !btn.enabled && !btnPointer.hovered ? btn.disabledBorder
                        : btnPointer.hovered || btn.down ? "#ffffff" : btn.accentTone
            border.width: 1
            Behavior on color { enabled: root.motionActive; ColorAnimation { duration: 120 } }
            Behavior on border.color { enabled: root.motionActive; ColorAnimation { duration: 120 } }

            // Subtle corner ticks
            Rectangle { x: -1; y: -1; width: 4; height: 1; color: "#ffffff"; opacity: btnPointer.hovered ? 0.9 : 0 }
            Rectangle { x: -1; y: -1; width: 1; height: 4; color: "#ffffff"; opacity: btnPointer.hovered ? 0.9 : 0 }
            Rectangle { x: parent.width - 3; y: parent.height; width: 4; height: 1; color: "#ffffff"; opacity: btnPointer.hovered ? 0.9 : 0 }
            Rectangle { x: parent.width; y: parent.height - 3; width: 1; height: 4; color: "#ffffff"; opacity: btnPointer.hovered ? 0.9 : 0 }
        }
    }

    // Eased progress slice on intro timeline
    function stage(start, span) {
        var t = (intro - start) / span
        t = Math.max(0, Math.min(1, t))
        return 1 - Math.pow(1 - t, 3)
    }

    // Slight overshoot curve for zoom-in lock transitions
    function stageBack(start, span) {
        var t = (intro - start) / span
        t = Math.max(0, Math.min(1, t))
        var c1 = 1.70158
        var c3 = c1 + 1
        return 1 + c3 * Math.pow(t - 1, 3) + c1 * Math.pow(t - 1, 2)
    }

    function typeText(str, start, span) {
        return str.substring(0, Math.round(str.length * stage(start, span)))
    }

    function pad2(num) {
        return num < 10 ? ("0" + num) : String(num)
    }

    function pad3(num) {
        if (num < 10) return "00" + num
        if (num < 100) return "0" + num
        return String(num)
    }

    function pad4(num) {
        var s = String(Math.max(0, Math.round(num)))
        while (s.length < 4)
            s = "0" + s
        return s
    }

    function formatUptime(sec) {
        var h = Math.floor(sec / 3600)
        var m = Math.floor((sec % 3600) / 60)
        var s = sec % 60
        return pad2(h) + ":" + pad2(m) + ":" + pad2(s)
    }

    function randomHex() {
        var out = []
        for (var i = 0; i < 8; i++)
            out.push(("0" + Math.floor(Math.random() * 256).toString(16)).slice(-2).toUpperCase())
        return out.join(" ")
    }

    function refreshClock() {
        var now = new Date()
        var hour = now.getHours()
        root.hourText = root.clock24Hour ? pad2(hour) : String(hour % 12 || 12)
        root.minuteText = Qt.formatTime(now, "mm")
        root.secondText = Qt.formatTime(now, "ss")
        root.periodText = root.clock24Hour ? "24H" : (hour < 12 ? "AM" : "PM")
        root.dateText = Qt.formatDate(now, "dddd, d MMMM").toUpperCase()

        var startOfYear = new Date(now.getFullYear(), 0, 0)
        var diff = now - startOfYear
        var dayOfYear = Math.floor(diff / 86400000)
        var weekNum = Math.ceil((dayOfYear + new Date(now.getFullYear(), 0, 1).getDay() + 1) / 7)
        root.dayMetricsText = "W" + pad2(weekNum) + " // D" + pad3(dayOfYear)

        // Sync smooth seconds arc and bar
        var elapsed = now.getSeconds() * 1000 + now.getMilliseconds()
        secAnim.stop()
        root.secFrac = elapsed / 60000
        if (root.animationsEnabled) {
            secAnim.from = root.secFrac
            secAnim.to = 1
            secAnim.duration = Math.max(60000 - elapsed, 1)
            secAnim.start()
        }
    }

    function triggerClickRipple(px, py) {
        if (!root.motionActive)
            return
        rippleX = px
        rippleY = py
        rippleAnim.restart()
    }

    function submitLogin() {
        if (authenticating || leaving)
            return

        if (usernameField.text.trim().length === 0) {
            message = "ERR: IDENTITY REQUIRED FOR PAM HANDSHAKE"
            authFailed = true
            usernameField.forceActiveFocus()
            if (root.animationsEnabled) {
                shakeAnim.restart()
                recoilAnim.restart()
            }
            return
        }

        message = ""
        authFailed = false
        denied = false
        checkStep = 0
        spinStep = 0
        authenticating = true
        sddm.login(usernameField.text, passwordField.text, Math.max(sessionBox.currentIndex, 0))
    }

    function focusInitialInput() {
        if (usernameField.text.trim().length > 0)
            passwordField.forceActiveFocus()
        else
            usernameField.forceActiveFocus()
    }

    function noteActivity() {
        if (screenActive) {
            if (clockFocusIdle)
                clockFocusIdle = false
            clockIdleTimer.restart()
            idleTimer.restart()
        }
    }

    function wakeFromIdle() {
        if (screenActive) {
            noteActivity()
            return
        }
        screenActive = true
        clockFocusIdle = false
        refreshClock()
        clockIdleTimer.restart()
        idleTimer.restart()
        Qt.callLater(function() {
            if (idleFocusTarget === "username") usernameField.forceActiveFocus()
            else if (idleFocusTarget === "password") passwordField.forceActiveFocus()
            else if (idleFocusTarget === "session") sessionBox.forceActiveFocus()
            idleFocusTarget = ""
        })
    }

    function enterIdleMode() {
        if (idleFocusTarget.length === 0)
            rememberIdleFocusTarget()
        clockFocusIdle = false
        screenActive = false
    }

    function rememberIdleFocusTarget() {
        if (passwordField.activeFocus) idleFocusTarget = "password"
        else if (usernameField.activeFocus) idleFocusTarget = "username"
        else if (sessionBox.activeFocus) idleFocusTarget = "session"
        else idleFocusTarget = ""
    }

    function userInitials(name) {
        var clean = (name || "").trim()
        if (clean.length === 0) return "MA"
        var parts = clean.split(/[\s._-]+/)
        if (parts.length >= 2 && parts[0].length > 0 && parts[1].length > 0)
            return (parts[0][0] + parts[1][0]).toUpperCase()
        return clean.substring(0, 2).toUpperCase()
    }

    onAnimationsEnabledChanged: {
        if (!animationsEnabled && intro < 1) {
            introAnim.stop()
            intro = 1
        }
        refreshClock()
    }

    Keys.onPressed: function(event) {
        root.noteActivity()
        if (event.key === Qt.Key_F3) {
            root.animationsEnabled = !root.animationsEnabled
            event.accepted = true
        }
    }

    // Core animation timelines
    NumberAnimation {
        id: introAnim
        target: root
        property: "intro"
        from: 0
        to: 1
        duration: 1550
        easing.type: Easing.Linear
    }

    NumberAnimation {
        id: secAnim
        target: root
        property: "secFrac"
        easing.type: Easing.Linear
    }

    NumberAnimation {
        id: gridAnim
        target: root
        property: "gridPhase"
        from: 0
        to: 1
        duration: 8500
        loops: Animation.Infinite
        running: root.motionActive
    }

    NumberAnimation {
        id: rippleAnim
        target: root
        property: "rippleProgress"
        from: 0
        to: 1
        duration: 580
        easing.type: Easing.OutCubic
    }

    SequentialAnimation {
        id: recoilAnim
        NumberAnimation { target: root; property: "recoilScale"; to: 0.945; duration: 75; easing.type: Easing.OutQuad }
        NumberAnimation { target: root; property: "recoilScale"; to: 1.02; duration: 110; easing.type: Easing.OutCubic }
        NumberAnimation { target: root; property: "recoilScale"; to: 1.0; duration: 140; easing.type: Easing.OutBack }
    }

    Timer {
        interval: 1000
        running: root.screenActive
        repeat: true
        onTriggered: {
            root.refreshClock()
            root.uptimeSeconds++
        }
    }

    Timer {
        interval: 130
        running: root.motionActive && root.width > 1100
        repeat: true
        onTriggered: root.hexLine = root.randomHex()
    }

    Timer {
        interval: 420
        running: root.motionActive
        repeat: true
        onTriggered: root.statusTick++
    }

    Timer {
        interval: 45
        running: root.motionActive && !root.compact
        repeat: true
        onTriggered: {
            root.wavePhase += root.authenticating ? 0.36 : 0.14
            waveformCanvas.requestPaint()
        }
    }

    Timer {
        interval: 620
        running: root.authenticating
        repeat: true
        onTriggered: root.checkStep++
    }

    Timer {
        interval: 80
        running: root.authenticating
        repeat: true
        onTriggered: root.spinStep++
    }

    Timer {
        id: deniedTimer
        interval: 2300
        repeat: false
        onTriggered: root.denied = false
    }

    Timer {
        id: clockIdleTimer
        interval: root.idleClockSeconds * 1000
        running: root.screenActive && !root.clockFocusIdle && !root.authenticating && !root.leaving
        repeat: false
        onTriggered: root.clockFocusIdle = true
    }

    Timer {
        id: idleTimer
        interval: root.screenSaverSeconds * 1000
        running: true
        onTriggered: root.enterIdleMode()
    }

    Timer {
        interval: 220
        running: true
        repeat: false
        onTriggered: root.focusInitialInput()
    }

    HoverHandler {
        id: pointerHover
        onPointChanged: {
            var dx = Math.abs(point.position.x - root.pointerX)
            var dy = Math.abs(point.position.y - root.pointerY)
            if (root.pointerMoves === 0) {
                root.pointerX = point.position.x
                root.pointerY = point.position.y
                root.pointerMoves = 1
                return
            }
            if (dx > 1.0 || dy > 1.0) {
                root.pointerX = point.position.x
                root.pointerY = point.position.y
                root.pointerMoves++
                root.pointerSeen = true
                root.noteActivity()
            }
        }
    }

    TapHandler {
        onPressedChanged: {
            root.pointerDown = pressed
            if (pressed) {
                root.noteActivity()
                root.triggerClickRipple(point.position.x, point.position.y)
            }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.message = "AUTH REJECTED // VERIFY PASSPHRASE AND RETRY"
            root.authFailed = true
            root.authenticating = false
            root.denied = true
            deniedTimer.restart()
            passwordField.text = ""
            passwordField.forceActiveFocus()
            if (root.animationsEnabled) {
                shakeAnim.restart()
                recoilAnim.restart()
            }
        }
        function onLoginSucceeded() {
            root.message = ""
            root.authFailed = false
            root.authenticating = false
            root.denied = false
            root.leaving = true
        }
    }

    // Obsidian base
    Rectangle {
        anchors.fill: parent
        color: root.bgBase
    }

    // =========================================================================
    // MAIN KINETIC STAGE (Supports dramatic zoom-in / zoom-out transitions)
    // =========================================================================
    Item {
        id: mainStage
        anchors.fill: parent
        transformOrigin: Item.Center

        property real stageZoom: root.leaving ? 1.24
                               : !root.screenActive ? 0.90 : 1.0
        scale: stageZoom
        Behavior on scale { enabled: root.animationsEnabled; NumberAnimation { duration: root.leaving ? 400 : 520; easing.type: root.leaving ? Easing.InCubic : Easing.OutCubic } }

        // PLANE 0: Tilted ambient glass & aurora energy washes (intro zoom-out 1.12 -> 1.0)
        Item {
            id: backgroundPlane
            anchors.fill: parent
            transformOrigin: Item.Center
            scale: (root.clockFocusIdle ? 0.96 : 1.0) * (1.12 - 0.12 * root.stage(0, 0.95))
            opacity: root.clockFocusIdle ? 0.72 : 1.0
            Behavior on scale { enabled: root.motionActive && root.intro >= 1; NumberAnimation { duration: 650; easing.type: Easing.OutCubic } }
            Behavior on opacity { enabled: root.motionActive; NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }

            Rectangle {
                id: auroraPanelA
                width: root.width * 0.58
                height: root.height * 0.96
                x: root.width * 0.19
                y: root.height * 0.02
                rotation: -18
                transform: Translate {
                    x: (root.smoothX / root.width - 0.5) * -32
                    y: (root.smoothY / root.height - 0.5) * -20
                }
                gradient: Gradient {
                    GradientStop { position: 0.0; color: root.panelTop }
                    GradientStop { position: 0.45; color: root.panelMid }
                    GradientStop { position: 1.0; color: "#00050305" }
                }

                SequentialAnimation {
                    loops: Animation.Infinite
                    running: root.motionActive
                    ParallelAnimation {
                        NumberAnimation { target: auroraPanelA; property: "x"; to: root.width * 0.23; duration: 9500; easing.type: Easing.InOutSine }
                        NumberAnimation { target: auroraPanelA; property: "y"; to: root.height * -0.01; duration: 9500; easing.type: Easing.InOutSine }
                    }
                    ParallelAnimation {
                        NumberAnimation { target: auroraPanelA; property: "x"; to: root.width * 0.19; duration: 9500; easing.type: Easing.InOutSine }
                        NumberAnimation { target: auroraPanelA; property: "y"; to: root.height * 0.02; duration: 9500; easing.type: Easing.InOutSine }
                    }
                }
            }

            Rectangle {
                id: auroraPanelB
                width: root.width * 0.44
                height: root.height * 0.84
                x: root.width * 0.08
                y: root.height * 0.08
                rotation: -18
                transform: Translate {
                    x: (root.smoothX / root.width - 0.5) * -58
                    y: (root.smoothY / root.height - 0.5) * -38
                }
                property real glowOpacity: 0.22
                opacity: glowOpacity * root.stage(0, 0.85)
                gradient: Gradient {
                    GradientStop { position: 0.0; color: root.auroraTop }
                    GradientStop { position: 0.55; color: root.auroraMid }
                    GradientStop { position: 1.0; color: "#00050305" }
                }

                SequentialAnimation {
                    loops: Animation.Infinite
                    running: root.motionActive
                    NumberAnimation { target: auroraPanelB; property: "x"; to: root.width * 0.14; duration: 20000; easing.type: Easing.InOutSine }
                    NumberAnimation { target: auroraPanelB; property: "x"; to: root.width * 0.08; duration: 20000; easing.type: Easing.InOutSine }
                }

                SequentialAnimation {
                    loops: Animation.Infinite
                    running: root.motionActive
                    NumberAnimation { target: auroraPanelB; property: "glowOpacity"; to: 0.34; duration: 6500; easing.type: Easing.InOutSine }
                    NumberAnimation { target: auroraPanelB; property: "glowOpacity"; to: 0.15; duration: 6500; easing.type: Easing.InOutSine }
                }
            }

            // Counter-tilted deep crimson flare on right edge
            Rectangle {
                width: root.width * 0.32
                height: root.height * 0.72
                x: root.width * 0.64
                y: root.height * 0.16
                rotation: 16
                opacity: (root.authenticating ? 0.28 : 0.14) * root.stage(0.1, 0.8)
                Behavior on opacity { enabled: root.motionActive; NumberAnimation { duration: 300 } }
                transform: Translate {
                    x: (root.smoothX / root.width - 0.5) * -42
                    y: (root.smoothY / root.height - 0.5) * -26
                }
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#4d0b18" }
                    GradientStop { position: 0.6; color: "#1c050a" }
                    GradientStop { position: 1.0; color: "#00050305" }
                }
            }

            // Precision tactical grid with dual orthogonal brightness waves
            Repeater {
                model: root.gridCols
                Rectangle {
                    required property int index
                    property real wavePos: (1 - root.gridPhase) * (root.gridCols + 8) - 4
                    property real wave: Math.max(0, 1 - Math.abs(index - wavePos) / 3.5)
                    x: index * 48
                    width: 1
                    height: root.height
                    color: root.gridColor
                    opacity: (0.07 + 0.26 * wave) * root.stage(0, 0.85)
                }
            }

            Repeater {
                model: root.gridRows
                Rectangle {
                    required property int index
                    property real wavePos: (1 - ((root.gridPhase + 0.45) % 1)) * (root.gridRows + 8) - 4
                    property real wave: Math.max(0, 1 - Math.abs(index - wavePos) / 3.5)
                    y: index * 48
                    width: root.width
                    height: 1
                    color: root.gridColor
                    opacity: (0.07 + 0.26 * wave) * root.stage(0, 0.85)
                }
            }

            // Intersection '+' micro-crosshairs drawn crisply on Canvas
            Canvas {
                id: crosshairGrid
                anchors.fill: parent
                opacity: 0.22 * root.stage(0.1, 0.8)
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.accent
                    ctx.lineWidth = 1
                    ctx.beginPath()
                    for (var gx = 192; gx < width; gx += 192) {
                        for (var gy = 192; gy < height; gy += 192) {
                            ctx.moveTo(gx - 4, gy + 0.5)
                            ctx.lineTo(gx + 5, gy + 0.5)
                            ctx.moveTo(gx + 0.5, gy - 4)
                            ctx.lineTo(gx + 0.5, gy + 5)
                        }
                    }
                    ctx.stroke()
                }
            }

            // Rising cyber-crimson sparks
            Repeater {
                model: root.animationsEnabled ? 24 : 0
                Rectangle {
                    required property int index
                    property real baseX: root.width * (((index * 47 + 19) % 97) / 97)
                    property real life: 0
                    width: index % 4 === 0 ? 3 : 2
                    height: width
                    color: index % 5 === 0 ? "#ffffff" : (index % 2 === 0 ? root.accent : root.accentHot)
                    x: baseX + Math.sin(life * 6.28 + index) * 18
                    y: root.height + 12 - life * (root.height + 24)
                    opacity: Math.sin(Math.PI * life) * (index % 5 === 0 ? 0.35 : 0.45) * root.stage(0.3, 0.6)

                    SequentialAnimation on life {
                        loops: Animation.Infinite
                        running: root.motionActive
                        PauseAnimation { duration: index * 480 }
                        NumberAnimation { from: 0; to: 1; duration: 9000 + (index % 5) * 2400 }
                    }
                }
            }

            // Vertical laser scanner with live Y-coordinate HUD tag
            Item {
                id: vScan
                anchors.fill: parent
                property bool active: false
                property real progress: 0
                visible: root.showScanlines && root.animationsEnabled && active

                Item {
                    width: root.width
                    height: 84
                    y: -84 + vScan.progress * (root.height + 84)

                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#00ff2a4b" }
                            GradientStop { position: 1.0; color: "#18ff2a4b" }
                        }
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        color: "#55ff2a4b"
                    }
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 52
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 4
                        text: "SCAN.Y " + root.pad4(vScan.progress * root.height)
                        color: root.accentHot
                        opacity: 0.55
                        font.family: "monospace"
                        font.pixelSize: 9
                        font.letterSpacing: 1
                    }
                }

                Timer {
                    id: vScanTimer
                    interval: 1200 + Math.random() * 2800
                    running: root.motionActive && !vScan.active
                    repeat: false
                    onTriggered: {
                        vScan.progress = 0
                        vScan.active = true
                        vScanAnim.restart()
                    }
                }

                NumberAnimation {
                    id: vScanAnim
                    target: vScan
                    property: "progress"
                    from: 0
                    to: 1
                    duration: 5200
                    onStopped: {
                        vScanTimer.interval = 1200 + Math.random() * 3500
                        vScan.active = false
                    }
                }

                Connections {
                    target: root
                    function onMotionActiveChanged() {
                        if (!root.motionActive) vScanAnim.stop()
                    }
                }
            }

            // Horizontal laser scanner with live X-coordinate HUD tag
            Item {
                id: hScan
                anchors.fill: parent
                property bool active: false
                property real progress: 0
                visible: root.showScanlines && root.animationsEnabled && active

                Item {
                    width: 84
                    height: root.height
                    x: -84 + hScan.progress * (root.width + 84)

                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: "#00ff2a4b" }
                            GradientStop { position: 1.0; color: "#16ff2a4b" }
                        }
                    }
                    Rectangle {
                        anchors.right: parent.right
                        width: 1
                        height: parent.height
                        color: "#50ff2a4b"
                    }
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.top: parent.top
                        anchors.topMargin: 128
                        text: "X:" + root.pad4(hScan.progress * root.width)
                        color: root.accentHot
                        opacity: 0.5
                        font.family: "monospace"
                        font.pixelSize: 9
                    }
                }

                Timer {
                    id: hScanTimer
                    interval: 900 + Math.random() * 2600
                    running: root.motionActive && !hScan.active
                    repeat: false
                    onTriggered: {
                        hScan.progress = 0
                        hScan.active = true
                        hScanAnim.restart()
                    }
                }

                NumberAnimation {
                    id: hScanAnim
                    target: hScan
                    property: "progress"
                    from: 0
                    to: 1
                    duration: 6200
                    onStopped: {
                        hScanTimer.interval = 1400 + Math.random() * 3500
                        hScan.active = false
                    }
                }

                Connections {
                    target: root
                    function onMotionActiveChanged() {
                        if (!root.motionActive) hScanAnim.stop()
                    }
                }
            }

            // Counter-scrolling precision vernier edge rulers
            Repeater {
                model: root.compact ? 0 : 2
                Item {
                    id: ruler
                    required property int index
                    x: index === 0 ? 16 : root.width - 28
                    y: 0
                    width: 12
                    height: root.height
                    clip: true
                    opacity: root.stage(0.2, 0.55) * 0.65

                    Item {
                        width: ruler.width
                        height: ruler.height

                        NumberAnimation on y {
                            from: ruler.index === 0 ? 0 : -60
                            to: ruler.index === 0 ? -60 : 0
                            duration: 5000
                            loops: Animation.Infinite
                            running: root.motionActive
                        }

                        Repeater {
                            model: Math.ceil(root.height / 12) + 12
                            Rectangle {
                                required property int index
                                y: index * 12
                                width: index % 5 === 0 ? 12 : 5
                                x: ruler.index === 0 ? 0 : 12 - width
                                height: 1
                                color: index % 5 === 0 ? root.accent : root.accentDim
                                opacity: index % 5 === 0 ? 0.75 : 0.45
                            }
                        }
                    }
                }
            }
        }

        // Structural frame lines
        Rectangle {
            width: 1
            height: root.height * root.stage(0.1, 0.6)
            x: root.width * 0.55
            color: root.dividerColor
            opacity: root.width > 960 ? (root.clockFocusIdle ? 0 : 0.75) : 0
            Behavior on opacity { enabled: root.motionActive; NumberAnimation { duration: 380 } }
        }

        Rectangle {
            width: root.width * 0.37 * root.stage(0.2, 0.6)
            height: 1
            x: root.width * 0.55
            y: root.height * 0.16
            color: root.dividerColor
            opacity: root.width > 960 ? (root.clockFocusIdle ? 0 : 0.75) : 0
            Behavior on opacity { enabled: root.motionActive; NumberAnimation { duration: 380 } }
        }

        // =====================================================================
        // LEFT / CENTERED IDLE: ORBITAL REACTOR CORE + PRECISION DIGITAL CLOCK
        // =====================================================================
        Item {
            id: clockCore
            width: root.compact ? root.width - 40 : Math.min(root.width * 0.44, 580)
            height: root.compact ? 96 : 560
            x: (root.compact || root.clockFocusIdle) ? (root.width - width) / 2 : Math.max(48, root.width * 0.055)
            y: root.compact ? 66 : (root.clockFocusIdle ? (root.height - height) / 2 : (root.height - height) / 2 + 8)
            opacity: root.stage(0.05, 0.45)
            scale: (root.clockFocusIdle && !root.compact ? 1.18 : 1.0) * (0.72 + 0.28 * root.stageBack(0.05, 0.75))
            transformOrigin: Item.Center
            Behavior on x { enabled: root.motionActive && root.intro >= 1; NumberAnimation { duration: 650; easing.type: Easing.OutCubic } }
            Behavior on y { enabled: root.motionActive && root.intro >= 1; NumberAnimation { duration: 650; easing.type: Easing.OutCubic } }
            Behavior on scale { enabled: root.motionActive && root.intro >= 1; NumberAnimation { duration: 650; easing.type: Easing.OutCubic } }

            // Multi-ring Orbital Vector HUD centered behind clock
            Item {
                id: orbitalReactor
                visible: root.showOrbitRings && !root.compact
                width: 560
                height: 560
                anchors.centerIn: parent
                opacity: root.stage(0.1, 0.7)

                // Expanding sonar shockwaves
                Repeater {
                    model: root.animationsEnabled ? 2 : 0
                    Rectangle {
                        id: sonarRing
                        required property int index
                        anchors.centerIn: parent
                        width: 540
                        height: 540
                        radius: 270
                        color: "transparent"
                        border.width: 1
                        border.color: root.accent
                        opacity: 0
                        scale: 0.35

                        SequentialAnimation {
                            loops: Animation.Infinite
                            running: root.motionActive
                            PauseAnimation { duration: 1000 + sonarRing.index * 3200 }
                            ParallelAnimation {
                                NumberAnimation { target: sonarRing; property: "scale"; from: 0.35; to: 1.05; duration: 6400; easing.type: Easing.OutCubic }
                                NumberAnimation { target: sonarRing; property: "opacity"; from: 0.24; to: 0; duration: 6400; easing.type: Easing.OutQuad }
                            }
                        }
                    }
                }

                // Outer 72-tick degree ring (clockwise)
                Item {
                    anchors.fill: parent
                    NumberAnimation on rotation {
                        from: 0
                        to: 360
                        duration: root.authenticating ? 14000 : 90000
                        loops: Animation.Infinite
                        running: root.motionActive
                    }

                    Repeater {
                        model: 72
                        Rectangle {
                            required property int index
                            x: 279.5
                            y: 12
                            width: index % 6 === 0 ? 2 : 1
                            height: index % 6 === 0 ? 12 : 5
                            color: index % 6 === 0 ? root.accent : root.accentDim
                            opacity: index % 6 === 0 ? 0.85 : 0.45
                            transform: Rotation { origin.x: 0.5; origin.y: 268; angle: index * 5 }
                        }
                    }
                }

                // Segmented rotating cyber arcs via QtQuick.Shapes (counter-clockwise)
                Shape {
                    id: arcRing
                    anchors.fill: parent
                    transformOrigin: Item.Center

                    NumberAnimation on rotation {
                        from: 360
                        to: 0
                        duration: root.authenticating ? 8000 : 42000
                        loops: Animation.Infinite
                        running: root.motionActive
                    }

                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: "#33ff2a4b"
                        strokeWidth: 1
                        PathAngleArc { centerX: 280; centerY: 280; radiusX: 226; radiusY: 226; startAngle: 0; sweepAngle: 360 }
                    }
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: root.accent
                        strokeWidth: 2
                        PathAngleArc { centerX: 280; centerY: 280; radiusX: 226; radiusY: 226; startAngle: -20; sweepAngle: 62 }
                    }
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: root.accentHot
                        strokeWidth: 2
                        PathAngleArc { centerX: 280; centerY: 280; radiusX: 226; radiusY: 226; startAngle: 110; sweepAngle: 48 }
                    }
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: root.accent
                        strokeWidth: 2
                        PathAngleArc { centerX: 280; centerY: 280; radiusX: 226; radiusY: 226; startAngle: 215; sweepAngle: 75 }
                    }
                }

                // Real-time 60-second circular progress ring
                Shape {
                    anchors.fill: parent
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: "#240c12"
                        strokeWidth: 2
                        PathAngleArc { centerX: 280; centerY: 280; radiusX: 196; radiusY: 196; startAngle: -90; sweepAngle: 360 }
                    }
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: root.accent
                        strokeWidth: 2
                        PathAngleArc { centerX: 280; centerY: 280; radiusX: 196; radiusY: 196; startAngle: -90; sweepAngle: root.secFrac * 360 }
                    }
                }

                // Radar sweep arm + fading trail
                Item {
                    anchors.fill: parent
                    NumberAnimation on rotation {
                        from: 0
                        to: 360
                        duration: root.authenticating ? 2400 : 7500
                        loops: Animation.Infinite
                        running: root.motionActive
                    }

                    Repeater {
                        model: 16
                        Rectangle {
                            required property int index
                            x: 279.5
                            y: 12
                            width: 1
                            height: 110
                            color: root.accent
                            opacity: (1 - index / 16) * 0.25
                            transform: Rotation { origin.x: 0.5; origin.y: 268; angle: -index * 1.6 }
                        }
                    }

                    Rectangle {
                        x: 277
                        y: 9
                        width: 6
                        height: 6
                        radius: 3
                        color: root.accentHot
                        opacity: 0.95
                    }
                }
            }

            // Clock typography & telemetry centered symmetrically inside the orbital rings
            Column {
                anchors.centerIn: parent
                width: parent.width
                spacing: root.compact ? 4 : 12

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 14

                    Text {
                        text: root.dateText
                        color: root.textSecondary
                        font.family: "monospace"
                        font.pixelSize: root.compact ? 10 : 12
                        font.letterSpacing: root.compact ? 1.2 : 1.8 + (1 - root.stage(0.05, 0.55)) * 4
                    }

                    Text {
                        visible: !root.compact
                        text: root.dayMetricsText
                        color: root.accent
                        opacity: 0.85
                        font.family: "monospace"
                        font.pixelSize: 12
                        font.letterSpacing: 1.2
                    }
                }

                Row {
                    id: clockRow
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: root.compact ? 2 : 4

                    Text {
                        text: root.hourText
                        color: root.textPrimary
                        font.family: "monospace"
                        font.pixelSize: root.compact ? 50 : Math.min(126, root.width * 0.08)
                        font.weight: Font.Light
                    }

                    Text {
                        id: clockColon
                        text: ":"
                        color: root.accent
                        font.family: "monospace"
                        font.pixelSize: root.compact ? 50 : Math.min(126, root.width * 0.08)
                        font.weight: Font.Light

                        SequentialAnimation on opacity {
                            loops: Animation.Infinite
                            running: root.motionActive
                            NumberAnimation { to: 0.25; duration: 500; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 1.0; duration: 500; easing.type: Easing.InOutSine }
                            onRunningChanged: if (!running) clockColon.opacity = 1
                        }
                    }

                    Text {
                        id: minuteDigits
                        text: root.minuteText
                        color: root.textPrimary
                        font.family: "monospace"
                        font.pixelSize: root.compact ? 50 : Math.min(126, root.width * 0.08)
                        font.weight: Font.Light
                        transform: Translate { id: minuteSlide }
                        onTextChanged: if (root.motionActive) minuteAnim.restart()
                        ParallelAnimation {
                            id: minuteAnim
                            NumberAnimation { target: minuteSlide; property: "y"; from: 16; to: 0; duration: 360; easing.type: Easing.OutCubic }
                            NumberAnimation { target: minuteDigits; property: "opacity"; from: 0.2; to: 1; duration: 360; easing.type: Easing.OutQuad }
                        }
                    }

                    Column {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: root.compact ? 8 : 16
                        leftPadding: 6
                        spacing: 2

                        Text {
                            id: secDigits
                            text: ":" + root.secondText
                            color: root.accentHot
                            font.family: "monospace"
                            font.pixelSize: root.compact ? 14 : 24
                            font.weight: Font.Medium
                            transform: Translate { id: secSlide }
                            onTextChanged: if (root.motionActive) secSlideAnim.restart()
                            NumberAnimation { id: secSlideAnim; target: secSlide; property: "y"; from: 6; to: 0; duration: 180; easing.type: Easing.OutCubic }
                        }

                        Text {
                            text: root.periodText
                            color: root.textSecondary
                            font.family: "monospace"
                            font.pixelSize: root.compact ? 11 : 13
                            font.weight: Font.Bold
                            font.letterSpacing: 1.2
                        }
                    }
                }

                // Live animated telemetry oscilloscope waveform
                Item {
                    visible: !root.compact
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 310
                    height: 30
                    opacity: root.stage(0.35, 0.45)

                    Canvas {
                        id: waveformCanvas
                        anchors.fill: parent
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)

                            // Baseline
                            ctx.strokeStyle = "#2b0d14"
                            ctx.lineWidth = 1
                            ctx.beginPath()
                            ctx.moveTo(0, height / 2)
                            ctx.lineTo(width, height / 2)
                            ctx.stroke()

                            // Dynamic dual-harmonic crimson wave
                            var amp = root.authenticating ? 11 : 6.0
                            ctx.strokeStyle = root.accent
                            ctx.lineWidth = 1.5
                            ctx.beginPath()
                            for (var x = 0; x <= width; x += 3) {
                                var norm = x / width
                                var env = Math.sin(Math.PI * norm)
                                var y = height / 2
                                    + Math.sin(norm * 14 + root.wavePhase) * amp * env
                                    + Math.cos(norm * 29 - root.wavePhase * 1.6) * (amp * 0.45) * env
                                if (x === 0) ctx.moveTo(x, y)
                                else ctx.lineTo(x, y)
                            }
                            ctx.stroke()
                        }
                    }
                }

                // 28-block precision second meter + diagnostics line
                Column {
                    visible: !root.compact
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 8
                    opacity: root.stage(0.4, 0.45)

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 3
                        Repeater {
                            model: 28
                            Rectangle {
                                required property int index
                                property bool activeSeg: (index / 28) <= root.secFrac
                                width: 8
                                height: activeSeg ? 5 : 3
                                anchors.verticalCenter: parent.verticalCenter
                                color: activeSeg ? root.accent : root.dividerColor
                                opacity: activeSeg ? 0.95 : 0.65
                            }
                        }
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.stage(0.35, 0.45) < 1
                            ? root.typeText("KERNEL AUTH // READY", 0.35, 0.45)
                            : root.diagLine
                        color: root.textMuted
                        font.family: "monospace"
                        font.pixelSize: 10
                        font.letterSpacing: 1.3
                    }
                }
            }
        }

        // =====================================================================
        // RIGHT SIDE: CHAMFERED CYBER-AUTH DECK (Hides smoothly during idle clock mode)
        // =====================================================================
        Item {
            id: authDeck
            width: Math.min(root.width > 960 ? 456 : root.width - 44, 456)
            height: loginForm.implicitHeight + 60
            anchors.left: root.width > 960 ? undefined : parent.left
            anchors.leftMargin: root.width > 960 ? 0 : 22
            anchors.right: root.width > 960 ? parent.right : undefined
            anchors.rightMargin: root.width > 960 ? Math.max(64, root.width * 0.105) : 0
            anchors.top: root.compact ? parent.top : undefined
            anchors.topMargin: root.compact ? 168 : 0
            anchors.verticalCenter: root.compact ? undefined : parent.verticalCenter
            anchors.verticalCenterOffset: 18

            property real introZoom: 0.88 + 0.12 * root.stage(0.15, 0.55)
            property real targetScale: (root.clockFocusIdle ? 0.88 : (root.authenticating ? 1.035 : 1.0)) * root.recoilScale * introZoom
            scale: targetScale
            opacity: root.clockFocusIdle ? 0 : root.stage(0.15, 0.45)
            transformOrigin: Item.Center

            Behavior on scale { enabled: root.motionActive && root.intro >= 1; NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
            Behavior on opacity { enabled: root.motionActive; NumberAnimation { duration: 380; easing.type: Easing.OutCubic } }

            transform: [
                Translate {
                    x: (1 - root.stage(0.15, 0.5)) * 34 + (root.clockFocusIdle ? 36 : 0)
                    Behavior on x { enabled: root.motionActive; NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
                },
                Translate { id: formShake }
            ]

            SequentialAnimation {
                id: shakeAnim
                NumberAnimation { target: formShake; property: "x"; to: -14; duration: 45; easing.type: Easing.OutQuad }
                NumberAnimation { target: formShake; property: "x"; to: 12; duration: 60; easing.type: Easing.InOutQuad }
                NumberAnimation { target: formShake; property: "x"; to: -8; duration: 60; easing.type: Easing.InOutQuad }
                NumberAnimation { target: formShake; property: "x"; to: 4; duration: 55; easing.type: Easing.InOutQuad }
                NumberAnimation { target: formShake; property: "x"; to: 0; duration: 45; easing.type: Easing.InQuad }
            }

            // 45-degree chamfered cyber glass panel via ShapePath
            Shape {
                id: deckShape
                anchors.fill: parent
                property real cut: 18
                property color frameStroke: root.authFailed ? root.errorColor : (root.authenticating ? root.accentHot : root.deckBorder)
                Behavior on frameStroke { enabled: root.motionActive; ColorAnimation { duration: 180 } }

                ShapePath {
                    fillColor: root.deckFill
                    strokeColor: deckShape.frameStroke
                    strokeWidth: 1
                    startX: deckShape.cut; startY: 0
                    PathLine { x: deckShape.width; y: 0 }
                    PathLine { x: deckShape.width; y: deckShape.height - deckShape.cut }
                    PathLine { x: deckShape.width - deckShape.cut; y: deckShape.height }
                    PathLine { x: 0; y: deckShape.height }
                    PathLine { x: 0; y: deckShape.cut }
                    PathLine { x: deckShape.cut; y: 0 }
                }
            }

            // Outer glowing HUD corner brackets + orbiting photon tracer
            Item {
                id: formFrame
                visible: !root.compact
                anchors.fill: parent
                anchors.margins: -10
                property real len: 20 * root.stage(0.25, 0.5)
                property color tone: root.authFailed ? root.errorColor : root.accent
                property real pulse: 1
                opacity: root.stage(0.25, 0.5) * pulse
                Behavior on tone { enabled: root.motionActive; ColorAnimation { duration: 160 } }

                SequentialAnimation on pulse {
                    loops: Animation.Infinite
                    running: root.authenticating && root.animationsEnabled
                    NumberAnimation { to: 0.4; duration: 380; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1.0; duration: 380; easing.type: Easing.InOutSine }
                    onRunningChanged: if (!running) formFrame.pulse = 1
                }

                Rectangle { x: 0; y: 0; width: formFrame.len; height: 2; color: formFrame.tone }
                Rectangle { x: 0; y: 0; width: 2; height: formFrame.len; color: formFrame.tone }
                Rectangle { x: formFrame.width - formFrame.len; y: 0; width: formFrame.len; height: 2; color: formFrame.tone }
                Rectangle { x: formFrame.width - 2; y: 0; width: 2; height: formFrame.len; color: formFrame.tone }
                Rectangle { x: 0; y: formFrame.height - 2; width: formFrame.len; height: 2; color: formFrame.tone }
                Rectangle { x: 0; y: formFrame.height - formFrame.len; width: 2; height: formFrame.len; color: formFrame.tone }
                Rectangle { x: formFrame.width - formFrame.len; y: formFrame.height - 2; width: formFrame.len; height: 2; color: formFrame.tone }
                Rectangle { x: formFrame.width - 2; y: formFrame.height - formFrame.len; width: 2; height: formFrame.len; color: formFrame.tone }

                // Orbiting perimeter tracer spark
                property real lap: 0
                property real dist: lap * 2 * (width + height)
                property real runX: dist < width ? dist : dist < width + height ? width : dist < 2 * width + height ? width - (dist - width - height) : 0
                property real runY: dist < width ? 0 : dist < width + height ? dist - width : dist < 2 * width + height ? height : height - (dist - 2 * width - height)

                NumberAnimation on lap {
                    from: 0
                    to: 1
                    duration: root.authenticating ? 1800 : 6500
                    loops: Animation.Infinite
                    running: root.motionActive && !root.compact
                }

                Rectangle { x: formFrame.runX - 8; y: formFrame.runY - 8; width: 16; height: 16; radius: 8; color: formFrame.tone; opacity: 0.2 }
                Rectangle { x: formFrame.runX - 2; y: formFrame.runY - 2; width: 4; height: 4; color: "#ffffff" }
            }

            Column {
                id: loginForm
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 30
                anchors.rightMargin: 30
                spacing: root.compact ? 7 : 13

                // Header row with rotating user avatar badge
                Item {
                    width: parent.width
                    height: 56

                    Column {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4

                        Row {
                            spacing: 8
                            Text {
                                text: "01"
                                color: root.accent
                                font.family: "monospace"
                                font.pixelSize: 12
                                font.weight: Font.Bold
                            }
                            Text {
                                text: "//  BIOMETRIC & PAM GATE"
                                color: root.textSecondary
                                font.family: "monospace"
                                font.pixelSize: 11
                                font.letterSpacing: 1.3
                            }
                        }

                        Row {
                            spacing: 0
                            Text {
                                text: "authenticate"
                                color: root.textPrimary
                                font.family: "monospace"
                                font.pixelSize: root.compact ? 22 : 25
                                font.weight: Font.Medium
                            }
                            Text {
                                text: "();"
                                color: root.accent
                                font.family: "monospace"
                                font.pixelSize: root.compact ? 22 : 25
                                font.weight: Font.Medium
                            }
                            Item {
                                width: 18
                                height: 28
                                Rectangle {
                                    id: titleCaret
                                    x: 5
                                    y: 22
                                    width: 11
                                    height: 3
                                    color: root.accent
                                    SequentialAnimation on opacity {
                                        loops: Animation.Infinite
                                        running: root.motionActive
                                        NumberAnimation { to: 0.1; duration: 80 }
                                        PauseAnimation { duration: 380 }
                                        NumberAnimation { to: 1.0; duration: 80 }
                                        PauseAnimation { duration: 380 }
                                        onRunningChanged: if (!running) titleCaret.opacity = 1
                                    }
                                }
                            }
                        }
                    }

                    // Rotating orbital user monogram ring
                    Item {
                        id: userRing
                        width: 48
                        height: 48
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        scale: userRingHover.hovered && root.motionActive ? 1.12 : 1.0
                        HoverHandler { id: userRingHover }
                        Behavior on scale { enabled: root.motionActive; NumberAnimation { duration: 180; easing.type: Easing.OutBack } }

                        Shape {
                            anchors.fill: parent
                            NumberAnimation on rotation {
                                from: 0; to: 360
                                duration: root.authenticating ? 2000 : 12000
                                loops: Animation.Infinite
                                running: root.motionActive
                            }
                            ShapePath {
                                fillColor: "transparent"
                                strokeColor: root.accentDim
                                strokeWidth: 1
                                PathAngleArc { centerX: 24; centerY: 24; radiusX: 22; radiusY: 22; startAngle: 0; sweepAngle: 360 }
                            }
                            ShapePath {
                                fillColor: "transparent"
                                strokeColor: root.accent
                                strokeWidth: 2
                                PathAngleArc { centerX: 24; centerY: 24; radiusX: 22; radiusY: 22; startAngle: -30; sweepAngle: 85 }
                            }
                            ShapePath {
                                fillColor: "transparent"
                                strokeColor: root.accentHot
                                strokeWidth: 2
                                PathAngleArc { centerX: 24; centerY: 24; radiusX: 22; radiusY: 22; startAngle: 150; sweepAngle: 85 }
                            }
                        }

                        Rectangle {
                            anchors.centerIn: parent
                            width: 34
                            height: 34
                            radius: 17
                            color: "#1a080e"
                            border.color: root.accentDim
                            border.width: 1

                            Text {
                                anchors.centerIn: parent
                                text: root.userInitials(usernameField.text)
                                color: root.textPrimary
                                font.family: "monospace"
                                font.pixelSize: 12
                                font.weight: Font.Bold
                            }
                        }
                    }
                }

                // IDENTITY FIELD
                Row {
                    width: parent.width
                    Text {
                        text: "IDENTITY [USER]"
                        color: usernameField.activeFocus ? root.accentHot : root.textSecondary
                        font.family: "monospace"
                        font.pixelSize: 10
                        font.letterSpacing: 1.5
                        Behavior on color { enabled: root.motionActive; ColorAnimation { duration: 150 } }
                    }
                }

                Item {
                    width: parent.width
                    height: root.compact ? 36 : 42

                    Rectangle {
                        anchors.fill: parent
                        color: usernameField.activeFocus ? "#18080d" : "#0f0609"
                        border.color: usernameField.activeFocus ? root.accentDim : "#2b1218"
                        border.width: 1
                        Behavior on color { enabled: root.motionActive; ColorAnimation { duration: 160 } }
                    }

                    Rectangle {
                        width: 3
                        height: usernameField.activeFocus ? parent.height : 0
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        color: root.accent
                        Behavior on height { enabled: root.motionActive; NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    }

                    TextField {
                        id: usernameField
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 10
                        placeholderText: "username"
                        color: root.textPrimary
                        placeholderTextColor: root.textPlaceholder
                        font.family: "monospace"
                        font.pixelSize: 15
                        leftPadding: 0
                        rightPadding: 8
                        selectByMouse: true
                        text: userModel.lastUser
                        Keys.priority: Keys.BeforeItem
                        Keys.onPressed: root.noteActivity()
                        cursorDelegate: CursorDash {
                            height: usernameField.font.pixelSize
                            activeFocusFlag: usernameField.activeFocus
                        }
                        onAccepted: passwordField.forceActiveFocus()
                        background: Rectangle { color: "transparent"; border.width: 0 }
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        height: 2
                        width: usernameField.activeFocus ? parent.width : 0
                        color: root.accent
                        Behavior on width { enabled: root.motionActive; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                    }
                }

                // PASSPHRASE FIELD (with reveal toggle)
                Item {
                    width: parent.width
                    height: 14
                    Text {
                        text: "PASSPHRASE [KEY]"
                        color: root.authFailed ? root.errorColor : (passwordField.activeFocus ? root.accentHot : root.textSecondary)
                        font.family: "monospace"
                        font.pixelSize: 10
                        font.letterSpacing: 1.5
                        Behavior on color { enabled: root.motionActive; ColorAnimation { duration: 150 } }
                    }
                    Text {
                        anchors.right: parent.right
                        text: root.showPassword ? "[HIDE]" : "[SHOW]"
                        color: showPassMouse.containsMouse ? "#ffffff" : root.textMuted
                        font.family: "monospace"
                        font.pixelSize: 9
                        font.letterSpacing: 0.8
                        MouseArea {
                            id: showPassMouse
                            anchors.fill: parent
                            anchors.margins: -4
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.showPassword = !root.showPassword
                                root.noteActivity()
                            }
                        }
                    }
                }

                Item {
                    width: parent.width
                    height: root.compact ? 36 : 42

                    Rectangle {
                        anchors.fill: parent
                        color: root.authFailed ? "#211306" : (passwordField.activeFocus ? "#18080d" : "#0f0609")
                        border.color: root.authFailed ? root.errorColor : (passwordField.activeFocus ? root.accentDim : "#2b1218")
                        border.width: 1
                        Behavior on color { enabled: root.motionActive; ColorAnimation { duration: 160 } }
                    }

                    Rectangle {
                        width: 3
                        height: (passwordField.activeFocus || root.authFailed) ? parent.height : 0
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        color: root.authFailed ? root.errorColor : root.accent
                        Behavior on height { enabled: root.motionActive; NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    }

                    TextField {
                        id: passwordField
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 10
                        placeholderText: "••••••••••••"
                        color: root.textPrimary
                        placeholderTextColor: root.textPlaceholder
                        font.family: "monospace"
                        font.pixelSize: 15
                        leftPadding: 0
                        rightPadding: 8
                        echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                        selectByMouse: true
                        Keys.priority: Keys.BeforeItem
                        Keys.onPressed: {
                            root.authFailed = false
                            root.noteActivity()
                        }
                        cursorDelegate: CursorDash {
                            height: passwordField.font.pixelSize
                            activeFocusFlag: passwordField.activeFocus
                        }
                        background: Rectangle { color: "transparent"; border.width: 0 }
                        onAccepted: root.submitLogin()
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        height: 2
                        width: (passwordField.activeFocus || root.authFailed) ? parent.width : 0
                        color: root.authFailed ? root.errorColor : root.accent
                        Behavior on width { enabled: root.motionActive; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                    }
                }

                // DESKTOP ENVIRONMENT SELECTOR
                Row {
                    width: parent.width
                    spacing: 12
                    Text {
                        text: "ENV"
                        color: root.textSecondary
                        font.family: "monospace"
                        font.pixelSize: 10
                        font.letterSpacing: 1.5
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    ComboBox {
                        id: sessionBox
                        width: parent.width - 36
                        height: root.compact ? 32 : 36
                        model: sessionModel
                        textRole: "name"
                        currentIndex: sessionModel.lastIndex
                        Keys.priority: Keys.BeforeItem
                        Keys.onPressed: root.noteActivity()
                        font.family: "monospace"
                        font.pixelSize: 12
                        leftPadding: 10
                        rightPadding: 28
                        contentItem: Text {
                            text: sessionBox.displayText || "Default session"
                            color: root.textList
                            font: sessionBox.font
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                        }
                        indicator: Text {
                            text: "▾"
                            color: root.accent
                            font.family: "monospace"
                            font.pixelSize: 14
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            rotation: sessionBox.popup.visible ? 180 : 0
                            Behavior on rotation { enabled: root.motionActive; NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                        }
                        background: Rectangle {
                            color: "#0f0609"
                            border.color: sessionBox.popup.visible ? root.accent : "#2b1218"
                            border.width: 1
                        }
                        popup: Popup {
                            y: sessionBox.height + 4
                            width: sessionBox.width
                            padding: 4
                            enter: Transition {
                                enabled: root.motionActive
                                ParallelAnimation {
                                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 150; easing.type: Easing.OutCubic }
                                    NumberAnimation { property: "scale"; from: 0.94; to: 1.0; duration: 160; easing.type: Easing.OutBack }
                                }
                            }
                            exit: Transition {
                                enabled: root.motionActive
                                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 100; easing.type: Easing.InCubic }
                            }
                            background: Rectangle {
                                color: root.popupBg
                                border.color: root.popupBorder
                                border.width: 1
                            }
                            contentItem: ListView {
                                clip: true
                                implicitHeight: Math.min(contentHeight, 220)
                                model: sessionBox.popup.visible ? sessionBox.delegateModel : null
                                currentIndex: sessionBox.highlightedIndex
                                ScrollIndicator.vertical: ScrollIndicator { }
                            }
                        }
                        delegate: ItemDelegate {
                            width: sessionBox.width - 8
                            text: model.name
                            highlighted: sessionBox.highlightedIndex === index
                            contentItem: Text {
                                text: ">> " + parent.text
                                color: parent.highlighted ? root.accentHot : root.textList
                                font: sessionBox.font
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                                leftPadding: parent.highlighted ? 6 : 0
                                Behavior on leftPadding { enabled: root.motionActive; NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }
                            }
                            background: Rectangle {
                                color: parent.highlighted ? root.popupHighlight : "transparent"
                            }
                        }
                    }
                }

                // FEEDBACK MESSAGE
                Text {
                    id: feedback
                    width: parent.width
                    height: 16
                    opacity: text.length > 0 ? 1 : 0
                    text: root.message
                    color: root.errorColor
                    font.family: "monospace"
                    font.pixelSize: 10
                    font.letterSpacing: 0.6
                    elide: Text.ElideRight
                    Behavior on opacity { enabled: root.motionActive; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                }

                // PRIMARY ACTION BUTTON
                Button {
                    id: signInButton
                    width: parent.width
                    height: root.compact ? 42 : 48
                    hoverEnabled: true
                    scale: down ? 0.96 : (hovered && root.motionActive ? 1.025 : 1.0)
                    property color tone: root.leaving ? root.successColor
                                       : root.denied ? root.errorColor
                                       : (hovered ? "#ffffff" : root.accent)
                    Behavior on tone { enabled: root.motionActive; ColorAnimation { duration: 160 } }
                    Behavior on scale { enabled: root.motionActive; NumberAnimation { duration: 150; easing.type: Easing.OutBack } }

                    property real fill: 0

                    NumberAnimation {
                        id: fillAnim
                        target: signInButton
                        property: "fill"
                        from: 0
                        to: 0.9
                        duration: 2400
                        easing.type: Easing.OutCubic
                    }

                    NumberAnimation {
                        id: fillFinish
                        target: signInButton
                        property: "fill"
                        to: 1
                        duration: 180
                        easing.type: Easing.OutQuad
                    }

                    Connections {
                        target: root
                        function onAuthenticatingChanged() {
                            if (root.authenticating) { fillFinish.stop(); fillAnim.restart() }
                        }
                        function onLeavingChanged() {
                            if (root.leaving) { fillAnim.stop(); fillFinish.restart() }
                        }
                        function onDeniedChanged() {
                            if (root.denied) { fillAnim.stop(); fillFinish.restart() }
                            else if (!root.authenticating && !root.leaving) signInButton.fill = 0
                        }
                    }

                    text: root.leaving ? "ACCESS GRANTED"
                        : root.denied ? "ACCESS DENIED"
                        : root.authenticating ? root.checkMessages[root.checkStep % root.checkMessages.length]
                        : "INITIALIZE SESSION"
                    onClicked: root.submitLogin()

                    contentItem: Item {
                        Row {
                            spacing: signInButton.hovered ? 14 : 10
                            anchors.centerIn: parent
                            Behavior on spacing { enabled: root.motionActive; NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                            Text {
                                text: root.leaving ? "✓"
                                    : root.denied ? "!"
                                    : root.authenticating ? ["|", "/", "-", "\\"][root.spinStep % 4]
                                    : ">>"
                                color: root.leaving ? root.successColor : (root.denied ? root.errorColor : root.accent)
                                font.family: "monospace"
                                font.pixelSize: 13
                                font.weight: Font.Bold
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: signInButton.text
                                color: signInButton.tone
                                font.family: "monospace"
                                font.pixelSize: 12
                                font.weight: Font.Bold
                                font.letterSpacing: 1.6
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                    }

                    background: Rectangle {
                        color: root.leaving ? "#102e36"
                             : root.denied ? (signInButton.hovered ? root.errorHoverBg : root.errorBg)
                             : signInButton.down ? root.accentDownBg
                             : signInButton.hovered ? root.accentHoverBg : "#14060a"
                        border.color: root.leaving ? root.successColor
                                    : root.denied ? root.errorColor
                                    : (signInButton.hovered || signInButton.activeFocus ? root.accentHot : root.accent)
                        border.width: signInButton.activeFocus ? 2 : 1
                        Behavior on color { enabled: root.motionActive; ColorAnimation { duration: 130 } }

                        Rectangle {
                            x: 1; y: 1
                            width: Math.max(0, (parent.width - 2) * signInButton.fill)
                            height: parent.height - 2
                            color: root.leaving ? root.successColor : (root.denied ? root.errorColor : root.accent)
                            opacity: 0.28

                            Rectangle {
                                anchors.right: parent.right
                                width: 2
                                height: parent.height
                                color: "#ffffff"
                                opacity: 0.9
                                visible: parent.width > 2
                            }
                        }

                        Item {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 2
                            clip: true
                            visible: root.authenticating

                            Rectangle {
                                width: 110
                                height: 2
                                color: root.accentHot
                                SequentialAnimation on x {
                                    loops: Animation.Infinite
                                    running: root.authenticating && root.animationsEnabled
                                    NumberAnimation { from: -110; to: signInButton.width; duration: 750; easing.type: Easing.InOutSine }
                                }
                            }
                        }
                    }
                }

                // Keyboard shortcut hint
                Row {
                    spacing: 6
                    Text { text: "↵"; color: root.accent; font.family: "monospace"; font.pixelSize: 11 }
                    Text {
                        text: root.compact ? "press enter to authenticate" : "ENTER: AUTH  //  F3: TOGGLE FX"
                        color: root.textMuted
                        font.family: "monospace"
                        font.pixelSize: 9
                        font.letterSpacing: 0.7
                    }
                }
            }
        }

        // =====================================================================
        // TOP HUD BAR: OWNER IDENTITY + CLEAR-SCAN QR + LIVE TELEMETRY
        // =====================================================================
        Item {
            id: topHud
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: root.compact ? 20 : 48
            anchors.rightMargin: root.compact ? 20 : 48
            anchors.topMargin: root.compact ? 16 : 28
            height: root.compact ? 42 : 96
            opacity: root.stage(0, 0.4)
            transform: Translate { y: (1 - root.stage(0, 0.4)) * -18 }

            // Left: Owner badge + QR card
            Row {
                visible: root.showOwnerBadge
                anchors.left: parent.left
                anchors.top: parent.top
                height: root.compact ? identityCol.height : 94
                spacing: 14

                Image {
                    id: themeIcon
                    width: root.compact ? 32 : 42
                    height: root.compact ? 32 : 42
                    anchors.verticalCenter: parent.verticalCenter
                    source: root.ownerLogo
                    fillMode: Image.PreserveAspectFit
                    mipmap: true
                    smooth: true
                    scale: iconHover.hovered && root.motionActive ? 1.1 : 1.0
                    HoverHandler { id: iconHover }
                    Behavior on scale { enabled: root.motionActive; NumberAnimation { duration: 160; easing.type: Easing.OutBack } }
                }

                Column {
                    id: identityCol
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: root.typeText(root.ownerName, 0.05, 0.4)
                        color: root.textPrimary
                        font.family: "monospace"
                        font.pixelSize: root.compact ? 11 : 13
                        font.weight: Font.Bold
                        font.letterSpacing: 0.6
                    }

                    Text {
                        text: root.typeText(root.ownerTitle, 0.12, 0.4)
                        color: root.textSecondary
                        font.family: "monospace"
                        font.pixelSize: root.compact ? 9 : 10
                        font.letterSpacing: 0.8
                    }

                    Text {
                        text: root.typeText(root.websiteUrl, 0.19, 0.4)
                        color: root.accentHot
                        font.family: "monospace"
                        font.pixelSize: root.compact ? 10 : 11
                        font.letterSpacing: 0.4
                    }
                }

                Rectangle {
                    visible: root.showQR && !root.compact
                    width: 1
                    height: 44
                    anchors.verticalCenter: parent.verticalCenter
                    color: root.dividerColor
                }

                // Static-scale QR Card (dims cursor by ~90% on hover for effortless scanning)
                Item {
                    id: qrCard
                    visible: root.showQR && !root.compact
                    width: 93
                    height: 93
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        id: qrMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.BlankCursor
                        acceptedButtons: Qt.NoButton
                    }

                    Rectangle {
                        anchors.fill: parent
                        color: "#12080b"
                        border.color: qrMouse.containsMouse ? root.accentHot : root.accentDim
                        border.width: 1
                        Behavior on border.color { enabled: root.motionActive; ColorAnimation { duration: 150 } }
                    }

                    Image {
                        anchors.centerIn: parent
                        width: 87
                        height: 87
                        source: root.qrImage
                        sourceSize.width: 87
                        sourceSize.height: 87
                        smooth: false
                    }

                    // Corner accents
                    Rectangle { x: 0; y: 0; width: 9; height: 2; color: root.accent }
                    Rectangle { x: 0; y: 0; width: 2; height: 9; color: root.accent }
                    Rectangle { x: parent.width - 9; y: 0; width: 9; height: 2; color: root.accent }
                    Rectangle { x: parent.width - 2; y: 0; width: 2; height: 9; color: root.accent }
                    Rectangle { x: 0; y: parent.height - 2; width: 9; height: 2; color: root.accent }
                    Rectangle { x: 0; y: parent.height - 9; width: 2; height: 9; color: root.accent }
                    Rectangle { x: parent.width - 9; y: parent.height - 2; width: 9; height: 2; color: root.accent }
                    Rectangle { x: parent.width - 2; y: parent.height - 9; width: 2; height: 9; color: root.accent }
                }
            }

            // Right: Live pointer coordinates & uptime telemetry strip
            Row {
                visible: root.showTelemetryStrip && root.width > 960
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 6
                spacing: 14
                opacity: root.stage(0.25, 0.45) * (root.clockFocusIdle ? 0.45 : 0.85)
                Behavior on opacity { enabled: root.motionActive; NumberAnimation { duration: 300 } }

                Text {
                    text: "PTR [" + root.pad4(root.pointerX) + "," + root.pad4(root.pointerY) + "]"
                    color: root.textMuted
                    font.family: "monospace"
                    font.pixelSize: 10
                    font.letterSpacing: 1
                }
                Text { text: "|"; color: root.dividerColor; font.family: "monospace"; font.pixelSize: 10 }
                Text {
                    text: "UP " + root.formatUptime(root.uptimeSeconds)
                    color: root.textSecondary
                    font.family: "monospace"
                    font.pixelSize: 10
                    font.letterSpacing: 1
                }
            }
        }

        // =====================================================================
        // BOTTOM TACTICAL BAR: STATUS + HEX STREAM + POWER MATRIX
        // =====================================================================
        Item {
            id: bottomHud
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: root.compact ? 20 : 48
            anchors.rightMargin: root.compact ? 20 : 48
            anchors.bottomMargin: root.compact ? 14 : 26
            height: 36
            opacity: root.stage(0.4, 0.45)
            transform: Translate { y: (1 - root.stage(0.4, 0.45)) * 16 }

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                Rectangle {
                    id: statusCaret
                    width: 7
                    height: 13
                    color: root.accent
                    anchors.verticalCenter: parent.verticalCenter
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        running: root.motionActive
                        NumberAnimation { to: 0.15; duration: 450; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 1.0; duration: 450; easing.type: Easing.InOutSine }
                        onRunningChanged: if (!running) statusCaret.opacity = 1
                    }
                }

                Text {
                    visible: root.width > 760
                    text: root.authenticating ? "VERIFYING..."
                        : root.clockFocusIdle ? root.idleHintText
                        : root.typeText(root.awaitingText, 0.45, 0.45)
                    width: 200
                    color: root.textSecondary
                    font.family: "monospace"
                    font.pixelSize: 10
                    font.letterSpacing: 1
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            // Center hex telemetry stream
            Text {
                visible: root.width > 1100
                anchors.centerIn: parent
                text: "RX  " + root.hexLine
                color: root.textMuted
                font.family: "monospace"
                font.pixelSize: 10
                font.letterSpacing: 1.4
                opacity: root.clockFocusIdle ? 0.35 : 0.85
            }

            // Right power matrix
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                Text {
                    visible: !root.compact
                    text: "PWR"
                    color: root.textMuted
                    font.family: "monospace"
                    font.pixelSize: 9
                    font.letterSpacing: 1.2
                    anchors.verticalCenter: parent.verticalCenter
                    rightPadding: 4
                }

                PowerActionButton {
                    text: "SLEEP"
                    width: root.compact ? 58 : 74
                    enabled: sddm.canSuspend
                    onClicked: sddm.suspend()
                    accentTone: "#b0969c"
                    disabledText: "#5c4a4e"
                    disabledBg: "#12090b"
                    disabledBorder: "#362227"
                    downBg: "#6e565c"
                }

                PowerActionButton {
                    text: "RESTART"
                    width: root.compact ? 66 : 84
                    enabled: sddm.canReboot
                    onClicked: sddm.reboot()
                    accentTone: "#ff8866"
                    disabledText: "#6e463a"
                    disabledBg: "#140b09"
                    disabledBorder: "#40261e"
                    downBg: "#9e4830"
                }

                PowerActionButton {
                    text: "POWER OFF"
                    width: root.compact ? 78 : 102
                    enabled: sddm.canPowerOff
                    onClicked: sddm.powerOff()
                    accentTone: root.accent
                    disabledText: "#733640"
                    disabledBg: "#17090c"
                    disabledBorder: "#4d1b24"
                    downBg: "#a81830"
                }
            }
        }
    }

    // =========================================================================
    // KINETIC CLICK SHOCKWAVE + CUSTOM PRECISION CURSOR RETICLE
    // =========================================================================
    Rectangle {
        id: clickShockwave
        x: root.rippleX - width / 2
        y: root.rippleY - height / 2
        z: 75
        width: 110
        height: 110
        radius: 55
        color: "transparent"
        border.width: 1.5
        border.color: root.accentHot
        scale: 0.15 + root.rippleProgress * 1.45
        opacity: (1 - root.rippleProgress) * 0.75
        visible: root.rippleProgress < 1.0 && root.motionActive
    }

    Item {
        id: reticle
        x: root.smoothX
        y: root.smoothY
        z: 80
        visible: root.animationsEnabled
        opacity: (root.pointerSeen && pointerHover.hovered && root.motionActive) ? (qrMouse.containsMouse ? 0.08 : 1.0) : 0
        scale: root.pointerDown ? 0.56 : (qrMouse.containsMouse ? 0.82 : 1.0)
        Behavior on opacity { NumberAnimation { duration: 140 } }
        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutBack } }

        // Rotating segmented reticle arcs
        Shape {
            x: -22; y: -22
            width: 44; height: 44
            NumberAnimation on rotation {
                from: 0; to: 360
                duration: 6000
                loops: Animation.Infinite
                running: root.motionActive
            }
            ShapePath {
                fillColor: "transparent"
                strokeColor: root.accent
                strokeWidth: 1
                PathAngleArc { centerX: 22; centerY: 22; radiusX: 16; radiusY: 16; startAngle: 0; sweepAngle: 70 }
            }
            ShapePath {
                fillColor: "transparent"
                strokeColor: root.accentHot
                strokeWidth: 1
                PathAngleArc { centerX: 22; centerY: 22; radiusX: 16; radiusY: 16; startAngle: 180; sweepAngle: 70 }
            }
        }

        // Crosshair ticks
        Rectangle { x: -1; y: -24; width: 2; height: 7; color: root.accent; opacity: 0.85 }
        Rectangle { x: -1; y: 17; width: 2; height: 7; color: root.accent; opacity: 0.85 }
        Rectangle { x: -24; y: -1; width: 7; height: 2; color: root.accent; opacity: 0.85 }
        Rectangle { x: 17; y: -1; width: 7; height: 2; color: root.accent; opacity: 0.85 }
    }

    // Fade to black after successful login
    Rectangle {
        anchors.fill: parent
        z: 90
        color: "#000000"
        opacity: root.leaving ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { enabled: root.animationsEnabled; NumberAnimation { duration: 380; easing.type: Easing.InOutQuad } }
    }

    // Idle blackout: zoom-out + slow fade in, quick zoom-in wake
    Item {
        anchors.fill: parent
        z: 100
        visible: !root.screenActive || blackout.opacity > 0
        focus: !root.screenActive

        Rectangle {
            id: blackout
            anchors.fill: parent
            color: "#000000"
            opacity: root.screenActive ? 0 : 1
            Behavior on opacity {
                enabled: root.animationsEnabled
                NumberAnimation { duration: root.screenActive ? 220 : 1100; easing.type: Easing.InOutQuad }
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !root.screenActive
            onPressed: root.wakeFromIdle()
        }

        Keys.onPressed: function(event) {
            root.wakeFromIdle()
            event.accepted = true
        }
    }

    Component.onCompleted: {
        refreshClock()
        focusInitialInput()
        if (animationsEnabled)
            introAnim.start()
        else
            intro = 1
    }
}
