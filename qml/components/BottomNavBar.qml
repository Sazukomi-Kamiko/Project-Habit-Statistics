import QtQuick
import QtQuick.Layouts
import HABITKIT.qml.styles

Rectangle {
    id: navBar

    property int currentIndex: 0
    signal tabSelected(int index)

    readonly property var tabs: [
        { title: "Today", iconType: "today" },
        { title: "Habits", iconType: "habits" },
        { title: "Overview", iconType: "overview" },
        { title: "Analytics", iconType: "analytics" },
        { title: "Settings", iconType: "settings" }
    ]

    height: Qt.platform.os === "android" ? 76 : 70
    color: Theme.surface

    Behavior on color {
        ColorAnimation { duration: 200 }
    }

    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: Theme.border
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        anchors.bottomMargin: Qt.platform.os === "android" ? 4 : 0
        spacing: 2

        Repeater {
            model: navBar.tabs

            delegate: Item {
                id: tabItem
                required property int index
                required property var modelData

                readonly property bool isActive: navBar.currentIndex === index
                readonly property color itemColor: isActive ? Theme.primary : Theme.textSecondary

                Layout.fillWidth: true
                Layout.fillHeight: true

                Rectangle {
                    anchors.top: parent.top
                    anchors.topMargin: 5
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: isActive ? 26 : 0
                    height: 3
                    radius: 2
                    color: Theme.primary

                    Behavior on width {
                        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                    }
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 4

                    Canvas {
                        id: navIconCanvas
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 22
                        Layout.preferredHeight: 22

                        property color strokeColor: tabItem.itemColor
                        property string kind: tabItem.modelData.iconType

                        onStrokeColorChanged: requestPaint()
                        onKindChanged: requestPaint()
                        Component.onCompleted: requestPaint()

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            ctx.strokeStyle = strokeColor
                            ctx.fillStyle = strokeColor
                            ctx.lineWidth = 2
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"

                            if (kind === "today") {
                                ctx.beginPath()
                                ctx.arc(11, 11, 7.5, 0, Math.PI * 2)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.arc(11, 11, 3, 0, Math.PI * 2)
                                ctx.fill()
                            } else if (kind === "habits") {
                                ctx.beginPath()
                                ctx.moveTo(4.5, 11.5)
                                ctx.lineTo(9, 16)
                                ctx.lineTo(17.5, 6.5)
                                ctx.stroke()
                            } else if (kind === "overview") {
                                var gap = 3
                                var size = 6
                                ctx.strokeRect(4, 4, size, size)
                                ctx.strokeRect(4 + size + gap, 4, size, size)
                                ctx.strokeRect(4, 4 + size + gap, size, size)
                                ctx.strokeRect(4 + size + gap, 4 + size + gap, size, size)
                            } else if (kind === "analytics") {
                                ctx.beginPath()
                                ctx.moveTo(5, 17)
                                ctx.lineTo(5, 12)
                                ctx.moveTo(11, 17)
                                ctx.lineTo(11, 6)
                                ctx.moveTo(17, 17)
                                ctx.lineTo(17, 9)
                                ctx.stroke()
                            } else if (kind === "settings") {
                                ctx.beginPath()
                                ctx.arc(11, 11, 3.2, 0, Math.PI * 2)
                                ctx.stroke()
                                for (var i = 0; i < 8; i++) {
                                    var a = (i * Math.PI) / 4
                                    ctx.beginPath()
                                    ctx.moveTo(11 + Math.cos(a) * 5.5, 11 + Math.sin(a) * 5.5)
                                    ctx.lineTo(11 + Math.cos(a) * 8.0, 11 + Math.sin(a) * 8.0)
                                    ctx.stroke()
                                }
                            }
                        }
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: tabItem.modelData.title
                        font.pixelSize: 11
                        font.bold: tabItem.isActive
                        color: tabItem.itemColor
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: navBar.tabSelected(tabItem.index)
                }
            }
        }
    }
}