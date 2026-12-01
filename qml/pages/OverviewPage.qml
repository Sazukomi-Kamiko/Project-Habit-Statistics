import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import HABITKIT.qml.styles

Item {
    id: overviewRoot

    property string selectedDateInfo: "Ketuk kotak tanggal mana pun untuk melihat jumlah habit selesai."

    function heatColor(level) {
        if (level === 1) return "#2C4A7C"
        if (level === 2) return "#3E6BB8"
        if (level === 3) return "#5682F5"
        if (level >= 4) return Theme.success
        return Theme.surfaceElevated
    }

    ListView {
        id: monthListView
        anchors.fill: parent
        anchors.leftMargin: Theme.spacingMedium
        anchors.rightMargin: Theme.spacingMedium
        topMargin: Qt.platform.os === "android" ? 24 : Theme.spacingMedium
        bottomMargin: 24
        clip: true
        spacing: 12
        model: appController && appController.studentController
               ? appController.studentController.yearMonthsData
               : []

        header: Item {
            width: monthListView.width
            height: overviewHeaderCol.implicitHeight + 14

            ColumnLayout {
                id: overviewHeaderCol
                width: parent.width
                spacing: 12

                // Header Judul & Pemilihan Tahun
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: "Year Overview"
                            font.pixelSize: 21
                            font.bold: true
                            color: Theme.textPrimary
                        }
                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: "Peta konsistensi kebiasaan sepanjang tahun"
                            font.pixelSize: 12
                            color: Theme.textSecondary
                        }
                    }

                    // Selector Tahun (< 2026 >)
                    Rectangle {
                        Layout.preferredWidth: 114
                        Layout.preferredHeight: 38
                        radius: 12
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.border

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 4
                            spacing: 2

                            Rectangle {
                                Layout.preferredWidth: 28
                                Layout.fillHeight: true
                                radius: 8
                                color: Theme.surfaceElevated

                                Text {
                                    anchors.centerIn: parent
                                    text: "<"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: Theme.textPrimary
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: if (appController && appController.studentController) appController.studentController.changeYear(-1)
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: appController && appController.studentController
                                      ? appController.studentController.selectedYear
                                      : "2026"
                                font.pixelSize: 13
                                font.bold: true
                                color: Theme.primary
                            }

                            Rectangle {
                                Layout.preferredWidth: 28
                                Layout.fillHeight: true
                                radius: 8
                                color: Theme.surfaceElevated

                                Text {
                                    anchors.centerIn: parent
                                    text: ">"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: Theme.textPrimary
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: if (appController && appController.studentController) appController.studentController.changeYear(1)
                                }
                            }
                        }
                    }
                }

                // 3 Kartu Ringkasan Tahunan
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 68
                        radius: Theme.radiusMedium
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.border

                        ColumnLayout {
                            anchors.centerIn: parent
                            width: parent.width - 8
                            spacing: 2
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: appController && appController.studentController
                                      ? appController.studentController.yearTotalCompletions : 0
                                font.pixelSize: 18
                                font.bold: true
                                color: Theme.primary
                            }
                            Text {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: "Total Centang"
                                font.pixelSize: 11
                                color: Theme.textSecondary
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 68
                        radius: Theme.radiusMedium
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.border

                        ColumnLayout {
                            anchors.centerIn: parent
                            width: parent.width - 8
                            spacing: 2
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: appController && appController.studentController
                                      ? appController.studentController.yearActiveDays : 0
                                font.pixelSize: 18
                                font.bold: true
                                color: Theme.success
                            }
                            Text {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: "Hari Aktif"
                                font.pixelSize: 11
                                color: Theme.textSecondary
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 68
                        radius: Theme.radiusMedium
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.border

                        ColumnLayout {
                            anchors.centerIn: parent
                            width: parent.width - 8
                            spacing: 2
                            Text {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: appController && appController.studentController
                                      ? appController.studentController.bestMonthName : "-"
                                font.pixelSize: 14
                                font.bold: true
                                color: Theme.warning
                            }
                            Text {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: "Bulan Terbaik"
                                font.pixelSize: 11
                                color: Theme.textSecondary
                            }
                        }
                    }
                }

                // Banner Detail Tanggal Terpilih & Legenda Warna
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: infoBannerCol.implicitHeight + 20
                    radius: Theme.radiusMedium
                    color: Theme.surface
                    border.width: 1
                    border.color: Theme.border

                    ColumnLayout {
                        id: infoBannerCol
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        Text {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            text: overviewRoot.selectedDateInfo
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.textPrimary
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Text {
                                text: "Intensitas:"
                                font.pixelSize: 11
                                color: Theme.textSecondary
                            }

                            Repeater {
                                model: [0, 1, 2, 3, 4]
                                Rectangle {
                                    required property int modelData
                                    Layout.preferredWidth: 14
                                    Layout.preferredHeight: 14
                                    radius: 4
                                    color: overviewRoot.heatColor(modelData)
                                    border.width: 1
                                    border.color: Theme.border
                                }
                            }

                            Text {
                                text: "(Kosong - Tuntas)"
                                font.pixelSize: 11
                                color: Theme.textSecondary
                            }

                            Item { Layout.fillWidth: true }
                        }
                    }
                }
            }
        }

        // Kartu Heatmap Per Bulan (12 Bulan)
        delegate: Rectangle {
            required property var modelData
            width: monthListView.width
            implicitHeight: monthCardCol.implicitHeight + 24
            radius: Theme.radiusLarge
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            ColumnLayout {
                id: monthCardCol
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: modelData.monthName
                        font.pixelSize: 14
                        font.bold: true
                        color: Theme.textPrimary
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: modelData.monthCompletions + " selesai"
                        font.pixelSize: 11
                        font.bold: true
                        color: modelData.monthCompletions > 0 ? Theme.success : Theme.textSecondary
                    }
                }

                // Grid 11 Kolom dengan ukuran kotak responsif mengikuti lebar layar HP
                Grid {
                    id: dayGrid
                    Layout.fillWidth: true
                    columns: 11
                    spacing: 4

                    readonly property real cellSize: Math.max(20, Math.floor((width - (columns - 1) * spacing) / columns))

                    Repeater {
                        model: modelData.days

                        Rectangle {
                            required property var modelData
                            width: dayGrid.cellSize
                            height: dayGrid.cellSize
                            radius: 6
                            color: overviewRoot.heatColor(modelData.level)
                            border.width: modelData.isToday ? 2 : 1
                            border.color: modelData.isToday ? Theme.warning : Theme.border

                            Text {
                                anchors.centerIn: parent
                                text: modelData.dayNum
                                font.pixelSize: 10
                                font.bold: modelData.level > 0 || modelData.isToday
                                color: modelData.level > 0 ? "#FFFFFF" : Theme.textSecondary
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    overviewRoot.selectedDateInfo =
                                        "📅 " + modelData.dateStr + " — " + modelData.count + " habit diselesaikan"
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}