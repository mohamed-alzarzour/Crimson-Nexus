import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

Rectangle {
    id: root
    color: cfg.backgroundColor

    SplashConfig {
        id: cfg
    }

    property int stage: 0
    readonly property real progress: Math.max(0.12, Math.min(1.0, stage / 5.0))
    readonly property color accent: cfg.accentColor
    readonly property color accentSoft: cfg.accentSecondary

    onStageChanged: {
        if (stage === 1 || stage === 2) {
            introAnim.running = true
        }
    }

    Rectangle {
        width: Math.min(root.width, root.height) * 0.72
        height: width
        radius: width / 2
        anchors.centerIn: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.20) }
            GradientStop { position: 0.55; color: Qt.rgba(root.accent.r * 0.65, root.accent.g * 0.45, root.accent.b * 0.55, 0.08) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    Canvas {
        visible: cfg.showGrid
        anchors.fill: parent
        renderTarget: Canvas.Image
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.055)
            ctx.lineWidth = 1
            ctx.beginPath()
            for (var x = 0; x < width; x += 48) {
                ctx.moveTo(x + 0.5, 0); ctx.lineTo(x + 0.5, height)
            }
            for (var y = 0; y < height; y += 48) {
                ctx.moveTo(0, y + 0.5); ctx.lineTo(width, y + 0.5)
            }
            ctx.stroke()
        }
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: 0

        Column {
            id: centerStack
            anchors.centerIn: parent
            spacing: 26

            Item {
                id: reactor
                width: 260
                height: 260
                anchors.horizontalCenter: parent.horizontalCenter

                Item {
                    visible: cfg.showOrbitRings
                    anchors.fill: parent
                    RotationAnimator on rotation {
                        from: 0; to: 360
                        duration: 28000
                        loops: Animation.Infinite
                        running: cfg.showOrbitRings && Kirigami.Units.longDuration > 1
                    }
                    Repeater {
                        model: cfg.showOrbitRings ? 48 : 0
                        Rectangle {
                            required property int index
                            x: reactor.width / 2 - (index % 4 === 0 ? 1 : 0.5)
                            y: 4
                            width: index % 4 === 0 ? 2 : 1
                            height: index % 4 === 0 ? 9 : 4
                            color: root.accent
                            opacity: index % 4 === 0 ? 0.55 : 0.22
                            transform: Rotation {
                                origin.x: (index % 4 === 0 ? 1 : 0.5)
                                origin.y: reactor.height / 2 - 4
                                angle: index * 7.5
                            }
                        }
                    }
                }

                Shape {
                    visible: cfg.showOrbitRings
                    anchors.fill: parent
                    RotationAnimator on rotation {
                        from: 0; to: 360
                        duration: 6000
                        loops: Animation.Infinite
                        running: cfg.showOrbitRings && Kirigami.Units.longDuration > 1
                    }
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: root.accent
                        strokeWidth: 2.5
                        capStyle: ShapePath.RoundCap
                        PathAngleArc {
                            centerX: 130; centerY: 130
                            radiusX: 108; radiusY: 108
                            startAngle: -90; sweepAngle: 120
                        }
                    }
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: root.accentSoft
                        strokeWidth: 1.8
                        capStyle: ShapePath.RoundCap
                        PathAngleArc {
                            centerX: 130; centerY: 130
                            radiusX: 108; radiusY: 108
                            startAngle: 95; sweepAngle: 95
                        }
                    }
                }

                Shape {
                    visible: cfg.showOrbitRings
                    anchors.fill: parent
                    RotationAnimator on rotation {
                        from: 360; to: 0
                        duration: 9000
                        loops: Animation.Infinite
                        running: cfg.showOrbitRings && Kirigami.Units.longDuration > 1
                    }
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: root.accentSoft
                        strokeWidth: 1.5
                        capStyle: ShapePath.RoundCap
                        PathAngleArc {
                            centerX: 130; centerY: 130
                            radiusX: 94; radiusY: 94
                            startAngle: 20; sweepAngle: 140
                        }
                    }
                }

                Image {
                    id: emblem
                    anchors.centerIn: parent
                    width: cfg.logoSize
                    height: cfg.logoSize
                    source: cfg.logoSource
                    fillMode: Image.PreserveAspectFit
                    mipmap: true
                    smooth: true
                }
            }

            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8

                Rectangle {
                    visible: cfg.showProgressBar
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 240
                    height: 3
                    radius: 1.5
                    color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.20)

                    Rectangle {
                        height: parent.height
                        radius: 1.5
                        width: parent.width * root.progress
                        color: root.accent
                        Behavior on width {
                            NumberAnimation { duration: 320; easing.type: Easing.OutCubic }
                        }
                    }
                }

                Text {
                    visible: cfg.titleText.length > 0
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: cfg.titleText
                    color: cfg.textColor
                    font.family: "monospace"
                    font.pixelSize: 10
                    font.letterSpacing: 1.6
                }
            }
        }
    }

    ParallelAnimation {
        id: introAnim
        running: true
        OpacityAnimator {
            target: content
            from: 0; to: 1
            duration: 550
            easing.type: Easing.OutCubic
        }
        ScaleAnimator {
            target: emblem
            from: 0.88; to: 1.0
            duration: 600
            easing.type: Easing.OutBack
        }
    }
}
