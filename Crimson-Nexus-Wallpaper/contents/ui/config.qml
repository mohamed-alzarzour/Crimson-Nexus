import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kquickcontrols as KQuickControls
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: root
    twinFormLayouts: parentLayout

    // Properties injected by Plasma's ConfigurationContainmentAppearance.qml
    property var configDialog
    property var wallpaperConfiguration
    property alias formLayout: root

    // Performance & Auto-Pause
    property alias cfg_enableAnimations: animCheck.checked
    property alias cfg_pauseMode: pauseCombo.currentIndex
    property alias cfg_pauseSensors: pauseSensorsCheck.checked
    property alias cfg_sensorIntervalMs: sensorSpin.value

    // Visual Style & Scale
    property alias cfg_accentColor: accentPicker.color
    property alias cfg_bgColor: bgPicker.color
    property alias cfg_hudIntensity: intensitySlider.value
    property alias cfg_uiScalePercent: uiScaleSlider.value
    property alias cfg_leftMarginPx: leftMarginSpin.value
    property alias cfg_rightMarginPx: rightMarginSpin.value

    // Center Emblem & Reactor Rings
    property alias cfg_logoStyle: logoCombo.currentIndex
    property alias cfg_logoScalePercent: logoScaleSlider.value
    property alias cfg_customLogoPath: customLogoInput.text
    property alias cfg_showTickDial: tickDialCheck.checked
    property alias cfg_showCpuRing: cpuRingCheck.checked
    property alias cfg_showRamRing: ramRingCheck.checked
    property alias cfg_showGpuRing: gpuRingCheck.checked

    // Granular Per-Part Animation Controls
    property alias cfg_showAurora: auroraCheck.checked
    property alias cfg_animAuroraPulse: auroraPulseCheck.checked
    property alias cfg_auroraSpeedSec: auroraSpeedSpin.value
    property alias cfg_animTickDial: animTickDialCheck.checked
    property alias cfg_dialSpeedSec: dialSpeedSpin.value
    property alias cfg_animRadarBeacon: radarBeaconCheck.checked
    property alias cfg_radarSpeedSec: radarSpeedSpin.value
    property alias cfg_animAuraPulse: auraPulseCheck.checked
    property alias cfg_animLogoPulse: logoPulseCheck.checked
    property alias cfg_animBarEasing: barEasingCheck.checked
    property alias cfg_animColonBlink: colonBlinkCheck.checked
    property alias cfg_animNetGraph: animNetGraphCheck.checked
    property alias cfg_showGrid: gridCheck.checked
    property alias cfg_showHorizonLines: horizonCheck.checked
    property alias cfg_showScanline: scanCheck.checked
    property alias cfg_scanlineSpeedSec: scanSpeedSpin.value
    property alias cfg_showParticles: particlesCheck.checked
    property alias cfg_particleCount: particleCountSpin.value
    property alias cfg_particleSpeedSec: particleSpeedSpin.value

    // Hardware & System Modules
    property alias cfg_showCpu: cpuCheck.checked
    property alias cfg_showCpuCores: cpuCoresCheck.checked
    property alias cfg_showTemps: tempsCheck.checked
    property alias cfg_showRam: ramCheck.checked
    property alias cfg_showGpu1: gpu1Check.checked
    property alias cfg_showGpu2: gpu2Check.checked
    property alias cfg_showDisk: diskCheck.checked
    property alias cfg_showNetwork: netCheck.checked
    property alias cfg_showNetGraph: netGraphCheck.checked
    property alias cfg_showClock: clockCheck.checked
    property alias cfg_clock24Hour: hour24Check.checked
    property alias cfg_showSeconds: secondsCheck.checked
    property alias cfg_showDate: dateCheck.checked
    property alias cfg_showQuickSummary: quickSummaryCheck.checked
    property alias cfg_showOsInfo: osInfoCheck.checked

    // Custom Info & Extra Sensors
    property alias cfg_osBrandOverride: osBrandInput.text
    property alias cfg_customText: customTextInput.text
    property alias cfg_custom1Enabled: c1Check.checked
    property alias cfg_custom1Label: c1Label.text
    property alias cfg_custom1SensorId: c1Id.text
    property alias cfg_custom2Enabled: c2Check.checked
    property alias cfg_custom2Label: c2Label.text
    property alias cfg_custom2SensorId: c2Id.text
    property alias cfg_custom3Enabled: c3Check.checked
    property alias cfg_custom3Label: c3Label.text
    property alias cfg_custom3SensorId: c3Id.text

    // =========================================================================
    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Performance & Auto-Pause"
    }

    QQC2.CheckBox {
        id: animCheck
        Kirigami.FormData.label: "Master animations:"
        text: "Enable all animated wallpaper effects"
    }

    QQC2.ComboBox {
        id: pauseCombo
        Kirigami.FormData.label: "Auto-pause:"
        model: [
            "Never pause",
            "When a window is maximized or fullscreen",
            "When a window covers 80% of the screen"
        ]
    }

    QQC2.CheckBox {
        id: pauseSensorsCheck
        Kirigami.FormData.label: "Sensor power saving:"
        enabled: pauseCombo.currentIndex > 0
        text: "Pause CPU/GPU/Network sensor polling when covered"
    }

    QQC2.SpinBox {
        id: sensorSpin
        Kirigami.FormData.label: "Sensor polling interval:"
        from: 500
        to: 10000
        stepSize: 500
        textFromValue: function(value) { return (value / 1000).toFixed(1) + " s" }
    }

    // =========================================================================
    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Visual Style & Scale"
    }

    KQuickControls.ColorButton {
        id: accentPicker
        Kirigami.FormData.label: "Accent color:"
        dialogTitle: "Select Accent Color"
    }

    KQuickControls.ColorButton {
        id: bgPicker
        Kirigami.FormData.label: "Background base:"
        dialogTitle: "Select Background Color"
    }

    RowLayout {
        Kirigami.FormData.label: "HUD intensity:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider {
            id: intensitySlider
            from: 30; to: 100; stepSize: 5
            snapMode: QQC2.Slider.SnapAlways
        }
        QQC2.Label { text: Math.round(intensitySlider.value) + "%"; Layout.minimumWidth: 42 }
    }

    RowLayout {
        Kirigami.FormData.label: "Overall HUD scale:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider {
            id: uiScaleSlider
            from: 75; to: 125; stepSize: 5
            snapMode: QQC2.Slider.SnapAlways
        }
        QQC2.Label { text: Math.round(uiScaleSlider.value) + "%"; Layout.minimumWidth: 42 }
    }

    RowLayout {
        Kirigami.FormData.label: "Safe margins (clear icons):"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Label { text: "Left:" }
        QQC2.SpinBox {
            id: leftMarginSpin
            from: 40; to: 300; stepSize: 5
            textFromValue: function(v) { return v + " px" }
        }
        QQC2.Label { text: "Right:" }
        QQC2.SpinBox {
            id: rightMarginSpin
            from: 40; to: 300; stepSize: 5
            textFromValue: function(v) { return v + " px" }
        }
    }

    // =========================================================================
    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Center Emblem & Hardware Rings"
    }

    QQC2.ComboBox {
        id: logoCombo
        Kirigami.FormData.label: "Center logo:"
        model: [
            "Kubuntu + KDE + M (Merged)",
            "M Ring Emblem Only",
            "Hidden"
        ]
    }

    RowLayout {
        Kirigami.FormData.label: "Logo size:"
        enabled: logoCombo.currentIndex !== 2
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider {
            id: logoScaleSlider
            from: 60; to: 130; stepSize: 5
            snapMode: QQC2.Slider.SnapAlways
        }
        QQC2.Label { text: Math.round(logoScaleSlider.value) + "%"; Layout.minimumWidth: 42 }
    }

    QQC2.TextField {
        id: customLogoInput
        Kirigami.FormData.label: "Custom logo path:"
        enabled: logoCombo.currentIndex !== 2
        placeholderText: "Optional PNG/SVG path (empty uses built-in emblem)"
        Layout.fillWidth: true
    }

    QQC2.CheckBox { id: tickDialCheck; Kirigami.FormData.label: "Reactor rings:"; text: "Show 72-tick degree dial" }
    QQC2.CheckBox { id: cpuRingCheck; text: "Show live CPU load ring" }
    QQC2.CheckBox { id: ramRingCheck; text: "Show live RAM usage ring" }
    QQC2.CheckBox { id: gpuRingCheck; text: "Show live GPU / thermal ring" }

    // =========================================================================
    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Granular Animation Controls"
    }

    QQC2.CheckBox { id: gridCheck; Kirigami.FormData.label: "Background layers:"; text: "Show tactical coordinate grid" }
    QQC2.CheckBox { id: horizonCheck; text: "Show horizontal structural axis lines" }
    QQC2.CheckBox { id: auroraCheck; text: "Show tilted crimson aurora ribbons" }

    RowLayout {
        Kirigami.FormData.label: "Aurora breathing:"
        enabled: animCheck.checked && auroraCheck.checked
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: auroraPulseCheck; text: "Animate" }
        QQC2.SpinBox {
            id: auroraSpeedSpin
            enabled: auroraPulseCheck.checked
            from: 2; to: 20; stepSize: 1
            textFromValue: function(v) { return v + " s" }
        }
    }

    RowLayout {
        Kirigami.FormData.label: "Degree dial rotation:"
        enabled: animCheck.checked && tickDialCheck.checked
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: animTickDialCheck; text: "Rotate" }
        QQC2.SpinBox {
            id: dialSpeedSpin
            enabled: animTickDialCheck.checked
            from: 10; to: 120; stepSize: 5
            textFromValue: function(v) { return v + " s/rev" }
        }
    }

    RowLayout {
        Kirigami.FormData.label: "Radar beacon sweep:"
        enabled: animCheck.checked
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: radarBeaconCheck; text: "Rotate" }
        QQC2.SpinBox {
            id: radarSpeedSpin
            enabled: radarBeaconCheck.checked
            from: 3; to: 40; stepSize: 1
            textFromValue: function(v) { return v + " s/rev" }
        }
    }

    QQC2.CheckBox {
        id: auraPulseCheck
        Kirigami.FormData.label: "Core animations:"
        enabled: animCheck.checked
        text: "Animate core glow aura behind logo"
    }
    QQC2.CheckBox {
        id: logoPulseCheck
        enabled: animCheck.checked && logoCombo.currentIndex !== 2
        text: "Scale logo subtly with CPU load"
    }
    QQC2.CheckBox {
        id: barEasingCheck
        enabled: animCheck.checked
        text: "Smoothly animate bar & arc transitions"
    }
    QQC2.CheckBox {
        id: colonBlinkCheck
        enabled: animCheck.checked && clockCheck.checked
        text: "Pulse clock colon (:)"
    }
    QQC2.CheckBox {
        id: animNetGraphCheck
        enabled: animCheck.checked && netCheck.checked && netGraphCheck.checked
        text: "Scroll live network DL/UL waveforms"
    }

    RowLayout {
        Kirigami.FormData.label: "Laser scanline:"
        enabled: animCheck.checked
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: scanCheck; text: "Enable" }
        QQC2.SpinBox {
            id: scanSpeedSpin
            enabled: scanCheck.checked
            from: 3; to: 25; stepSize: 1
            textFromValue: function(v) { return v + " s" }
        }
    }

    RowLayout {
        Kirigami.FormData.label: "Rising sparks:"
        enabled: animCheck.checked
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: particlesCheck; text: "Enable" }
        QQC2.SpinBox {
            id: particleCountSpin
            enabled: particlesCheck.checked
            from: 1; to: 24; stepSize: 1
            textFromValue: function(v) { return v + " pts" }
        }
        QQC2.SpinBox {
            id: particleSpeedSpin
            enabled: particlesCheck.checked
            from: 4; to: 25; stepSize: 1
            textFromValue: function(v) { return v + " s" }
        }
    }

    // =========================================================================
    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Hardware & Telemetry Modules (Independent)"
    }

    QQC2.CheckBox { id: cpuCheck; Kirigami.FormData.label: "Left wing:"; text: "Show CPU overall summary (%, GHz, temp)" }
    QQC2.CheckBox { id: cpuCoresCheck; text: "Show 8 live CPU core bars (C0–C7)" }
    QQC2.CheckBox { id: tempsCheck; text: "Show overall sensor temperatures (CPU avg/peak, GPUs)" }

    QQC2.CheckBox { id: ramCheck; Kirigami.FormData.label: "Right wing:"; text: "Show RAM usage" }
    QQC2.CheckBox { id: gpu1Check; text: "Show GPU 1 (Discrete / Primary)" }
    QQC2.CheckBox { id: gpu2Check; text: "Show GPU 2 (Integrated / Secondary)" }
    QQC2.CheckBox { id: diskCheck; text: "Show Disk storage usage" }
    QQC2.CheckBox { id: netCheck; text: "Show Network telemetry (↓ Download / ↑ Upload)" }
    QQC2.CheckBox { id: netGraphCheck; enabled: netCheck.checked; text: "Show dual DL/UL rising & falling waveform lines" }

    QQC2.CheckBox { id: clockCheck; Kirigami.FormData.label: "Bottom time & OS:"; text: "Show digital clock" }
    QQC2.CheckBox { id: hour24Check; enabled: clockCheck.checked; text: "Use 24-hour clock format" }
    QQC2.CheckBox { id: secondsCheck; enabled: clockCheck.checked; text: "Show ticking seconds" }
    QQC2.CheckBox { id: dateCheck; text: "Show date" }
    QQC2.CheckBox { id: quickSummaryCheck; text: "Show quick summary line (CPU, RAM, Temp, Uptime)" }
    QQC2.CheckBox { id: osInfoCheck; text: "Show OS, Kernel & Plasma version" }

    // =========================================================================
    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Custom Text & Extra Hardware Sensors"
    }

    QQC2.TextField {
        id: osBrandInput
        Kirigami.FormData.label: "OS brand label:"
        placeholderText: "e.g. Kubuntu (leave empty to use raw system OS name)"
        Layout.fillWidth: true
    }

    QQC2.TextField {
        id: customTextInput
        Kirigami.FormData.label: "Custom footer note:"
        placeholderText: "Optional text shown at bottom (leave empty to hide)"
        Layout.fillWidth: true
    }

    RowLayout {
        Kirigami.FormData.label: "Custom sensor 1:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: c1Check }
        QQC2.TextField { id: c1Label; placeholderText: "Label"; Layout.preferredWidth: 74 }
        QQC2.TextField { id: c1Id; placeholderText: "ksystemstats sensorId"; Layout.fillWidth: true }
    }

    RowLayout {
        Kirigami.FormData.label: "Custom sensor 2:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: c2Check }
        QQC2.TextField { id: c2Label; placeholderText: "Label"; Layout.preferredWidth: 74 }
        QQC2.TextField { id: c2Id; placeholderText: "ksystemstats sensorId"; Layout.fillWidth: true }
    }

    RowLayout {
        Kirigami.FormData.label: "Custom sensor 3:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: c3Check }
        QQC2.TextField { id: c3Label; placeholderText: "Label"; Layout.preferredWidth: 74 }
        QQC2.TextField { id: c3Id; placeholderText: "ksystemstats sensorId"; Layout.fillWidth: true }
    }

    QQC2.Label {
        Kirigami.FormData.label: "Tip:"
        text: "Run 'kstatsviewer --list' in terminal to browse any sensor ID (battery, swap, fan, load, etc.)."
        font.pointSize: Kirigami.Theme.smallFont.pointSize
        opacity: 0.72
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
}
