import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs as Dialogs
import QtQuick.Layouts
import org.kde.kquickcontrols as KQuickControls
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: root
    twinFormLayouts: parentLayout

    property var configDialog
    property var wallpaperConfiguration
    property alias formLayout: root

    property int activeTab: 0
    readonly property var wingPositions: [
        "Auto Left of Center",
        "Auto Right of Center",
        "Top-Left Corner",
        "Top-Right Corner",
        "Bottom-Left Corner",
        "Bottom-Right Corner"
    ]
    readonly property var ringMetrics: [
        "CPU Usage (%)",
        "RAM Usage (%)",
        "GPU1 / GPU2 / Thermal Peak",
        "GPU 1 Usage (%)",
        "GPU 2 Usage (%)",
        "CPU Temperature",
        "Disk Usage (%)",
        "Network Download",
        "Network Upload",
        "Custom Sensor 1 (0-100)",
        "Custom Sensor 2 (0-100)",
        "Custom Sensor 3 (0-100)",
        "Static Decorative Arc"
    ]

    function pctText(v) { return (v > 0 ? "+" : "") + v + "%" }

    // Performance & Auto-Pause
    property alias cfg_enableAnimations: animCheck.checked
    property alias cfg_pauseMode: pauseCombo.currentIndex
    property alias cfg_pauseSensors: pauseSensorsCheck.checked
    property alias cfg_sensorIntervalMs: sensorSpin.value

    // Visual Style & Scale
    property alias cfg_accentColor: accentPicker.color
    property alias cfg_bgColor: bgPicker.color
    property alias cfg_textPrimaryColor: textPrimaryPicker.color
    property alias cfg_textSecondaryColor: textSecondaryPicker.color
    property alias cfg_hudIntensity: intensitySlider.value
    property alias cfg_uiScalePercent: uiScaleSlider.value
    property alias cfg_leftMarginPx: leftMarginSpin.value
    property alias cfg_rightMarginPx: rightMarginSpin.value

    // Layout Slots, Offsets & Sizes
    property alias cfg_centerSlot: centerSlotCombo.currentIndex
    property alias cfg_centerOffsetX: centerOffXSpin.value
    property alias cfg_centerOffsetY: centerOffYSpin.value
    property alias cfg_centerScalePercent: centerScaleSlider.value
    property alias cfg_wing1Slot: wing1SlotCombo.currentIndex
    property alias cfg_wing1OffsetX: wing1OffXSpin.value
    property alias cfg_wing1OffsetY: wing1OffYSpin.value
    property alias cfg_wing1ScalePercent: wing1ScaleSlider.value
    property alias cfg_wing1WidthPx: wing1WidthSpin.value
    property alias cfg_cpuCoreBarsCount: coreBarsSpin.value
    property alias cfg_wing2Slot: wing2SlotCombo.currentIndex
    property alias cfg_wing2OffsetX: wing2OffXSpin.value
    property alias cfg_wing2OffsetY: wing2OffYSpin.value
    property alias cfg_wing2ScalePercent: wing2ScaleSlider.value
    property alias cfg_wing2WidthPx: wing2WidthSpin.value
    property alias cfg_clockSlot: clockSlotCombo.currentIndex
    property alias cfg_clockOffsetX: clockOffXSpin.value
    property alias cfg_clockOffsetY: clockOffYSpin.value
    property alias cfg_clockScalePercent: clockScaleSlider.value

    // Center Emblem & Logo Backdrop Circle
    property alias cfg_logoStyle: logoCombo.currentIndex
    property alias cfg_logoScalePercent: logoScaleSlider.value
    property alias cfg_logoOpacityPercent: logoOpacitySlider.value
    property alias cfg_logoOffsetX: logoOffXSpin.value
    property alias cfg_logoOffsetY: logoOffYSpin.value
    property alias cfg_customLogoPath: customLogoInput.text
    property alias cfg_showCoreAura: showCoreAuraCheck.checked
    property alias cfg_coreAuraUseAccent: auraAccentCheck.checked
    property alias cfg_coreAuraColor: auraColorPicker.color
    property alias cfg_coreAuraSizePercent: auraSizeSlider.value
    property alias cfg_coreAuraOpacityPercent: auraOpacitySlider.value

    // Customizable Orbital Rings & Tick Dial
    property alias cfg_showTickDial: tickDialCheck.checked
    property alias cfg_ringsScalePercent: ringsScaleSlider.value
    property alias cfg_ringsSpinSpeedSec: ringsSpinSpeedSpin.value
    property alias cfg_showCpuRing: ring1Check.checked
    property alias cfg_ring1Metric: ring1MetricCombo.currentIndex
    property alias cfg_ring1Thickness: ring1ThickSlider.value
    property alias cfg_ring1Spin: ring1SpinCheck.checked
    property alias cfg_ring1UseCustomColor: ring1CustomColorCheck.checked
    property alias cfg_ring1Color: ring1ColorPicker.color
    property alias cfg_showRamRing: ring2Check.checked
    property alias cfg_ring2Metric: ring2MetricCombo.currentIndex
    property alias cfg_ring2Thickness: ring2ThickSlider.value
    property alias cfg_ring2Spin: ring2SpinCheck.checked
    property alias cfg_ring2UseCustomColor: ring2CustomColorCheck.checked
    property alias cfg_ring2Color: ring2ColorPicker.color
    property alias cfg_showGpuRing: ring3Check.checked
    property alias cfg_ring3Metric: ring3MetricCombo.currentIndex
    property alias cfg_ring3Thickness: ring3ThickSlider.value
    property alias cfg_ring3Spin: ring3SpinCheck.checked
    property alias cfg_ring3UseCustomColor: ring3CustomColorCheck.checked
    property alias cfg_ring3Color: ring3ColorPicker.color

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

    Dialogs.FileDialog {
        id: logoFileDialog
        title: "Choose Center Logo Image"
        nameFilters: ["Images (*.png *.svg *.svgz *.jpg *.jpeg *.webp)", "All files (*)"]
        onAccepted: {
            var url = selectedFile.toString()
            if (url.indexOf("file://") === 0) {
                url = decodeURIComponent(url.slice(7))
            }
            customLogoInput.text = url
            logoCombo.currentIndex = 3
        }
    }

    QQC2.TabBar {
        Kirigami.FormData.isSection: true
        Layout.fillWidth: true
        currentIndex: root.activeTab
        onCurrentIndexChanged: root.activeTab = currentIndex
        QQC2.TabButton { text: "All" }
        QQC2.TabButton { text: "Layout & Size" }
        QQC2.TabButton { text: "Logo & Backdrop" }
        QQC2.TabButton { text: "Rings" }
        QQC2.TabButton { text: "Colors & FX" }
        QQC2.TabButton { text: "Modules & Custom" }
    }

    // =========================================================================
    // TAB 1: LAYOUT, POSITIONS & SIZES
    // =========================================================================
    Kirigami.Separator {
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Layout, Positions & Sizes"
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.label: "Overall HUD scale:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider {
            id: uiScaleSlider
            from: 60; to: 150; stepSize: 5
            snapMode: QQC2.Slider.SnapAlways
        }
        QQC2.Label { text: Math.round(uiScaleSlider.value) + "%"; Layout.minimumWidth: 44 }
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.label: "Screen safe margins:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Label { text: "Left:" }
        QQC2.SpinBox {
            id: leftMarginSpin
            from: 20; to: 400; stepSize: 5
            textFromValue: function(v) { return v + " px" }
        }
        QQC2.Label { text: "Right:" }
        QQC2.SpinBox {
            id: rightMarginSpin
            from: 20; to: 400; stepSize: 5
            textFromValue: function(v) { return v + " px" }
        }
    }

    QQC2.ComboBox {
        id: centerSlotCombo
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.label: "Center reactor position:"
        model: ["Center (Default)", "Exact Middle (50%)", "Upper Center", "Lower Center", "Left Focus", "Right Focus"]
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.label: "Reactor offset (X / Y):"
        spacing: Kirigami.Units.smallSpacing
        QQC2.SpinBox { id: centerOffXSpin; from: -45; to: 45; stepSize: 1; textFromValue: root.pctText }
        QQC2.SpinBox { id: centerOffYSpin; from: -45; to: 45; stepSize: 1; textFromValue: root.pctText }
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.label: "Center reactor scale:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider { id: centerScaleSlider; from: 50; to: 160; stepSize: 5; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: Math.round(centerScaleSlider.value) + "%"; Layout.minimumWidth: 44 }
    }

    QQC2.ComboBox {
        id: wing1SlotCombo
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.label: "CPU & Cores wing:"
        model: root.wingPositions
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.label: "CPU wing offset (X / Y):"
        spacing: Kirigami.Units.smallSpacing
        QQC2.SpinBox { id: wing1OffXSpin; from: -45; to: 45; stepSize: 1; textFromValue: root.pctText }
        QQC2.SpinBox { id: wing1OffYSpin; from: -45; to: 45; stepSize: 1; textFromValue: root.pctText }
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.label: "CPU wing size & cores:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider { id: wing1ScaleSlider; from: 70; to: 150; stepSize: 5; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: Math.round(wing1ScaleSlider.value) + "%"; Layout.minimumWidth: 42 }
        QQC2.SpinBox {
            id: wing1WidthSpin
            from: 0; to: 520; stepSize: 10
            textFromValue: function(v) { return v === 0 ? "Auto W" : v + " px" }
        }
        QQC2.SpinBox {
            id: coreBarsSpin
            from: 0; to: 16; stepSize: 1
            textFromValue: function(v) { return v === 0 ? "Auto C" : v + " cores" }
        }
    }

    QQC2.ComboBox {
        id: wing2SlotCombo
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.label: "RAM / GPU / Net wing:"
        model: root.wingPositions
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.label: "Right wing offset (X / Y):"
        spacing: Kirigami.Units.smallSpacing
        QQC2.SpinBox { id: wing2OffXSpin; from: -45; to: 45; stepSize: 1; textFromValue: root.pctText }
        QQC2.SpinBox { id: wing2OffYSpin; from: -45; to: 45; stepSize: 1; textFromValue: root.pctText }
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.label: "Right wing size:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider { id: wing2ScaleSlider; from: 70; to: 150; stepSize: 5; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: Math.round(wing2ScaleSlider.value) + "%"; Layout.minimumWidth: 42 }
        QQC2.SpinBox {
            id: wing2WidthSpin
            from: 0; to: 520; stepSize: 10
            textFromValue: function(v) { return v === 0 ? "Auto W" : v + " px" }
        }
    }

    QQC2.ComboBox {
        id: clockSlotCombo
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.label: "Clock & OS info block:"
        model: [
            "Below Center Reactor (Default)",
            "Above Center Reactor",
            "Top-Left Corner",
            "Top-Right Corner",
            "Bottom-Left Corner",
            "Bottom-Right Corner",
            "Bottom Center"
        ]
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 1
        Kirigami.FormData.label: "Clock offset & scale:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.SpinBox { id: clockOffXSpin; from: -45; to: 45; stepSize: 1; textFromValue: root.pctText }
        QQC2.SpinBox { id: clockOffYSpin; from: -45; to: 45; stepSize: 1; textFromValue: root.pctText }
        QQC2.Slider { id: clockScaleSlider; from: 60; to: 180; stepSize: 5; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: Math.round(clockScaleSlider.value) + "%"; Layout.minimumWidth: 42 }
    }

    // =========================================================================
    // TAB 2: CENTER LOGO & RED BACKDROP CIRCLE
    // =========================================================================
    Kirigami.Separator {
        visible: root.activeTab === 0 || root.activeTab === 2
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Center Logo & Backdrop Circle"
    }

    QQC2.ComboBox {
        id: logoCombo
        visible: root.activeTab === 0 || root.activeTab === 2
        Kirigami.FormData.label: "Center logo:"
        model: [
            "Kubuntu + KDE + M (Merged)",
            "M Ring Emblem Only",
            "Hidden",
            "Custom Image"
        ]
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 2
        enabled: logoCombo.currentIndex !== 2
        Kirigami.FormData.label: "Custom image:"
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing
        QQC2.TextField {
            id: customLogoInput
            placeholderText: "Select PNG/SVG/JPG/WebP logo..."
            Layout.fillWidth: true
            onTextEdited: if (text.trim().length > 0) logoCombo.currentIndex = 3
        }
        QQC2.Button {
            text: "Browse..."
            icon.name: "document-open"
            onClicked: logoFileDialog.open()
        }
        QQC2.Button {
            text: "Clear"
            enabled: customLogoInput.text.length > 0
            onClicked: {
                customLogoInput.text = ""
                if (logoCombo.currentIndex === 3) logoCombo.currentIndex = 0
            }
        }
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 2
        enabled: logoCombo.currentIndex !== 2
        Kirigami.FormData.label: "Logo size & opacity:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider { id: logoScaleSlider; from: 30; to: 180; stepSize: 5; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: Math.round(logoScaleSlider.value) + "%"; Layout.minimumWidth: 42 }
        QQC2.Slider { id: logoOpacitySlider; from: 10; to: 100; stepSize: 5; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: Math.round(logoOpacitySlider.value) + "%"; Layout.minimumWidth: 42 }
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 2
        enabled: logoCombo.currentIndex !== 2
        Kirigami.FormData.label: "Logo fine offset (px):"
        spacing: Kirigami.Units.smallSpacing
        QQC2.SpinBox { id: logoOffXSpin; from: -120; to: 120; stepSize: 2; textFromValue: function(v) { return (v > 0 ? "+" : "") + v + " px" } }
        QQC2.SpinBox { id: logoOffYSpin; from: -120; to: 120; stepSize: 2; textFromValue: function(v) { return (v > 0 ? "+" : "") + v + " px" } }
    }

    QQC2.CheckBox {
        id: showCoreAuraCheck
        visible: root.activeTab === 0 || root.activeTab === 2
        Kirigami.FormData.label: "Backdrop circle:"
        text: "Show circular crimson glow disc behind center logo"
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 2
        enabled: showCoreAuraCheck.checked
        Kirigami.FormData.label: "Backdrop color:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: auraAccentCheck; text: "Use accent color" }
        KQuickControls.ColorButton {
            id: auraColorPicker
            enabled: !auraAccentCheck.checked
            dialogTitle: "Select Logo Backdrop Circle Color"
        }
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 2
        enabled: showCoreAuraCheck.checked
        Kirigami.FormData.label: "Backdrop size & intensity:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider { id: auraSizeSlider; from: 40; to: 180; stepSize: 5; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: Math.round(auraSizeSlider.value) + "%"; Layout.minimumWidth: 42 }
        QQC2.Slider { id: auraOpacitySlider; from: 10; to: 250; stepSize: 10; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: Math.round(auraOpacitySlider.value) + "%"; Layout.minimumWidth: 46 }
    }

    // =========================================================================
    // TAB 3: CUSTOMIZABLE ORBITAL RINGS
    // =========================================================================
    Kirigami.Separator {
        visible: root.activeTab === 0 || root.activeTab === 3
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Orbital Rings & Telemetry Sources"
    }

    QQC2.CheckBox {
        id: tickDialCheck
        visible: root.activeTab === 0 || root.activeTab === 3
        Kirigami.FormData.label: "Degree dial:"
        text: "Show 72-tick orbital degree dial"
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 3
        Kirigami.FormData.label: "Rings scale & spin speed:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider { id: ringsScaleSlider; from: 60; to: 140; stepSize: 5; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: Math.round(ringsScaleSlider.value) + "%"; Layout.minimumWidth: 44 }
        QQC2.SpinBox {
            id: ringsSpinSpeedSpin
            from: 4; to: 90; stepSize: 2
            textFromValue: function(v) { return v + " s/rev" }
        }
    }

    // Ring 1 (Outer)
    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 3
        Kirigami.FormData.label: "Ring 1 (Outer):"
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: ring1Check; text: "Show" }
        QQC2.ComboBox { id: ring1MetricCombo; enabled: ring1Check.checked; model: root.ringMetrics }
        QQC2.CheckBox { id: ring1SpinCheck; enabled: ring1Check.checked; text: "Rotate" }
    }
    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 3
        enabled: ring1Check.checked
        Kirigami.FormData.label: "Ring 1 style:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Label { text: "Width:" }
        QQC2.Slider { id: ring1ThickSlider; from: 1.0; to: 8.0; stepSize: 0.5; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: ring1ThickSlider.value.toFixed(1) + " px"; Layout.minimumWidth: 42 }
        QQC2.CheckBox { id: ring1CustomColorCheck; text: "Custom color" }
        KQuickControls.ColorButton { id: ring1ColorPicker; enabled: ring1CustomColorCheck.checked }
    }

    // Ring 2 (Middle)
    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 3
        Kirigami.FormData.label: "Ring 2 (Middle):"
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: ring2Check; text: "Show" }
        QQC2.ComboBox { id: ring2MetricCombo; enabled: ring2Check.checked; model: root.ringMetrics }
        QQC2.CheckBox { id: ring2SpinCheck; enabled: ring2Check.checked; text: "Rotate" }
    }
    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 3
        enabled: ring2Check.checked
        Kirigami.FormData.label: "Ring 2 style:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Label { text: "Width:" }
        QQC2.Slider { id: ring2ThickSlider; from: 1.0; to: 8.0; stepSize: 0.5; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: ring2ThickSlider.value.toFixed(1) + " px"; Layout.minimumWidth: 42 }
        QQC2.CheckBox { id: ring2CustomColorCheck; text: "Custom color" }
        KQuickControls.ColorButton { id: ring2ColorPicker; enabled: ring2CustomColorCheck.checked }
    }

    // Ring 3 (Inner)
    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 3
        Kirigami.FormData.label: "Ring 3 (Inner):"
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: ring3Check; text: "Show" }
        QQC2.ComboBox { id: ring3MetricCombo; enabled: ring3Check.checked; model: root.ringMetrics }
        QQC2.CheckBox { id: ring3SpinCheck; enabled: ring3Check.checked; text: "Rotate" }
    }
    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 3
        enabled: ring3Check.checked
        Kirigami.FormData.label: "Ring 3 style:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Label { text: "Width:" }
        QQC2.Slider { id: ring3ThickSlider; from: 1.0; to: 8.0; stepSize: 0.5; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: ring3ThickSlider.value.toFixed(1) + " px"; Layout.minimumWidth: 42 }
        QQC2.CheckBox { id: ring3CustomColorCheck; text: "Custom color" }
        KQuickControls.ColorButton { id: ring3ColorPicker; enabled: ring3CustomColorCheck.checked }
    }

    // =========================================================================
    // TAB 4: COLORS, PERFORMANCE & ANIMATIONS
    // =========================================================================
    Kirigami.Separator {
        visible: root.activeTab === 0 || root.activeTab === 4
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Colors & Performance"
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 4
        Kirigami.FormData.label: "Palette colors:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Label { text: "Accent:" }
        KQuickControls.ColorButton { id: accentPicker; dialogTitle: "Select Accent Color" }
        QQC2.Label { text: "Bg:" }
        KQuickControls.ColorButton { id: bgPicker; dialogTitle: "Select Background Color" }
        QQC2.Label { text: "Text 1:" }
        KQuickControls.ColorButton { id: textPrimaryPicker; dialogTitle: "Select Primary Text Color" }
        QQC2.Label { text: "Text 2:" }
        KQuickControls.ColorButton { id: textSecondaryPicker; dialogTitle: "Select Secondary Text Color" }
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 4
        Kirigami.FormData.label: "HUD intensity:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider { id: intensitySlider; from: 30; to: 100; stepSize: 5; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: Math.round(intensitySlider.value) + "%"; Layout.minimumWidth: 42 }
    }

    QQC2.CheckBox {
        id: animCheck
        visible: root.activeTab === 0 || root.activeTab === 4
        Kirigami.FormData.label: "Master animations:"
        text: "Enable all animated wallpaper effects"
    }

    QQC2.ComboBox {
        id: pauseCombo
        visible: root.activeTab === 0 || root.activeTab === 4
        Kirigami.FormData.label: "Auto-pause:"
        model: [
            "Never pause",
            "When a window is maximized or fullscreen",
            "When a window covers 80% of the screen"
        ]
    }

    QQC2.CheckBox {
        id: pauseSensorsCheck
        visible: root.activeTab === 0 || root.activeTab === 4
        Kirigami.FormData.label: "Sensor power saving:"
        enabled: pauseCombo.currentIndex > 0
        text: "Pause CPU/GPU/Network sensor polling when covered"
    }

    QQC2.SpinBox {
        id: sensorSpin
        visible: root.activeTab === 0 || root.activeTab === 4
        Kirigami.FormData.label: "Sensor polling interval:"
        from: 500; to: 10000; stepSize: 500
        textFromValue: function(value) { return (value / 1000).toFixed(1) + " s" }
    }

    QQC2.CheckBox { id: gridCheck; visible: root.activeTab === 0 || root.activeTab === 4; Kirigami.FormData.label: "Background layers:"; text: "Show tactical coordinate grid" }
    QQC2.CheckBox { id: horizonCheck; visible: root.activeTab === 0 || root.activeTab === 4; text: "Show horizontal structural axis lines" }
    QQC2.CheckBox { id: auroraCheck; visible: root.activeTab === 0 || root.activeTab === 4; text: "Show tilted crimson aurora ribbons" }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 4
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
        visible: root.activeTab === 0 || root.activeTab === 4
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
        visible: root.activeTab === 0 || root.activeTab === 4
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

    QQC2.CheckBox { id: auraPulseCheck; visible: root.activeTab === 0 || root.activeTab === 4; Kirigami.FormData.label: "Core & bar effects:"; enabled: animCheck.checked; text: "Pulse backdrop glow behind logo" }
    QQC2.CheckBox { id: logoPulseCheck; visible: root.activeTab === 0 || root.activeTab === 4; enabled: animCheck.checked && logoCombo.currentIndex !== 2; text: "Scale logo subtly with CPU load" }
    QQC2.CheckBox { id: barEasingCheck; visible: root.activeTab === 0 || root.activeTab === 4; enabled: animCheck.checked; text: "Smoothly animate bar & arc transitions" }
    QQC2.CheckBox { id: colonBlinkCheck; visible: root.activeTab === 0 || root.activeTab === 4; enabled: animCheck.checked && clockCheck.checked; text: "Pulse clock colon (:)" }
    QQC2.CheckBox { id: animNetGraphCheck; visible: root.activeTab === 0 || root.activeTab === 4; enabled: animCheck.checked && netCheck.checked && netGraphCheck.checked; text: "Scroll live network DL/UL waveforms" }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 4
        Kirigami.FormData.label: "Laser scanline:"
        enabled: animCheck.checked
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: scanCheck; text: "Enable" }
        QQC2.SpinBox { id: scanSpeedSpin; enabled: scanCheck.checked; from: 3; to: 25; stepSize: 1; textFromValue: function(v) { return v + " s" } }
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 4
        Kirigami.FormData.label: "Rising sparks:"
        enabled: animCheck.checked
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: particlesCheck; text: "Enable" }
        QQC2.SpinBox { id: particleCountSpin; enabled: particlesCheck.checked; from: 1; to: 24; stepSize: 1; textFromValue: function(v) { return v + " pts" } }
        QQC2.SpinBox { id: particleSpeedSpin; enabled: particlesCheck.checked; from: 4; to: 25; stepSize: 1; textFromValue: function(v) { return v + " s" } }
    }

    // =========================================================================
    // TAB 5: TELEMETRY MODULES & CUSTOM SENSORS
    // =========================================================================
    Kirigami.Separator {
        visible: root.activeTab === 0 || root.activeTab === 5
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Telemetry Modules & Custom Sensors"
    }

    QQC2.CheckBox { id: cpuCheck; visible: root.activeTab === 0 || root.activeTab === 5; Kirigami.FormData.label: "CPU & Temps wing:"; text: "Show CPU overall summary (%, GHz, temp)" }
    QQC2.CheckBox { id: cpuCoresCheck; visible: root.activeTab === 0 || root.activeTab === 5; text: "Show per-core CPU equalizer bars" }
    QQC2.CheckBox { id: tempsCheck; visible: root.activeTab === 0 || root.activeTab === 5; text: "Show overall sensor temperatures (CPU avg/peak, GPUs)" }

    QQC2.CheckBox { id: ramCheck; visible: root.activeTab === 0 || root.activeTab === 5; Kirigami.FormData.label: "System & Network wing:"; text: "Show RAM usage" }
    QQC2.CheckBox { id: gpu1Check; visible: root.activeTab === 0 || root.activeTab === 5; text: "Show GPU 1 (Discrete / Primary)" }
    QQC2.CheckBox { id: gpu2Check; visible: root.activeTab === 0 || root.activeTab === 5; text: "Show GPU 2 (Integrated / Secondary)" }
    QQC2.CheckBox { id: diskCheck; visible: root.activeTab === 0 || root.activeTab === 5; text: "Show Disk storage usage" }
    QQC2.CheckBox { id: netCheck; visible: root.activeTab === 0 || root.activeTab === 5; text: "Show Network telemetry (↓ Download / ↑ Upload)" }
    QQC2.CheckBox { id: netGraphCheck; visible: root.activeTab === 0 || root.activeTab === 5; enabled: netCheck.checked; text: "Show dual DL/UL rising & falling waveform lines" }

    QQC2.CheckBox { id: clockCheck; visible: root.activeTab === 0 || root.activeTab === 5; Kirigami.FormData.label: "Clock & System info:"; text: "Show digital clock" }
    QQC2.CheckBox { id: hour24Check; visible: root.activeTab === 0 || root.activeTab === 5; enabled: clockCheck.checked; text: "Use 24-hour clock format" }
    QQC2.CheckBox { id: secondsCheck; visible: root.activeTab === 0 || root.activeTab === 5; enabled: clockCheck.checked; text: "Show ticking seconds" }
    QQC2.CheckBox { id: dateCheck; visible: root.activeTab === 0 || root.activeTab === 5; text: "Show date" }
    QQC2.CheckBox { id: quickSummaryCheck; visible: root.activeTab === 0 || root.activeTab === 5; text: "Show quick summary line (CPU, RAM, Temp, Uptime)" }
    QQC2.CheckBox { id: osInfoCheck; visible: root.activeTab === 0 || root.activeTab === 5; text: "Show OS, Kernel & Plasma version" }

    QQC2.TextField {
        id: osBrandInput
        visible: root.activeTab === 0 || root.activeTab === 5
        Kirigami.FormData.label: "OS brand label:"
        placeholderText: "e.g. Kubuntu (leave empty to use raw system OS name)"
        Layout.fillWidth: true
    }

    QQC2.TextField {
        id: customTextInput
        visible: root.activeTab === 0 || root.activeTab === 5
        Kirigami.FormData.label: "Custom footer note:"
        placeholderText: "Optional text shown at bottom (leave empty to hide)"
        Layout.fillWidth: true
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 5
        Kirigami.FormData.label: "Custom sensor 1:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: c1Check }
        QQC2.TextField { id: c1Label; placeholderText: "Label"; Layout.preferredWidth: 74 }
        QQC2.TextField { id: c1Id; placeholderText: "ksystemstats sensorId"; Layout.fillWidth: true }
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 5
        Kirigami.FormData.label: "Custom sensor 2:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: c2Check }
        QQC2.TextField { id: c2Label; placeholderText: "Label"; Layout.preferredWidth: 74 }
        QQC2.TextField { id: c2Id; placeholderText: "ksystemstats sensorId"; Layout.fillWidth: true }
    }

    RowLayout {
        visible: root.activeTab === 0 || root.activeTab === 5
        Kirigami.FormData.label: "Custom sensor 3:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: c3Check }
        QQC2.TextField { id: c3Label; placeholderText: "Label"; Layout.preferredWidth: 74 }
        QQC2.TextField { id: c3Id; placeholderText: "ksystemstats sensorId"; Layout.fillWidth: true }
    }

    QQC2.Label {
        visible: root.activeTab === 0 || root.activeTab === 5
        Kirigami.FormData.label: "Tip:"
        text: "Run 'kstatsviewer --list' in terminal to browse any sensor ID (battery, swap, fan, load, etc.)."
        font.pointSize: Kirigami.Theme.smallFont.pointSize
        opacity: 0.72
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
}
