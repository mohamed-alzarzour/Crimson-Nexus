/*
 * Crimson Nexus Live Wallpaper — Plasma 6 (KPackage)
 * Modular, hardware-integrated cyber-crimson wallpaper with customizable positions/sizes,
 * selectable orbital ring metrics, custom logo/backdrop controls, and fullscreen auto-pause.
 */

import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import org.kde.plasma.plasmoid
import org.kde.ksysguard.sensors as Sensors

WallpaperItem {
    id: root

    // Performance & Auto-Pause
    readonly property bool enableAnimations: root.configuration && root.configuration.enableAnimations !== undefined ? Boolean(root.configuration.enableAnimations) : true
    readonly property int pauseMode: root.configuration && root.configuration.pauseMode !== undefined ? Number(root.configuration.pauseMode) : 1
    readonly property bool pauseSensors: root.configuration && root.configuration.pauseSensors !== undefined ? Boolean(root.configuration.pauseSensors) : true
    readonly property int sensorIntervalMs: Math.max(500, root.configuration && root.configuration.sensorIntervalMs !== undefined ? Number(root.configuration.sensorIntervalMs) : 1500)

    // Visual Style & Scale
    readonly property color accent: root.configuration && root.configuration.accentColor !== undefined ? root.configuration.accentColor : "#ff2a4b"
    readonly property color bgBase: root.configuration && root.configuration.bgColor !== undefined ? root.configuration.bgColor : "#050305"
    readonly property color textPrimary: root.configuration && root.configuration.textPrimaryColor !== undefined ? root.configuration.textPrimaryColor : "#f4eef0"
    readonly property color textSecondary: root.configuration && root.configuration.textSecondaryColor !== undefined ? root.configuration.textSecondaryColor : "#ad9197"
    readonly property real hudAlpha: (root.configuration && root.configuration.hudIntensity !== undefined ? Number(root.configuration.hudIntensity) : 85) / 100.0
    readonly property real uiScale: (root.configuration && root.configuration.uiScalePercent !== undefined ? Number(root.configuration.uiScalePercent) : 100) / 100.0
    readonly property int leftMarginPx: Math.max(20, root.configuration && root.configuration.leftMarginPx !== undefined ? Number(root.configuration.leftMarginPx) : 215)
    readonly property int rightMarginPx: Math.max(20, root.configuration && root.configuration.rightMarginPx !== undefined ? Number(root.configuration.rightMarginPx) : 62)

    // Layout Slots, Offsets & Sizes
    readonly property int centerSlot: root.configuration && root.configuration.centerSlot !== undefined ? Number(root.configuration.centerSlot) : 0
    readonly property int centerOffsetX: root.configuration && root.configuration.centerOffsetX !== undefined ? Number(root.configuration.centerOffsetX) : 0
    readonly property int centerOffsetY: root.configuration && root.configuration.centerOffsetY !== undefined ? Number(root.configuration.centerOffsetY) : 0
    readonly property real centerScale: (root.configuration && root.configuration.centerScalePercent !== undefined ? Number(root.configuration.centerScalePercent) : 100) / 100.0
    readonly property int wing1Slot: root.configuration && root.configuration.wing1Slot !== undefined ? Number(root.configuration.wing1Slot) : 0
    readonly property int wing1OffsetX: root.configuration && root.configuration.wing1OffsetX !== undefined ? Number(root.configuration.wing1OffsetX) : 0
    readonly property int wing1OffsetY: root.configuration && root.configuration.wing1OffsetY !== undefined ? Number(root.configuration.wing1OffsetY) : 0
    readonly property real wing1Scale: (root.configuration && root.configuration.wing1ScalePercent !== undefined ? Number(root.configuration.wing1ScalePercent) : 100) / 100.0
    readonly property int wing1WidthPx: root.configuration && root.configuration.wing1WidthPx !== undefined ? Number(root.configuration.wing1WidthPx) : 0
    readonly property int cpuCoreBarsCount: root.configuration && root.configuration.cpuCoreBarsCount !== undefined ? Number(root.configuration.cpuCoreBarsCount) : 8
    readonly property int wing2Slot: root.configuration && root.configuration.wing2Slot !== undefined ? Number(root.configuration.wing2Slot) : 1
    readonly property int wing2OffsetX: root.configuration && root.configuration.wing2OffsetX !== undefined ? Number(root.configuration.wing2OffsetX) : 0
    readonly property int wing2OffsetY: root.configuration && root.configuration.wing2OffsetY !== undefined ? Number(root.configuration.wing2OffsetY) : 0
    readonly property real wing2Scale: (root.configuration && root.configuration.wing2ScalePercent !== undefined ? Number(root.configuration.wing2ScalePercent) : 100) / 100.0
    readonly property int wing2WidthPx: root.configuration && root.configuration.wing2WidthPx !== undefined ? Number(root.configuration.wing2WidthPx) : 0
    readonly property int clockSlot: root.configuration && root.configuration.clockSlot !== undefined ? Number(root.configuration.clockSlot) : 0
    readonly property int clockOffsetX: root.configuration && root.configuration.clockOffsetX !== undefined ? Number(root.configuration.clockOffsetX) : 0
    readonly property int clockOffsetY: root.configuration && root.configuration.clockOffsetY !== undefined ? Number(root.configuration.clockOffsetY) : 0
    readonly property real clockScale: (root.configuration && root.configuration.clockScalePercent !== undefined ? Number(root.configuration.clockScalePercent) : 100) / 100.0

    // Center Emblem & Logo Backdrop Circle
    readonly property int logoStyle: root.configuration && root.configuration.logoStyle !== undefined ? Number(root.configuration.logoStyle) : 0
    readonly property real logoScale: (root.configuration && root.configuration.logoScalePercent !== undefined ? Number(root.configuration.logoScalePercent) : 100) / 100.0
    readonly property real logoOpacity: (root.configuration && root.configuration.logoOpacityPercent !== undefined ? Number(root.configuration.logoOpacityPercent) : 100) / 100.0
    readonly property int logoOffsetX: root.configuration && root.configuration.logoOffsetX !== undefined ? Number(root.configuration.logoOffsetX) : 0
    readonly property int logoOffsetY: root.configuration && root.configuration.logoOffsetY !== undefined ? Number(root.configuration.logoOffsetY) : 0
    readonly property string customLogoPath: root.configuration && root.configuration.customLogoPath !== undefined ? String(root.configuration.customLogoPath) : ""
    readonly property bool showCoreAura: root.configuration && root.configuration.showCoreAura !== undefined ? Boolean(root.configuration.showCoreAura) : true
    readonly property bool coreAuraUseAccent: root.configuration && root.configuration.coreAuraUseAccent !== undefined ? Boolean(root.configuration.coreAuraUseAccent) : true
    readonly property color coreAuraColor: root.configuration && root.configuration.coreAuraColor !== undefined ? root.configuration.coreAuraColor : "#ff2a4b"
    readonly property real coreAuraSizeScale: (root.configuration && root.configuration.coreAuraSizePercent !== undefined ? Number(root.configuration.coreAuraSizePercent) : 100) / 100.0
    readonly property real coreAuraOpacityScale: (root.configuration && root.configuration.coreAuraOpacityPercent !== undefined ? Number(root.configuration.coreAuraOpacityPercent) : 100) / 100.0

    // Customizable Orbital Rings & Dial
    readonly property bool showTickDial: root.configuration && root.configuration.showTickDial !== undefined ? Boolean(root.configuration.showTickDial) : true
    readonly property real ringsScale: (root.configuration && root.configuration.ringsScalePercent !== undefined ? Number(root.configuration.ringsScalePercent) : 100) / 100.0
    readonly property int ringsSpinSpeedMs: Math.max(4, root.configuration && root.configuration.ringsSpinSpeedSec !== undefined ? Number(root.configuration.ringsSpinSpeedSec) : 24) * 1000
    readonly property bool showCpuRing: root.configuration && root.configuration.showCpuRing !== undefined ? Boolean(root.configuration.showCpuRing) : true
    readonly property int ring1Metric: root.configuration && root.configuration.ring1Metric !== undefined ? Number(root.configuration.ring1Metric) : 0
    readonly property real ring1Thickness: Math.max(0.5, root.configuration && root.configuration.ring1Thickness !== undefined ? Number(root.configuration.ring1Thickness) : 3.5)
    readonly property bool ring1Spin: root.configuration && root.configuration.ring1Spin !== undefined ? Boolean(root.configuration.ring1Spin) : false
    readonly property bool ring1UseCustomColor: root.configuration && root.configuration.ring1UseCustomColor !== undefined ? Boolean(root.configuration.ring1UseCustomColor) : false
    readonly property color ring1Color: root.configuration && root.configuration.ring1Color !== undefined ? root.configuration.ring1Color : "#ff2a4b"
    readonly property bool showRamRing: root.configuration && root.configuration.showRamRing !== undefined ? Boolean(root.configuration.showRamRing) : true
    readonly property int ring2Metric: root.configuration && root.configuration.ring2Metric !== undefined ? Number(root.configuration.ring2Metric) : 1
    readonly property real ring2Thickness: Math.max(0.5, root.configuration && root.configuration.ring2Thickness !== undefined ? Number(root.configuration.ring2Thickness) : 2.5)
    readonly property bool ring2Spin: root.configuration && root.configuration.ring2Spin !== undefined ? Boolean(root.configuration.ring2Spin) : false
    readonly property bool ring2UseCustomColor: root.configuration && root.configuration.ring2UseCustomColor !== undefined ? Boolean(root.configuration.ring2UseCustomColor) : false
    readonly property color ring2Color: root.configuration && root.configuration.ring2Color !== undefined ? root.configuration.ring2Color : "#ff6b81"
    readonly property bool showGpuRing: root.configuration && root.configuration.showGpuRing !== undefined ? Boolean(root.configuration.showGpuRing) : true
    readonly property int ring3Metric: root.configuration && root.configuration.ring3Metric !== undefined ? Number(root.configuration.ring3Metric) : 2
    readonly property real ring3Thickness: Math.max(0.5, root.configuration && root.configuration.ring3Thickness !== undefined ? Number(root.configuration.ring3Thickness) : 2.0)
    readonly property bool ring3Spin: root.configuration && root.configuration.ring3Spin !== undefined ? Boolean(root.configuration.ring3Spin) : false
    readonly property bool ring3UseCustomColor: root.configuration && root.configuration.ring3UseCustomColor !== undefined ? Boolean(root.configuration.ring3UseCustomColor) : false
    readonly property color ring3Color: root.configuration && root.configuration.ring3Color !== undefined ? root.configuration.ring3Color : "#ff8599"

    // Granular Per-Part Animations
    readonly property bool showAurora: root.configuration && root.configuration.showAurora !== undefined ? Boolean(root.configuration.showAurora) : true
    readonly property bool animAuroraPulse: root.configuration && root.configuration.animAuroraPulse !== undefined ? Boolean(root.configuration.animAuroraPulse) : true
    readonly property int auroraSpeedMs: Math.max(2, root.configuration && root.configuration.auroraSpeedSec !== undefined ? Number(root.configuration.auroraSpeedSec) : 6) * 1000
    readonly property bool animTickDial: root.configuration && root.configuration.animTickDial !== undefined ? Boolean(root.configuration.animTickDial) : true
    readonly property int dialSpeedMs: Math.max(10, root.configuration && root.configuration.dialSpeedSec !== undefined ? Number(root.configuration.dialSpeedSec) : 60) * 1000
    readonly property bool animRadarBeacon: root.configuration && root.configuration.animRadarBeacon !== undefined ? Boolean(root.configuration.animRadarBeacon) : true
    readonly property int radarSpeedMs: Math.max(3, root.configuration && root.configuration.radarSpeedSec !== undefined ? Number(root.configuration.radarSpeedSec) : 12) * 1000
    readonly property bool animAuraPulse: root.configuration && root.configuration.animAuraPulse !== undefined ? Boolean(root.configuration.animAuraPulse) : true
    readonly property bool animLogoPulse: root.configuration && root.configuration.animLogoPulse !== undefined ? Boolean(root.configuration.animLogoPulse) : true
    readonly property bool animBarEasing: root.configuration && root.configuration.animBarEasing !== undefined ? Boolean(root.configuration.animBarEasing) : true
    readonly property bool animColonBlink: root.configuration && root.configuration.animColonBlink !== undefined ? Boolean(root.configuration.animColonBlink) : true
    readonly property bool animNetGraph: root.configuration && root.configuration.animNetGraph !== undefined ? Boolean(root.configuration.animNetGraph) : true
    readonly property bool showGrid: root.configuration && root.configuration.showGrid !== undefined ? Boolean(root.configuration.showGrid) : true
    readonly property bool showHorizonLines: root.configuration && root.configuration.showHorizonLines !== undefined ? Boolean(root.configuration.showHorizonLines) : true
    readonly property bool showScanline: root.configuration && root.configuration.showScanline !== undefined ? Boolean(root.configuration.showScanline) : true
    readonly property int scanlineSpeedMs: Math.max(3, root.configuration && root.configuration.scanlineSpeedSec !== undefined ? Number(root.configuration.scanlineSpeedSec) : 8) * 1000
    readonly property bool showParticles: root.configuration && root.configuration.showParticles !== undefined ? Boolean(root.configuration.showParticles) : true
    readonly property int particleCount: Math.max(0, root.configuration && root.configuration.particleCount !== undefined ? Number(root.configuration.particleCount) : 10)
    readonly property int particleSpeedMs: Math.max(4, root.configuration && root.configuration.particleSpeedSec !== undefined ? Number(root.configuration.particleSpeedSec) : 12) * 1000

    // Independent Hardware & Time Modules
    readonly property bool showCpu: root.configuration && root.configuration.showCpu !== undefined ? Boolean(root.configuration.showCpu) : true
    readonly property bool showCpuCores: root.configuration && root.configuration.showCpuCores !== undefined ? Boolean(root.configuration.showCpuCores) : true
    readonly property bool showTemps: root.configuration && root.configuration.showTemps !== undefined ? Boolean(root.configuration.showTemps) : true
    readonly property bool showRam: root.configuration && root.configuration.showRam !== undefined ? Boolean(root.configuration.showRam) : true
    readonly property bool showGpu1: root.configuration && root.configuration.showGpu1 !== undefined ? Boolean(root.configuration.showGpu1) : true
    readonly property bool showGpu2: root.configuration && root.configuration.showGpu2 !== undefined ? Boolean(root.configuration.showGpu2) : true
    readonly property bool showDisk: root.configuration && root.configuration.showDisk !== undefined ? Boolean(root.configuration.showDisk) : true
    readonly property bool showNetwork: root.configuration && root.configuration.showNetwork !== undefined ? Boolean(root.configuration.showNetwork) : true
    readonly property bool showNetGraph: root.configuration && root.configuration.showNetGraph !== undefined ? Boolean(root.configuration.showNetGraph) : true
    readonly property bool showClock: root.configuration && root.configuration.showClock !== undefined ? Boolean(root.configuration.showClock) : true
    readonly property bool clock24Hour: root.configuration && root.configuration.clock24Hour !== undefined ? Boolean(root.configuration.clock24Hour) : false
    readonly property bool showSeconds: root.configuration && root.configuration.showSeconds !== undefined ? Boolean(root.configuration.showSeconds) : false
    readonly property bool showDate: root.configuration && root.configuration.showDate !== undefined ? Boolean(root.configuration.showDate) : true
    readonly property bool showQuickSummary: root.configuration && root.configuration.showQuickSummary !== undefined ? Boolean(root.configuration.showQuickSummary) : true
    readonly property bool showOsInfo: root.configuration && root.configuration.showOsInfo !== undefined ? Boolean(root.configuration.showOsInfo) : true

    // Custom Text & Sensors
    readonly property string osBrandOverride: root.configuration && root.configuration.osBrandOverride !== undefined ? String(root.configuration.osBrandOverride) : "Kubuntu"
    readonly property string customText: root.configuration && root.configuration.customText !== undefined ? String(root.configuration.customText) : ""
    readonly property bool custom1Enabled: root.configuration && root.configuration.custom1Enabled !== undefined ? Boolean(root.configuration.custom1Enabled) : false
    readonly property string custom1Label: root.configuration && root.configuration.custom1Label !== undefined ? String(root.configuration.custom1Label) : "BAT"
    readonly property string custom1SensorId: root.configuration && root.configuration.custom1SensorId !== undefined ? String(root.configuration.custom1SensorId) : "power/41167/chargePercentage"
    readonly property bool custom2Enabled: root.configuration && root.configuration.custom2Enabled !== undefined ? Boolean(root.configuration.custom2Enabled) : false
    readonly property string custom2Label: root.configuration && root.configuration.custom2Label !== undefined ? String(root.configuration.custom2Label) : "SWAP"
    readonly property string custom2SensorId: root.configuration && root.configuration.custom2SensorId !== undefined ? String(root.configuration.custom2SensorId) : "memory/swap/usedPercent"
    readonly property bool custom3Enabled: root.configuration && root.configuration.custom3Enabled !== undefined ? Boolean(root.configuration.custom3Enabled) : false
    readonly property string custom3Label: root.configuration && root.configuration.custom3Label !== undefined ? String(root.configuration.custom3Label) : "LOAD"
    readonly property string custom3SensorId: root.configuration && root.configuration.custom3SensorId !== undefined ? String(root.configuration.custom3SensorId) : "cpu/loadaverages/loadaverage1"

    // Layout geometry
    readonly property bool compact: width < 960 || height < 620
    readonly property bool anyCenterVisible: logoStyle !== 2 || showCoreAura || showTickDial || showCpuRing || showRamRing || showGpuRing || animRadarBeacon
    readonly property real reactorBaseSize: (compact ? Math.min(width * 0.72, 320) : 440) * uiScale * centerScale
    readonly property real baseCenterX: {
        if (centerSlot === 4) return Math.max(leftMarginPx + reactorBaseSize / 2, width * 0.30)
        if (centerSlot === 5) return Math.min(width - rightMarginPx - reactorBaseSize / 2, width * 0.70)
        return width * 0.5
    }
    readonly property real baseCenterY: {
        if (centerSlot === 1) return height * 0.50
        if (centerSlot === 2) return height * 0.30
        if (centerSlot === 3) return height * 0.60
        if (centerSlot === 4 || centerSlot === 5) return height * 0.46
        return anyCenterVisible ? (compact ? height * 0.42 : height * 0.43) : height * 0.46
    }
    readonly property real reactorCenterX: baseCenterX + width * (centerOffsetX / 100.0)
    readonly property real reactorCenterY: baseCenterY + height * (centerOffsetY / 100.0)
    readonly property real reactorY: reactorCenterY

    accentColor: accent

    // Derived palette
    readonly property color accentSoft: Qt.lighter(accent, 1.28)
    readonly property color accentRose: Qt.lighter(accent, 1.48)
    readonly property color accentDim: Qt.rgba(accent.r * 0.45, accent.g * 0.45, accent.b * 0.45, 0.7)
    readonly property color panelWashTop: Qt.rgba(accent.r * 0.14 + 0.04, accent.g * 0.08 + 0.015, accent.b * 0.10 + 0.02, 0.85)
    readonly property color panelWashMid: Qt.rgba(accent.r * 0.07 + 0.02, accent.g * 0.04 + 0.008, accent.b * 0.05 + 0.01, 0.6)
    readonly property color auroraGlow: Qt.rgba(accent.r * 0.44, accent.g * 0.11, accent.b * 0.18, 0.28)
    readonly property color textMuted: Qt.rgba(textSecondary.r * 0.67, textSecondary.g * 0.61, textSecondary.b * 0.64, 1.0)
    readonly property color horizonLine: Qt.rgba(accent.r * 0.55, accent.g * 0.18, accent.b * 0.24, 0.42)

    readonly property bool onDesktop: root.parent !== null && root.parent.appletsLayout !== undefined

    Loader {
        id: pauseLoader
        active: root.pauseMode > 0 && root.onDesktop
        source: "PauseMonitor.qml"
        onLoaded: {
            item.screenGeometry = Qt.binding(function() {
                return Qt.rect(root.Screen.virtualX, root.Screen.virtualY, root.Screen.width, root.Screen.height)
            })
            item.mode = Qt.binding(function() { return root.pauseMode })
        }
    }

    readonly property bool pausedByWindow: pauseLoader.status === Loader.Ready && pauseLoader.item !== null && pauseLoader.item.covered
    readonly property bool motionActive: enableAnimations && !pausedByWindow
    readonly property bool sensorsActive: !(pauseSensors && pausedByWindow)

    function pad2(v) { return v < 10 ? ("0" + v) : String(v) }

    function numVal(v) {
        if (v === undefined || v === null) return 0
        var n = Number(v)
        return isNaN(n) ? 0 : n
    }

    function clamp01(v) { return Math.max(0, Math.min(1, v)) }

    function formatBytes(bytes) {
        var b = numVal(bytes)
        if (b <= 0) return "0 B"
        var units = ["B", "K", "M", "G", "T"]
        var idx = Math.min(units.length - 1, Math.floor(Math.log(b) / Math.log(1024)))
        return (b / Math.pow(1024, idx)).toFixed(idx >= 3 ? 1 : 0) + units[idx]
    }

    function formatRate(bytesPerSec) {
        var b = numVal(bytesPerSec)
        if (b < 1024) return Math.round(b) + " B/s"
        if (b < 1048576) return (b / 1024).toFixed(1) + " KB/s"
        return (b / 1048576).toFixed(1) + " MB/s"
    }

    function formatUptime(secs) {
        var s = Math.max(0, Math.floor(numVal(secs)))
        var d = Math.floor(s / 86400)
        var h = Math.floor((s % 86400) / 3600)
        var m = Math.floor((s % 3600) / 60)
        if (d > 0) return d + "d " + pad2(h) + "h " + pad2(m) + "m"
        return pad2(h) + "h " + pad2(m) + "m"
    }

    function gpuTitle(sensorName, fallback) {
        if (!sensorName) return fallback
        var s = String(sensorName).trim()
        if (s.length === 0 || s === "GPU 1" || s === "GPU 2") return fallback
        return s
    }

    function rgbaCss(c, alpha) {
        return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255) + "," + alpha + ")"
    }

    function formatOsDisplay(raw) {
        var sys = raw ? String(raw).trim() : ""
        var brand = root.osBrandOverride.trim()
        if (brand.length === 0) return (sys.length > 0 ? sys : "LINUX").toUpperCase()
        if (sys.length === 0) return brand.toUpperCase()
        if (brand.indexOf(" ") === -1 && /^ubuntu\b/i.test(sys)) {
            return sys.replace(/^ubuntu\b/i, brand).toUpperCase()
        }
        return brand.toUpperCase()
    }

    function ringUsesMetric(m) {
        return (root.showCpuRing && root.ring1Metric === m)
            || (root.showRamRing && root.ring2Metric === m)
            || (root.showGpuRing && root.ring3Metric === m)
    }

    function metricFraction(m) {
        switch (m) {
        case 0: return root.cpuFrac
        case 1: return root.ramFrac
        case 2: return Math.max(root.gpu1Frac, root.gpu2Frac, root.thermalFrac)
        case 3: return root.gpu1Frac
        case 4: return root.gpu2Frac
        case 5: return root.thermalFrac
        case 6: return root.diskFrac
        case 7: return root.clamp01(Math.pow(root.numVal(netDown.value) / Math.max(2048, netSampler.dlPeak), 0.55))
        case 8: return root.clamp01(Math.pow(root.numVal(netUp.value) / Math.max(2048, netSampler.ulPeak), 0.55))
        case 9: return root.clamp01(root.numVal(customS1.value) / 100.0)
        case 10: return root.clamp01(root.numVal(customS2.value) / 100.0)
        case 11: return root.clamp01(root.numVal(customS3.value) / 100.0)
        case 12: return 1.0
        default: return root.cpuFrac
        }
    }

    // Visual-box alignment helpers (preserves visual top-left regardless of item scale)
    function wingVisX(slot, rawW, s, offXPct) {
        var visW = rawW * s
        var vx
        if (slot === 0) vx = hardwareHorizon.leftInnerEdge - visW
        else if (slot === 1) vx = hardwareHorizon.rightInnerEdge
        else if (slot === 2 || slot === 4) vx = root.leftMarginPx
        else vx = root.width - root.rightMarginPx - visW
        return vx - rawW * (1 - s) / 2 + root.width * (offXPct / 100.0)
    }

    function wingVisY(slot, rawH, s, offYPct) {
        var visH = rawH * s
        var vy
        if (slot === 0 || slot === 1) vy = root.reactorCenterY - visH / 2
        else if (slot === 2 || slot === 3) vy = 38
        else vy = root.height - 38 - visH
        return vy - rawH * (1 - s) / 2 + root.height * (offYPct / 100.0)
    }

    // Clock state
    property string hourText: ""
    property string minuteText: ""
    property string secondText: ""
    property string periodText: ""
    property string dateText: ""

    function refreshClock() {
        var now = new Date()
        var hour = now.getHours()
        root.hourText = root.clock24Hour ? pad2(hour) : String(hour % 12 || 12)
        root.minuteText = Qt.formatTime(now, "mm")
        root.secondText = Qt.formatTime(now, "ss")
        root.periodText = root.clock24Hour ? "24H" : (hour < 12 ? "AM" : "PM")
        root.dateText = Qt.formatDate(now, "dddd, d MMMM").toUpperCase()
        clockTimer.interval = root.showSeconds
                            ? (1000 - now.getMilliseconds() + 20)
                            : (60000 - now.getSeconds() * 1000 - now.getMilliseconds() + 40)
    }

    onClock24HourChanged: refreshClock()
    onShowSecondsChanged: refreshClock()

    Timer {
        id: clockTimer
        interval: 1000
        running: (root.showClock || root.showDate) && !root.pausedByWindow
        repeat: true
        onTriggered: root.refreshClock()
    }

    // Reusable wing progress bar
    component WingBar: Item {
        id: wbar
        property string tag: ""
        property string meta: ""
        property string rightText: ""
        property real ratio: 0
        property color barColor: root.accent

        width: parent.width
        height: 22

        Row {
            anchors.left: parent.left
            anchors.top: parent.top
            spacing: 7
            Text {
                text: wbar.tag
                color: root.textPrimary
                font.family: "monospace"
                font.pixelSize: 9
                font.weight: Font.Bold
                font.letterSpacing: 1
            }
            Text {
                text: wbar.meta
                color: root.textMuted
                font.family: "monospace"
                font.pixelSize: 9
                elide: Text.ElideRight
                width: Math.max(0, wbar.width - 145)
            }
        }

        Text {
            anchors.right: parent.right
            anchors.top: parent.top
            text: wbar.rightText
            color: root.accentSoft
            font.family: "monospace"
            font.pixelSize: 9
            font.weight: Font.Bold
        }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 2
            color: Qt.rgba(root.accent.r * 0.35, root.accent.g * 0.12, root.accent.b * 0.16, 0.45)

            Rectangle {
                height: parent.height
                width: Math.max(0, Math.min(1, wbar.ratio)) * parent.width
                color: wbar.barColor
                Behavior on width { enabled: root.motionActive && root.animBarEasing; NumberAnimation { duration: 480; easing.type: Easing.OutCubic } }
            }
        }
    }

    // Reusable concentric hardware ring arc
    component RingArc: Item {
        id: rarc
        property bool active: true
        property real ringRadius: 186
        property real strokeWidth: 3.5
        property real trackWidth: 2.5
        property int metricIndex: 0
        property color arcColor: root.accent
        property real trackAlpha: 0.30
        property real startAngle: -90
        property bool clockwise: true
        property bool spin: false
        property real arcCenter: 220

        anchors.fill: parent
        visible: rarc.active

        property real sweepVal: 24 + root.metricFraction(rarc.metricIndex) * 316
        Behavior on sweepVal { enabled: root.motionActive && root.animBarEasing; NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }

        onSpinChanged: if (!spin) rotation = 0

        NumberAnimation on rotation {
            from: 0
            to: rarc.clockwise ? 360 : -360
            duration: root.ringsSpinSpeedMs
            loops: Animation.Infinite
            running: rarc.active && rarc.spin && root.motionActive
        }

        Shape {
            anchors.fill: parent
            ShapePath {
                fillColor: "transparent"
                strokeColor: Qt.rgba(rarc.arcColor.r * 0.42, rarc.arcColor.g * 0.18, rarc.arcColor.b * 0.22, rarc.trackAlpha)
                strokeWidth: rarc.trackWidth
                PathAngleArc {
                    centerX: rarc.arcCenter; centerY: rarc.arcCenter
                    radiusX: rarc.ringRadius; radiusY: rarc.ringRadius
                    startAngle: 0; sweepAngle: 360
                }
            }
            ShapePath {
                fillColor: "transparent"
                strokeColor: rarc.arcColor
                strokeWidth: rarc.strokeWidth
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: rarc.arcCenter; centerY: rarc.arcCenter
                    radiusX: rarc.ringRadius; radiusY: rarc.ringRadius
                    startAngle: rarc.startAngle
                    sweepAngle: rarc.clockwise ? rarc.sweepVal : -rarc.sweepVal
                }
            }
        }
    }

    // Reusable live network channel row
    component NetChannelRow: Item {
        id: nch
        property string channelLabel: "NET ↓"
        property string rateText: "0 B/s"
        property color lineColor: root.accentSoft
        property real fillAlpha: 0.32
        property var history: []
        property real peakVal: 2048
        property bool showGraph: true
        property int paintTick: 0

        width: parent.width
        height: nch.showGraph ? 22 : 14

        onPaintTickChanged: if (nch.showGraph) waveCanvas.requestPaint()
        onShowGraphChanged: if (nch.showGraph) waveCanvas.requestPaint()
        onLineColorChanged: if (nch.showGraph) waveCanvas.requestPaint()

        Item {
            id: netMetaCol
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: nch.showGraph ? 118 : parent.width
            height: 14

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: nch.channelLabel
                color: nch.lineColor
                font.family: "monospace"
                font.pixelSize: 9
                font.weight: Font.Bold
                font.letterSpacing: 0.8
            }

            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: nch.rateText
                color: nch.showGraph ? root.textSecondary : nch.lineColor
                font.family: "monospace"
                font.pixelSize: 9
                font.weight: nch.showGraph ? Font.Normal : Font.Bold
            }
        }

        Item {
            visible: nch.showGraph
            anchors.left: netMetaCol.right
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: parent.height

            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: root.rgbaCss(nch.lineColor, 0.28) }
            Rectangle { y: Math.round(parent.height * 0.5); width: parent.width; height: 1; color: root.rgbaCss(nch.lineColor, 0.10) }

            Canvas {
                id: waveCanvas
                anchors.fill: parent
                renderTarget: Canvas.Image
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()

                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    var pts = nch.history
                    if (!pts || pts.length < 2 || width < 8 || height < 4) return

                    var n = pts.length
                    var pk = Math.max(2048, nch.peakVal)
                    var padTop = 2.5
                    var usableH = Math.max(2, height - padTop - 2)
                    var dx = (width - 2.5) / (n - 1)

                    function yAt(idx) {
                        var ratio = Math.max(0, Math.min(1, Number(pts[idx]) / pk))
                        var shaped = Math.pow(ratio, 0.55)
                        return (height - 1.5) - shaped * usableH
                    }

                    var grad = ctx.createLinearGradient(0, padTop, 0, height)
                    grad.addColorStop(0.0, root.rgbaCss(nch.lineColor, nch.fillAlpha))
                    grad.addColorStop(1.0, root.rgbaCss(nch.lineColor, 0.0))

                    ctx.beginPath()
                    ctx.moveTo(0, height - 1)
                    for (var i = 0; i < n; i++) ctx.lineTo(i * dx, yAt(i))
                    ctx.lineTo((n - 1) * dx, height - 1)
                    ctx.closePath()
                    ctx.fillStyle = grad
                    ctx.fill()

                    ctx.beginPath()
                    for (var j = 0; j < n; j++) {
                        var px = j * dx
                        var py = yAt(j)
                        if (j === 0) ctx.moveTo(px, py)
                        else ctx.lineTo(px, py)
                    }
                    ctx.strokeStyle = root.rgbaCss(nch.lineColor, 0.28)
                    ctx.lineWidth = 3.0
                    ctx.lineJoin = "round"
                    ctx.lineCap = "round"
                    ctx.stroke()

                    ctx.strokeStyle = nch.lineColor
                    ctx.lineWidth = 1.5
                    ctx.stroke()

                    var lastX = (n - 1) * dx
                    var lastY = yAt(n - 1)
                    ctx.beginPath()
                    ctx.arc(lastX, lastY, 1.9, 0, Math.PI * 2)
                    ctx.fillStyle = "#ffffff"
                    ctx.fill()
                }
            }
        }
    }

    Item {
        id: netSampler
        property int sampleCount: 36
        property var dlHistory: { var a = []; for (var i = 0; i < 36; i++) a.push(0); return a }
        property var ulHistory: { var a = []; for (var j = 0; j < 36; j++) a.push(0); return a }
        property real dlPeak: 2048
        property real ulPeak: 2048
        property int tick: 0

        function pushSample() {
            var d = Math.max(0, root.numVal(netDown.value))
            var u = Math.max(0, root.numVal(netUp.value))

            var nextDl = dlHistory.slice(1)
            nextDl.push(d)
            var maxD = 2048
            for (var i = 0; i < nextDl.length; i++) if (nextDl[i] > maxD) maxD = nextDl[i]
            dlPeak = Math.max(maxD, dlPeak * 0.92, 2048)
            dlHistory = nextDl

            var nextUl = ulHistory.slice(1)
            nextUl.push(u)
            var maxU = 2048
            for (var j = 0; j < nextUl.length; j++) if (nextUl[j] > maxU) maxU = nextUl[j]
            ulPeak = Math.max(maxU, ulPeak * 0.92, 2048)
            ulHistory = nextUl

            tick += 1
        }

        Timer {
            interval: root.sensorIntervalMs
            running: root.sensorsActive && (root.showNetwork && root.showNetGraph || root.ringUsesMetric(7) || root.ringUsesMetric(8)) && root.animNetGraph && root.motionActive
            repeat: true
            onTriggered: netSampler.pushSample()
        }
    }

    // =========================================================================
    // LIVE HARDWARE SENSORS
    // =========================================================================
    readonly property bool needCpuOverall: root.sensorsActive && (root.showCpu || root.ringUsesMetric(0) || root.showQuickSummary || root.animLogoPulse || root.animAuraPulse || root.showAurora)
    readonly property bool needCpuCores: root.sensorsActive && root.showCpuCores
    readonly property bool needTemps: root.sensorsActive && (root.showCpu || root.showTemps || root.ringUsesMetric(2) || root.ringUsesMetric(5) || root.showQuickSummary)
    readonly property bool needRam: root.sensorsActive && (root.showRam || root.ringUsesMetric(1) || root.showQuickSummary)
    readonly property bool needGpu1: root.sensorsActive && (root.showGpu1 || root.ringUsesMetric(2) || root.ringUsesMetric(3) || root.showTemps)
    readonly property bool needGpu2: root.sensorsActive && (root.showGpu2 || root.ringUsesMetric(2) || root.ringUsesMetric(4) || root.showTemps)
    readonly property bool needDisk: root.sensorsActive && (root.showDisk || root.ringUsesMetric(6))
    readonly property bool needNetDown: root.sensorsActive && (root.showNetwork || root.ringUsesMetric(7))
    readonly property bool needNetUp: root.sensorsActive && (root.showNetwork || root.ringUsesMetric(8))

    Sensors.Sensor { id: cpuUsage; sensorId: "cpu/all/usage"; enabled: root.needCpuOverall; updateRateLimit: root.sensorIntervalMs }
    Sensors.Sensor { id: cpuFreq; sensorId: "cpu/all/averageFrequency"; enabled: root.sensorsActive && root.showCpu; updateRateLimit: root.sensorIntervalMs }
    Sensors.Sensor { id: cpuCores; sensorId: "cpu/all/coreCount"; enabled: root.sensorsActive && (root.showCpu || root.showCpuCores); updateRateLimit: 60000 }
    Sensors.Sensor { id: cpuTemp; sensorId: "cpu/all/averageTemperature"; enabled: root.needTemps; updateRateLimit: root.sensorIntervalMs }
    Sensors.Sensor { id: cpuPeakTemp; sensorId: "cpu/all/maximumTemperature"; enabled: root.sensorsActive && root.showTemps; updateRateLimit: root.sensorIntervalMs }

    Sensors.Sensor { id: ramUsed; sensorId: "memory/physical/used"; enabled: root.sensorsActive && root.showRam; updateRateLimit: root.sensorIntervalMs }
    Sensors.Sensor { id: ramTotal; sensorId: "memory/physical/total"; enabled: root.sensorsActive && root.showRam; updateRateLimit: 60000 }
    Sensors.Sensor { id: ramPercent; sensorId: "memory/physical/usedPercent"; enabled: root.needRam; updateRateLimit: root.sensorIntervalMs }

    Sensors.Sensor { id: gpu1Name; sensorId: "gpu/gpu0/name"; enabled: root.needGpu1; updateRateLimit: 60000 }
    Sensors.Sensor { id: gpu1Usage; sensorId: "gpu/gpu0/usage"; enabled: root.needGpu1; updateRateLimit: root.sensorIntervalMs }
    Sensors.Sensor { id: gpu1Temp; sensorId: "gpu/gpu0/temperature"; enabled: root.needGpu1; updateRateLimit: root.sensorIntervalMs }

    Sensors.Sensor { id: gpu2Name; sensorId: "gpu/gpu1/name"; enabled: root.needGpu2; updateRateLimit: 60000 }
    Sensors.Sensor { id: gpu2Usage; sensorId: "gpu/gpu1/usage"; enabled: root.needGpu2; updateRateLimit: root.sensorIntervalMs }
    Sensors.Sensor { id: gpu2Temp; sensorId: "gpu/gpu1/temperature"; enabled: root.needGpu2; updateRateLimit: root.sensorIntervalMs }
    Sensors.Sensor { id: gpu2Freq; sensorId: "gpu/gpu1/coreFrequency"; enabled: root.sensorsActive && root.showGpu2; updateRateLimit: root.sensorIntervalMs }

    Sensors.Sensor { id: diskUsed; sensorId: "disk/all/used"; enabled: root.sensorsActive && root.showDisk; updateRateLimit: 10000 }
    Sensors.Sensor { id: diskTotal; sensorId: "disk/all/total"; enabled: root.sensorsActive && root.showDisk; updateRateLimit: 60000 }
    Sensors.Sensor { id: diskPercent; sensorId: "disk/all/usedPercent"; enabled: root.needDisk; updateRateLimit: 10000 }

    Sensors.Sensor { id: netDown; sensorId: "network/all/download"; enabled: root.needNetDown; updateRateLimit: root.sensorIntervalMs }
    Sensors.Sensor { id: netUp; sensorId: "network/all/upload"; enabled: root.needNetUp; updateRateLimit: root.sensorIntervalMs }

    Sensors.Sensor { id: osName; sensorId: "os/system/prettyName"; enabled: root.sensorsActive && root.showOsInfo; updateRateLimit: 60000 }
    Sensors.Sensor { id: kernelName; sensorId: "os/kernel/prettyName"; enabled: root.sensorsActive && root.showOsInfo; updateRateLimit: 60000 }
    Sensors.Sensor { id: plasmaVer; sensorId: "os/plasma/plasmaVersion"; enabled: root.sensorsActive && root.showOsInfo; updateRateLimit: 60000 }
    Sensors.Sensor { id: uptimeSec; sensorId: "os/system/uptime"; enabled: root.sensorsActive && root.showQuickSummary; updateRateLimit: 10000 }

    Sensors.Sensor { id: customS1; sensorId: (root.custom1Enabled || root.ringUsesMetric(9)) ? root.custom1SensorId : ""; enabled: root.sensorsActive && (root.custom1Enabled || root.ringUsesMetric(9)) && root.custom1SensorId.length > 0; updateRateLimit: root.sensorIntervalMs }
    Sensors.Sensor { id: customS2; sensorId: (root.custom2Enabled || root.ringUsesMetric(10)) ? root.custom2SensorId : ""; enabled: root.sensorsActive && (root.custom2Enabled || root.ringUsesMetric(10)) && root.custom2SensorId.length > 0; updateRateLimit: root.sensorIntervalMs }
    Sensors.Sensor { id: customS3; sensorId: (root.custom3Enabled || root.ringUsesMetric(11)) ? root.custom3SensorId : ""; enabled: root.sensorsActive && (root.custom3Enabled || root.ringUsesMetric(11)) && root.custom3SensorId.length > 0; updateRateLimit: root.sensorIntervalMs }

    readonly property real cpuFrac: clamp01(numVal(cpuUsage.value) / 100.0)
    readonly property real ramFrac: clamp01(numVal(ramPercent.value) / 100.0)
    readonly property real gpu1Frac: clamp01(numVal(gpu1Usage.value) / 100.0)
    readonly property real gpu2Frac: clamp01(numVal(gpu2Usage.value) / 100.0)
    readonly property real diskFrac: clamp01(numVal(diskPercent.value) / 100.0)
    readonly property real thermalFrac: clamp01((numVal(cpuTemp.value) - 35.0) / 60.0)
    readonly property int effectiveCoreCount: root.cpuCoreBarsCount === 0
        ? Math.max(1, Math.min(16, cpuCores.value ? Math.round(root.numVal(cpuCores.value)) : 8))
        : Math.max(1, Math.min(16, root.cpuCoreBarsCount))

    // =========================================================================
    // LAYER 0: OBSIDIAN BASE + TILTED AURORA + GRID + SPARKS + SCANLINE
    // =========================================================================
    Rectangle {
        anchors.fill: parent
        color: root.bgBase
    }

    Rectangle {
        visible: root.showAurora
        width: root.width * 0.58
        height: root.height * 0.96
        x: root.width * 0.19
        y: root.height * 0.02
        rotation: -18
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.panelWashTop }
            GradientStop { position: 0.48; color: root.panelWashMid }
            GradientStop { position: 1.0; color: "#00050305" }
        }
    }

    Rectangle {
        id: auroraWash
        visible: root.showAurora
        width: root.width * 0.44
        height: root.height * 0.84
        x: root.width * 0.10
        y: root.height * 0.08
        rotation: -18
        property real baseOpacity: 0.48 + (root.animAuroraPulse ? root.cpuFrac * 0.34 : 0.1)
        property real pulseMul: 1.0
        opacity: baseOpacity * pulseMul
        Behavior on baseOpacity { enabled: root.motionActive && root.animAuroraPulse; NumberAnimation { duration: 700 } }

        gradient: Gradient {
            GradientStop { position: 0.0; color: root.auroraGlow }
            GradientStop { position: 0.55; color: Qt.rgba(root.accent.r * 0.18, root.accent.g * 0.03, root.accent.b * 0.06, 0.14) }
            GradientStop { position: 1.0; color: "#00050305" }
        }

        SequentialAnimation on pulseMul {
            loops: Animation.Infinite
            running: root.motionActive && root.showAurora && root.animAuroraPulse
            NumberAnimation { to: 1.25; duration: root.auroraSpeedMs; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0.78; duration: root.auroraSpeedMs; easing.type: Easing.InOutSine }
            onRunningChanged: if (!running) auroraWash.pulseMul = 1.0
        }
    }

    Canvas {
        id: gridCanvas
        anchors.fill: parent
        visible: root.showGrid
        renderTarget: Canvas.Image

        property color lineColor: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.075)
        property color crossColor: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.26)

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onLineColorChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = lineColor
            ctx.lineWidth = 1
            ctx.beginPath()
            for (var x = 0; x < width; x += 48) { ctx.moveTo(x + 0.5, 0); ctx.lineTo(x + 0.5, height) }
            for (var y = 0; y < height; y += 48) { ctx.moveTo(0, y + 0.5); ctx.lineTo(width, y + 0.5) }
            ctx.stroke()

            ctx.strokeStyle = crossColor
            ctx.beginPath()
            for (var cx = 192; cx < width; cx += 192) {
                for (var cy = 192; cy < height; cy += 192) {
                    ctx.moveTo(cx - 4, cy + 0.5); ctx.lineTo(cx + 5, cy + 0.5)
                    ctx.moveTo(cx + 0.5, cy - 4); ctx.lineTo(cx + 0.5, cy + 5)
                }
            }
            ctx.stroke()
        }
    }

    Repeater {
        model: (root.showParticles && root.motionActive) ? root.particleCount : 0
        Rectangle {
            required property int index
            property real baseX: root.width * (((index * 67 + 19) % 97) / 97)
            property real life: 0
            width: index % 3 === 0 ? 3 : 2
            height: width
            color: index % 4 === 0 ? "#ffffff" : (index % 2 === 0 ? root.accent : root.accentSoft)
            x: baseX + Math.sin(life * 6.28 + index) * 14
            y: root.height + 10 - life * (root.height + 20)
            opacity: Math.sin(Math.PI * life) * 0.36 * root.hudAlpha

            SequentialAnimation on life {
                loops: Animation.Infinite
                running: root.motionActive && root.showParticles
                PauseAnimation { duration: index * 850 }
                NumberAnimation { from: 0; to: 1; duration: root.particleSpeedMs + (index % 4) * 2000 }
            }
        }
    }

    Item {
        visible: root.showScanline && root.motionActive
        anchors.fill: parent
        clip: true

        Rectangle {
            width: parent.width
            height: 60
            y: -60
            gradient: Gradient {
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.96; color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.08) }
                GradientStop { position: 1.0; color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.28) }
            }

            SequentialAnimation on y {
                loops: Animation.Infinite
                running: root.showScanline && root.motionActive
                NumberAnimation { from: -60; to: root.height + 60; duration: root.scanlineSpeedMs; easing.type: Easing.Linear }
                PauseAnimation { duration: 4000 }
            }
        }
    }

    // =========================================================================
    // HARDWARE HORIZON AXIS & MODULAR POSITIONABLE WINGS
    // =========================================================================
    readonly property bool leftWingHasContent: root.showCpu || root.showCpuCores || root.showTemps || root.custom1Enabled || root.custom2Enabled || root.custom3Enabled
    readonly property bool rightWingHasContent: root.showRam || root.showGpu1 || root.showGpu2 || root.showDisk || root.showNetwork

    Item {
        id: hardwareHorizon
        visible: !root.compact
        anchors.fill: parent
        opacity: root.hudAlpha

        readonly property real leftInnerEdge: root.anyCenterVisible ? (reactor.x - 20) : (root.reactorCenterX - 40)
        readonly property real autoLeftStart: Math.max(Math.min(root.leftMarginPx, Math.max(40, leftInnerEdge - 210)), leftInnerEdge - 360)
        readonly property real autoLeftWidth: Math.max(195, leftInnerEdge - autoLeftStart)

        readonly property real rightInnerEdge: root.anyCenterVisible ? (reactor.x + reactor.width + 20) : (root.reactorCenterX + 40)
        readonly property real autoRightEnd: Math.min(root.width - root.rightMarginPx, rightInnerEdge + 380)
        readonly property real autoRightWidth: Math.max(210, autoRightEnd - rightInnerEdge)

        readonly property real w1RawWidth: root.wing1WidthPx > 0 ? root.wing1WidthPx : (root.wing1Slot === 0 ? autoLeftWidth : (root.wing1Slot === 1 ? autoRightWidth : 300))
        readonly property real w2RawWidth: root.wing2WidthPx > 0 ? root.wing2WidthPx : (root.wing2Slot === 1 ? autoRightWidth : (root.wing2Slot === 0 ? autoLeftWidth : 300))

        readonly property bool hasSlot0Content: (root.wing1Slot === 0 && root.leftWingHasContent) || (root.wing2Slot === 0 && root.rightWingHasContent)
        readonly property bool hasSlot1Content: (root.wing1Slot === 1 && root.leftWingHasContent) || (root.wing2Slot === 1 && root.rightWingHasContent)
        readonly property real slot0OuterX: root.wing1Slot === 0
            ? (leftWing.x + leftWing.width * (1 - root.wing1Scale) / 2)
            : (rightWing.x + rightWing.width * (1 - root.wing2Scale) / 2)
        readonly property real slot1OuterX: root.wing2Slot === 1
            ? (rightWing.x + rightWing.width * (1 + root.wing2Scale) / 2)
            : (leftWing.x + leftWing.width * (1 + root.wing1Scale) / 2)

        // Dynamic structural horizon lines aligned to whatever occupies Horizon Left/Right
        Rectangle {
            visible: root.showHorizonLines && hardwareHorizon.hasSlot0Content
            x: Math.max(16, hardwareHorizon.slot0OuterX - 16)
            y: root.reactorCenterY
            width: Math.max(0, hardwareHorizon.leftInnerEdge - x + 2)
            height: 1
            color: root.horizonLine
        }
        Rectangle {
            visible: root.showHorizonLines && hardwareHorizon.hasSlot1Content
            x: hardwareHorizon.rightInnerEdge - 2
            y: root.reactorCenterY
            width: Math.max(0, hardwareHorizon.slot1OuterX + 16 - x)
            height: 1
            color: root.horizonLine
        }
        Rectangle { visible: root.showHorizonLines && hardwareHorizon.hasSlot0Content; x: Math.max(16, hardwareHorizon.slot0OuterX - 16); y: root.reactorCenterY - 8; width: 2; height: 17; color: root.accent; opacity: 0.7 }
        Rectangle { visible: root.showHorizonLines && hardwareHorizon.hasSlot1Content; x: hardwareHorizon.slot1OuterX + 14; y: root.reactorCenterY - 8; width: 2; height: 17; color: root.accent; opacity: 0.7 }

        // WING 1: CPU Summary + Variable Core Equalizer + Temps + Custom Sensors
        Column {
            id: leftWing
            visible: root.leftWingHasContent
            width: hardwareHorizon.w1RawWidth
            scale: root.wing1Scale
            x: root.wingVisX(root.wing1Slot, width, scale, root.wing1OffsetX)
            y: root.wingVisY(root.wing1Slot, height, scale, root.wing1OffsetY)
            spacing: 12

            Item {
                visible: root.showCpu
                width: parent.width
                height: 14

                Text {
                    anchors.left: parent.left
                    text: "CPU // " + (cpuCores.value ? Math.round(root.numVal(cpuCores.value)) : root.effectiveCoreCount)
                        + (leftWing.width < 260 ? "C" : " CORES")
                        + (cpuFreq.value ? (" · " + (root.numVal(cpuFreq.value) / 1000).toFixed(2) + "GHz") : "")
                    color: root.textSecondary
                    font.family: "monospace"
                    font.pixelSize: 9
                    font.letterSpacing: leftWing.width < 260 ? 0.6 : 1.1
                }
                Text {
                    anchors.right: parent.right
                    text: Math.round(root.numVal(cpuUsage.value)) + "%"
                        + (root.numVal(cpuTemp.value) > 0 ? (" · " + Math.round(root.numVal(cpuTemp.value)) + "°C") : "")
                    color: root.accentSoft
                    font.family: "monospace"
                    font.pixelSize: 9
                    font.weight: Font.Bold
                }
            }

            Column {
                id: cpuCoresCol
                visible: root.showCpuCores
                width: parent.width
                spacing: 4

                readonly property int barColW: root.effectiveCoreCount > 10 ? 11 : 14
                readonly property int barInnerW: root.effectiveCoreCount > 10 ? 5 : 6
                readonly property int barGap: Math.max(3, Math.floor((leftWing.width - (root.effectiveCoreCount * barColW + 4)) / Math.max(1, root.effectiveCoreCount - 1)))

                Row {
                    id: coreBarsRow
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: 48
                    spacing: cpuCoresCol.barGap

                    Repeater {
                        model: root.effectiveCoreCount
                        Item {
                            id: coreDel
                            required property int index
                            width: cpuCoresCol.barColW
                            height: 48

                            Sensors.Sensor {
                                id: coreSensor
                                sensorId: "cpu/cpu" + coreDel.index + "/usage"
                                enabled: root.needCpuCores
                                updateRateLimit: root.sensorIntervalMs
                            }

                            property real coreFrac: root.clamp01(root.numVal(coreSensor.value) / 100.0)

                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                width: cpuCoresCol.barInnerW
                                height: 46
                                color: Qt.rgba(root.accent.r * 0.3, root.accent.g * 0.1, root.accent.b * 0.15, 0.25)
                            }

                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                width: cpuCoresCol.barInnerW
                                height: 4 + coreDel.coreFrac * 42
                                color: coreDel.coreFrac > 0.78 ? "#ffffff" : (coreDel.coreFrac > 0.48 ? root.accentSoft : root.accent)
                                Behavior on height { enabled: root.motionActive && root.animBarEasing; NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }

                                Rectangle { anchors.top: parent.top; width: parent.width; height: 2; color: "#ffffff"; opacity: 0.75 }
                            }
                        }
                    }
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: cpuCoresCol.barGap
                    Repeater {
                        model: root.effectiveCoreCount
                        Text {
                            required property int index
                            width: cpuCoresCol.barColW
                            horizontalAlignment: Text.AlignHCenter
                            text: "C" + index
                            color: root.textMuted
                            font.family: "monospace"
                            font.pixelSize: root.effectiveCoreCount > 12 ? 7 : 8
                        }
                    }
                }
            }

            Item {
                visible: root.showTemps
                width: parent.width
                height: 16

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "TEMP"
                    color: root.textPrimary
                    font.family: "monospace"
                    font.pixelSize: 9
                    font.weight: Font.Bold
                    font.letterSpacing: 1
                }

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(0, parent.width - 34)
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                    text: "CPU " + Math.round(root.numVal(cpuTemp.value)) + "°C"
                        + (root.numVal(cpuPeakTemp.value) > 0 ? (" · PK " + Math.round(root.numVal(cpuPeakTemp.value)) + "°C") : "")
                        + (root.numVal(gpu1Temp.value) > 0 ? (" · G1 " + Math.round(root.numVal(gpu1Temp.value)) + "°C") : "")
                        + (root.numVal(gpu2Temp.value) > 0 ? (" · G2 " + Math.round(root.numVal(gpu2Temp.value)) + "°C") : "")
                    color: root.accentRose
                    font.family: "monospace"
                    font.pixelSize: 9
                }
            }

            Column {
                visible: root.custom1Enabled || root.custom2Enabled || root.custom3Enabled
                width: parent.width
                spacing: 6

                Item {
                    visible: root.custom1Enabled && root.custom1SensorId.length > 0
                    width: parent.width; height: 14
                    Text { anchors.left: parent.left; text: root.custom1Label; color: root.textPrimary; font.family: "monospace"; font.pixelSize: 9; font.weight: Font.Bold }
                    Text { anchors.right: parent.right; text: customS1.formattedValue || "--"; color: root.accentSoft; font.family: "monospace"; font.pixelSize: 9 }
                }
                Item {
                    visible: root.custom2Enabled && root.custom2SensorId.length > 0
                    width: parent.width; height: 14
                    Text { anchors.left: parent.left; text: root.custom2Label; color: root.textPrimary; font.family: "monospace"; font.pixelSize: 9; font.weight: Font.Bold }
                    Text { anchors.right: parent.right; text: customS2.formattedValue || "--"; color: root.accentSoft; font.family: "monospace"; font.pixelSize: 9 }
                }
                Item {
                    visible: root.custom3Enabled && root.custom3SensorId.length > 0
                    width: parent.width; height: 14
                    Text { anchors.left: parent.left; text: root.custom3Label; color: root.textPrimary; font.family: "monospace"; font.pixelSize: 9; font.weight: Font.Bold }
                    Text { anchors.right: parent.right; text: customS3.formattedValue || "--"; color: root.accentSoft; font.family: "monospace"; font.pixelSize: 9 }
                }
            }
        }

        // WING 2: RAM + Dual GPU + Disk + Network Waveforms
        Column {
            id: rightWing
            visible: root.rightWingHasContent
            width: hardwareHorizon.w2RawWidth
            scale: root.wing2Scale
            x: root.wingVisX(root.wing2Slot, width, scale, root.wing2OffsetX)
            y: root.wingVisY(root.wing2Slot, height, scale, root.wing2OffsetY)
            spacing: 10

            WingBar {
                visible: root.showRam
                tag: "RAM"
                meta: (ramUsed.value && ramTotal.value)
                    ? (root.formatBytes(ramUsed.value) + "/" + root.formatBytes(ramTotal.value)) : ""
                rightText: Math.round(root.numVal(ramPercent.value)) + "%"
                ratio: root.ramFrac
                barColor: root.accentSoft
            }

            WingBar {
                visible: root.showGpu1 && (gpu1Name.value !== undefined && String(gpu1Name.value).length > 0)
                tag: "GPU1"
                meta: root.gpuTitle(gpu1Name.value, "Primary GPU")
                rightText: Math.round(root.numVal(gpu1Usage.value)) + "%"
                         + (root.numVal(gpu1Temp.value) > 0 ? (" · " + Math.round(root.numVal(gpu1Temp.value)) + "°C") : "")
                ratio: root.gpu1Frac
                barColor: root.accent
            }

            WingBar {
                visible: root.showGpu2 && (gpu2Name.value !== undefined && String(gpu2Name.value).length > 0)
                tag: "GPU2"
                meta: root.gpuTitle(gpu2Name.value, "Integrated GPU")
                rightText: Math.round(root.numVal(gpu2Usage.value)) + "%"
                         + (root.numVal(gpu2Temp.value) > 0 ? (" · " + Math.round(root.numVal(gpu2Temp.value)) + "°C")
                           : (root.numVal(gpu2Freq.value) > 0 ? (" · " + Math.round(root.numVal(gpu2Freq.value)) + "MHz") : ""))
                ratio: root.gpu2Frac
                barColor: root.accentRose
            }

            WingBar {
                visible: root.showDisk
                tag: "DISK"
                meta: (diskUsed.value && diskTotal.value)
                    ? (root.formatBytes(diskUsed.value) + "/" + root.formatBytes(diskTotal.value)) : ""
                rightText: Math.round(root.numVal(diskPercent.value)) + "%"
                ratio: root.diskFrac
                barColor: root.accent
            }

            Column {
                visible: root.showNetwork
                width: parent.width
                spacing: 6

                NetChannelRow {
                    channelLabel: "NET ↓"
                    rateText: root.formatRate(netDown.value)
                    lineColor: root.accentSoft
                    fillAlpha: 0.34
                    history: netSampler.dlHistory
                    peakVal: netSampler.dlPeak
                    showGraph: root.showNetGraph
                    paintTick: netSampler.tick
                }

                NetChannelRow {
                    channelLabel: "NET ↑"
                    rateText: root.formatRate(netUp.value)
                    lineColor: root.accentRose
                    fillAlpha: 0.24
                    history: netSampler.ulHistory
                    peakVal: netSampler.ulPeak
                    showGraph: root.showNetGraph
                    paintTick: netSampler.tick
                }
            }
        }
    }

    // =========================================================================
    // CENTRAL HARDWARE REACTOR: LOGO BACKDROP DISC, RINGS, DIAL & EMBLEM
    // =========================================================================
    Item {
        id: reactor
        visible: root.anyCenterVisible
        width: root.reactorBaseSize
        height: root.reactorBaseSize
        x: root.reactorCenterX - width / 2
        y: root.reactorCenterY - height / 2
        opacity: root.hudAlpha

        readonly property real half: width / 2
        readonly property real scaleFactor: width / 440.0
        readonly property real ringScaleFactor: scaleFactor * root.ringsScale

        // Independently customizable circular backdrop disc behind center logo
        Rectangle {
            id: coreAuraRect
            visible: root.showCoreAura
            anchors.centerIn: parent
            width: 240 * reactor.scaleFactor * root.coreAuraSizeScale
            height: 240 * reactor.scaleFactor * root.coreAuraSizeScale
            radius: width / 2
            color: root.coreAuraUseAccent ? root.accent : root.coreAuraColor
            property real breath: 0.11
            opacity: Math.min(1.0, (breath + (root.animAuraPulse ? root.cpuFrac * 0.14 : 0)) * root.coreAuraOpacityScale)
            Behavior on opacity { enabled: root.motionActive && root.animAuraPulse; NumberAnimation { duration: 400 } }

            SequentialAnimation on breath {
                loops: Animation.Infinite
                running: root.motionActive && root.animAuraPulse && root.showCoreAura
                NumberAnimation { to: 0.19; duration: 2600; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0.08; duration: 2600; easing.type: Easing.InOutSine }
                onRunningChanged: if (!running) coreAuraRect.breath = 0.11
            }
        }

        // Outer 72-tick degree dial
        Item {
            id: tickDial
            visible: root.showTickDial
            anchors.fill: parent
            NumberAnimation on rotation {
                from: 0; to: 360
                duration: root.dialSpeedMs
                loops: Animation.Infinite
                running: root.motionActive && root.showTickDial && root.animTickDial
            }

            Repeater {
                model: 72
                Rectangle {
                    required property int index
                    property real dialR: Math.min(reactor.half - 4, 216 * reactor.ringScaleFactor)
                    x: reactor.half - (index % 6 === 0 ? 1 : 0.5)
                    y: reactor.half - dialR
                    width: index % 6 === 0 ? 2 : 1
                    height: (index % 6 === 0 ? 11 : 5) * reactor.ringScaleFactor
                    color: index % 6 === 0 ? root.accent : root.accentDim
                    opacity: index % 6 === 0 ? 0.9 : 0.45
                    transform: Rotation {
                        origin.x: index % 6 === 0 ? 1 : 0.5
                        origin.y: dialR
                        angle: index * 5
                    }
                }
            }
        }

        // Orbiting radar sweep beacon
        Item {
            visible: root.animRadarBeacon && root.motionActive
            anchors.fill: parent
            NumberAnimation on rotation {
                from: 0; to: 360
                duration: root.radarSpeedMs
                loops: Animation.Infinite
                running: root.motionActive && root.animRadarBeacon
            }

            Rectangle {
                x: reactor.half - 3
                y: Math.max(1, reactor.half - 218 * reactor.ringScaleFactor)
                width: 6; height: 6; radius: 3
                color: "#ffffff"
                opacity: 0.85
            }
        }

        // 3 Independently Customizable Orbital Rings
        RingArc {
            active: root.showCpuRing
            arcCenter: reactor.half
            ringRadius: 186 * reactor.ringScaleFactor
            strokeWidth: root.ring1Thickness
            trackWidth: Math.max(1.5, root.ring1Thickness - 0.5)
            trackAlpha: 0.32
            metricIndex: root.ring1Metric
            arcColor: root.ring1UseCustomColor ? root.ring1Color : root.accent
            startAngle: -90
            clockwise: true
            spin: root.ring1Spin
        }

        RingArc {
            active: root.showRamRing
            arcCenter: reactor.half
            ringRadius: 168 * reactor.ringScaleFactor
            strokeWidth: root.ring2Thickness
            trackWidth: Math.max(1.2, root.ring2Thickness - 0.5)
            trackAlpha: 0.28
            metricIndex: root.ring2Metric
            arcColor: root.ring2UseCustomColor ? root.ring2Color : root.accentSoft
            startAngle: 90
            clockwise: false
            spin: root.ring2Spin
        }

        RingArc {
            active: root.showGpuRing
            arcCenter: reactor.half
            ringRadius: 152 * reactor.ringScaleFactor
            strokeWidth: root.ring3Thickness
            trackWidth: Math.max(1.0, root.ring3Thickness - 0.5)
            trackAlpha: 0.24
            metricIndex: root.ring3Metric
            arcColor: root.ring3UseCustomColor ? root.ring3Color : root.accentRose
            startAngle: -45
            clockwise: true
            spin: root.ring3Spin
        }

        // Center Emblem (Built-in or Custom User Image)
        Image {
            id: centerLogo
            visible: root.logoStyle !== 2
            x: (reactor.width - width) / 2 + root.logoOffsetX * reactor.scaleFactor
            y: (reactor.height - height) / 2 + root.logoOffsetY * reactor.scaleFactor
            width: (root.logoStyle === 1 ? 186 : 204) * reactor.scaleFactor * root.logoScale
            height: (root.logoStyle === 1 ? 186 : 204) * reactor.scaleFactor * root.logoScale
            opacity: root.logoOpacity
            source: {
                var p = root.customLogoPath.trim()
                if (root.logoStyle === 3 && p.length > 0) {
                    if (p.indexOf("://") !== -1 || p.indexOf("../") === 0) return p
                    if (p.charAt(0) === "/") return "file://" + p
                    return p
                }
                return root.logoStyle === 1
                    ? "../assets/m-logo-crimson.png"
                    : "../assets/m-logo-kde-crimson.png"
            }
            fillMode: Image.PreserveAspectFit
            mipmap: true
            smooth: true
            scale: (root.animLogoPulse && root.motionActive) ? (0.98 + root.cpuFrac * 0.04) : 1.0
            Behavior on scale { enabled: root.motionActive && root.animLogoPulse; NumberAnimation { duration: 480; easing.type: Easing.OutCubic } }
        }
    }

    // =========================================================================
    // POSITIONABLE CLOCK, DATE, SUMMARY & OS INFO
    // =========================================================================
    readonly property bool hasTimeRow: root.showClock || root.showDate || root.showQuickSummary
    Column {
        id: bottomInfo
        visible: root.hasTimeRow || root.showOsInfo || root.customText.length > 0
        scale: root.clockScale
        x: {
            var visW = width * scale
            var vx
            if (root.clockSlot === 2 || root.clockSlot === 4) vx = root.leftMarginPx
            else if (root.clockSlot === 3 || root.clockSlot === 5) vx = root.width - root.rightMarginPx - visW
            else if (root.clockSlot === 6) vx = (root.width - visW) / 2
            else vx = root.reactorCenterX - visW / 2
            return vx - width * (1 - scale) / 2 + root.width * (root.clockOffsetX / 100.0)
        }
        y: {
            var visH = height * scale
            var vy
            if (root.clockSlot === 1) vy = Math.max(24, reactor.y - visH - 22)
            else if (root.clockSlot === 2 || root.clockSlot === 3) vy = 36
            else if (root.clockSlot === 4 || root.clockSlot === 5 || root.clockSlot === 6) vy = root.height - 36 - visH
            else vy = root.anyCenterVisible ? (reactor.y + reactor.height + (root.compact ? 16 : 24)) : (root.height - visH) / 2
            return vy - height * (1 - scale) / 2 + root.height * (root.clockOffsetY / 100.0)
        }
        spacing: 8
        opacity: root.hudAlpha

        Row {
            visible: root.hasTimeRow
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 12

            Row {
                visible: root.showClock
                spacing: 2
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    text: root.hourText
                    color: root.textPrimary
                    font.family: "monospace"
                    font.pixelSize: (root.compact ? 26 : 36) * root.uiScale
                    font.weight: Font.Light
                }
                Text {
                    id: clockColon
                    text: ":"
                    color: root.accent
                    font.family: "monospace"
                    font.pixelSize: (root.compact ? 26 : 36) * root.uiScale
                    font.weight: Font.Light

                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        running: root.motionActive && root.showClock && root.animColonBlink
                        NumberAnimation { to: 0.3; duration: 900; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 1.0; duration: 900; easing.type: Easing.InOutSine }
                        onRunningChanged: if (!running) clockColon.opacity = 1
                    }
                }
                Text {
                    text: root.minuteText
                    color: root.textPrimary
                    font.family: "monospace"
                    font.pixelSize: (root.compact ? 26 : 36) * root.uiScale
                    font.weight: Font.Light
                }
                Column {
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 5
                    leftPadding: 4
                    spacing: 1
                    Text {
                        visible: root.showSeconds
                        text: ":" + root.secondText
                        color: root.accentSoft
                        font.family: "monospace"
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }
                    Text {
                        text: root.periodText
                        color: root.accentSoft
                        font.family: "monospace"
                        font.pixelSize: (root.compact ? 10 : 12) * root.uiScale
                        font.weight: Font.Bold
                    }
                }
            }

            Rectangle {
                visible: root.showClock && (root.showDate || root.showQuickSummary)
                width: 1
                height: 22
                anchors.verticalCenter: parent.verticalCenter
                color: root.horizonLine
            }

            Column {
                visible: root.showDate || root.showQuickSummary
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Text {
                    visible: root.showDate
                    text: root.dateText
                    color: root.textSecondary
                    font.family: "monospace"
                    font.pixelSize: root.compact ? 10 : 11
                    font.letterSpacing: 1.4
                }
                Text {
                    visible: root.showQuickSummary
                    text: "CPU " + Math.round(root.numVal(cpuUsage.value)) + "%   ·   RAM "
                        + Math.round(root.numVal(ramPercent.value)) + "%   ·   "
                        + (root.numVal(cpuTemp.value) > 0 ? Math.round(root.numVal(cpuTemp.value)) + "°C   ·   " : "")
                        + "UP " + root.formatUptime(uptimeSec.value)
                    color: root.textMuted
                    font.family: "monospace"
                    font.pixelSize: 10
                    font.letterSpacing: 0.9
                }
            }
        }

        Text {
            visible: root.showOsInfo
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.formatOsDisplay(osName.value)
                + "   //   " + (kernelName.value ? String(kernelName.value).toUpperCase() : "KERNEL")
                + (plasmaVer.value ? ("   //   PLASMA " + String(plasmaVer.value)) : "")
            color: root.textMuted
            opacity: 0.78
            font.family: "monospace"
            font.pixelSize: 9
            font.letterSpacing: 1.2
        }

        Text {
            visible: root.customText.length > 0
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.customText
            color: root.accentSoft
            font.family: "monospace"
            font.pixelSize: 10
            font.letterSpacing: 1.2
        }
    }

    Component.onCompleted: {
        refreshClock()
        netSampler.pushSample()
    }
}
