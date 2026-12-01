import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import HABITKIT.qml.styles

Item {
    id: analyticsRoot

    // Sub-tab aktif: 0 = Statistik, 1 = Dompet Kos, 2 = Simulasi IP
    property int subTabIndex: 0

    // State Modal Pengeluaran Kost
    property string selectedExpenseCategory: "Makan"
    readonly property var expenseCategories: ["Makan", "Ngopi", "Transport", "Tugas", "Kost", "Lainnya"]

    // State Modal Simulasi IP
    property int selectedCredits: 3
    property string selectedGrade: "A"
    readonly property var availableGrades: ["A", "AB", "B", "BC", "C", "D"]

    function parseRupiahDigits(rawText) {
        var cleaned = rawText.replace(/[^0-9]/g, "")
        return cleaned.length > 0 ? parseInt(cleaned, 10) : 0
    }

    function categoryIcon(cat) {
        if (cat === "Makan") return "🍜"
        if (cat === "Ngopi") return "☕"
        if (cat === "Transport") return "🛵"
        if (cat === "Tugas") return "🖨"
        if (cat === "Kost") return "🏠"
        return "🧾"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingMedium
        spacing: 12

        // Header Halaman
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                text: "Analytics & Mahasiswa"
                font.pixelSize: 21
                font.bold: true
                color: Theme.textPrimary
            }
            Text {
                text: "Statistik habit, pengeluaran kost, & simulasi IPS"
                font.pixelSize: 12
                color: Theme.textSecondary
            }
        }

        // Navigasi 3 Sub-Tab
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            radius: 13
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            RowLayout {
                anchors.fill: parent
                anchors.margins: 4
                spacing: 4

                Repeater {
                    model: [
                        { label: "Statistik" },
                        { label: "Dompet Kos" },
                        { label: "Simulasi IP" }
                    ]

                    Rectangle {
                        required property int index
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 10
                        color: analyticsRoot.subTabIndex === index ? Theme.primary : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            font.pixelSize: 12
                            font.bold: true
                            color: analyticsRoot.subTabIndex === index ? "#FFFFFF" : Theme.textSecondary
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: analyticsRoot.subTabIndex = index
                        }
                    }
                }
            }
        }

        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: analyticsRoot.subTabIndex

            // =====================================================
            // SUB-TAB 0: STATISTIK & GRAFIK 7 HARI TERAKHIR
            // =====================================================
            Flickable {
                clip: true
                contentWidth: width
                contentHeight: statsCol.implicitHeight + 20

                ColumnLayout {
                    id: statsCol
                    width: parent.width
                    spacing: 12

                    // 3 Kartu Metrik Utama
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 74
                            radius: Theme.radiusMedium
                            color: Theme.surface
                            border.width: 1
                            border.color: Theme.border

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 2
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: (appController && appController.studentController
                                           ? appController.studentController.weeklyRatePercent : 0) + "%"
                                    font.pixelSize: 20
                                    font.bold: true
                                    color: Theme.primary
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: "Rate 7 Hari"
                                    font.pixelSize: 11
                                    color: Theme.textSecondary
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 74
                            radius: Theme.radiusMedium
                            color: Theme.surface
                            border.width: 1
                            border.color: Theme.border

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 2
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: (appController && appController.studentController
                                           ? appController.studentController.longestStreakEver : 0) + "h"
                                    font.pixelSize: 20
                                    font.bold: true
                                    color: Theme.warning
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: "Rekor Streak"
                                    font.pixelSize: 11
                                    color: Theme.textSecondary
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 74
                            radius: Theme.radiusMedium
                            color: Theme.surface
                            border.width: 1
                            border.color: Theme.border

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 2
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: appController && appController.studentController
                                          ? appController.studentController.totalCompletionsAllTime : 0
                                    font.pixelSize: 20
                                    font.bold: true
                                    color: Theme.success
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: "Total Selesai"
                                    font.pixelSize: 11
                                    color: Theme.textSecondary
                                }
                            }
                        }
                    }

                    // Grafik Batang 7 Hari Terakhir
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 220
                        radius: Theme.radiusLarge
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.border

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 10

                            Text {
                                text: "Performa 7 Hari Terakhir"
                                font.pixelSize: 14
                                font.bold: true
                                color: Theme.textPrimary
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                spacing: 8

                                Repeater {
                                    model: appController && appController.studentController
                                           ? appController.studentController.last7DaysStats
                                           : []

                                    ColumnLayout {
                                        required property var modelData
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        spacing: 4

                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: modelData.percent + "%"
                                            font.pixelSize: 10
                                            font.bold: modelData.isToday
                                            color: modelData.isToday ? Theme.primary : Theme.textSecondary
                                        }

                                        // Wadah Batang
                                        Item {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true

                                            Rectangle {
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                anchors.bottom: parent.bottom
                                                width: Math.min(28, parent.width - 4)
                                                height: parent.height
                                                radius: 7
                                                color: Theme.surfaceElevated

                                                Rectangle {
                                                    anchors.left: parent.left
                                                    anchors.right: parent.right
                                                    anchors.bottom: parent.bottom
                                                    height: Math.max(modelData.percent > 0 ? 10 : 0, parent.height * (modelData.percent / 100.0))
                                                    radius: 7
                                                    color: modelData.percent >= 100
                                                           ? Theme.success
                                                           : (modelData.isToday ? Theme.primary : "#5682F5")

                                                    Behavior on height {
                                                        NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
                                                    }
                                                }
                                            }
                                        }

                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: modelData.dayLabel
                                            font.pixelSize: 11
                                            font.bold: modelData.isToday
                                            color: modelData.isToday ? Theme.textPrimary : Theme.textSecondary
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Kartu Insights (Paling Konsisten & Perlu Perhatian)
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: insightCol.implicitHeight + 28
                        radius: Theme.radiusLarge
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.border

                        ColumnLayout {
                            id: insightCol
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 10

                            Text {
                                text: "Insight 30 Hari Terakhir"
                                font.pixelSize: 14
                                font.bold: true
                                color: Theme.textPrimary
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: bestRow.implicitHeight + 18
                                radius: 12
                                color: Theme.surfaceElevated

                                RowLayout {
                                    id: bestRow
                                    anchors.fill: parent
                                    anchors.margins: 9
                                    spacing: 10

                                    Text { text: "🏆"; font.pixelSize: 20 }
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2
                                        Text { text: "Paling Konsisten"; font.pixelSize: 11; color: Theme.success; font.bold: true }
                                        Text {
                                            Layout.fillWidth: true
                                            elide: Text.ElideRight
                                            text: appController && appController.studentController
                                                  ? appController.studentController.mostConsistentHabit : "-"
                                            font.pixelSize: 13
                                            font.bold: true
                                            color: Theme.textPrimary
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: missRow.implicitHeight + 18
                                radius: 12
                                color: Theme.surfaceElevated

                                RowLayout {
                                    id: missRow
                                    anchors.fill: parent
                                    anchors.margins: 9
                                    spacing: 10

                                    Text { text: "⚡"; font.pixelSize: 20 }
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2
                                        Text { text: "Perlu Perhatian"; font.pixelSize: 11; color: Theme.warning; font.bold: true }
                                        Text {
                                            Layout.fillWidth: true
                                            elide: Text.ElideRight
                                            text: appController && appController.studentController
                                                  ? appController.studentController.mostMissedHabit : "-"
                                            font.pixelSize: 13
                                            font.bold: true
                                            color: Theme.textPrimary
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // =====================================================
            // SUB-TAB 1: DOMPET ANAK KOS (PENGELUARAN KOST)
            // =====================================================
            ColumnLayout {
                spacing: 10

                // Kartu Saldo & Batas Aman Jajan Harian
                Rectangle {
                    readonly property int rem: appController && appController.studentController
                                               ? appController.studentController.remainingBudget : 0
                    readonly property int todaySpent: appController && appController.studentController
                                                      ? appController.studentController.spentToday : 0
                    readonly property int safeLimit: appController && appController.studentController
                                                     ? appController.studentController.dailySafeLimit : 0
                    readonly property color statusColor: rem <= 0
                                                         ? "#FF6B7A"
                                                         : (todaySpent > safeLimit ? Theme.warning : Theme.success)

                    Layout.fillWidth: true
                    implicitHeight: walletCardCol.implicitHeight + 28
                    radius: Theme.radiusLarge
                    color: Theme.surface
                    border.width: 1
                    border.color: statusColor

                    ColumnLayout {
                        id: walletCardCol
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: "Sisa Saldo Bulanan"
                                    font.pixelSize: 11
                                    color: Theme.textSecondary
                                }
                                Text {
                                    text: appController && appController.studentController
                                          ? appController.studentController.formatRupiah(appController.studentController.remainingBudget)
                                          : "Rp0"
                                    font.pixelSize: 22
                                    font.bold: true
                                    color: statusColor
                                }
                            }

                            Rectangle {
                                Layout.preferredWidth: 96
                                Layout.preferredHeight: 34
                                radius: 10
                                color: Theme.surfaceElevated
                                border.width: 1
                                border.color: Theme.border

                                Text {
                                    anchors.centerIn: parent
                                    text: "⚙ Budget"
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: Theme.primary
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        budgetInput.text = appController && appController.studentController
                                                           ? String(appController.studentController.monthlyBudget) : "1500000"
                                        paydayInput.text = appController && appController.studentController
                                                           ? String(appController.studentController.paydayDay) : "1"
                                        budgetModal.visible = true
                                    }
                                }
                            }
                        }

                        // Grid Batas Aman Harian & Terpakai Hari Ini
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 54
                                radius: 11
                                color: Theme.surfaceElevated

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    spacing: 1
                                    Text {
                                        text: "Batas Aman / Hari"
                                        font.pixelSize: 10
                                        color: Theme.textSecondary
                                    }
                                    Text {
                                        text: appController && appController.studentController
                                              ? appController.studentController.formatRupiah(appController.studentController.dailySafeLimit)
                                              : "Rp0"
                                        font.pixelSize: 13
                                        font.bold: true
                                        color: Theme.primary
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 54
                                radius: 11
                                color: Theme.surfaceElevated

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    spacing: 1
                                    Text {
                                        text: "Terpakai Hari Ini"
                                        font.pixelSize: 10
                                        color: Theme.textSecondary
                                    }
                                    Text {
                                        text: appController && appController.studentController
                                              ? appController.studentController.formatRupiah(appController.studentController.spentToday)
                                              : "Rp0"
                                        font.pixelSize: 13
                                        font.bold: true
                                        color: (todaySpent > safeLimit && safeLimit > 0) ? "#FF6B7A" : Theme.textPrimary
                                    }
                                }
                            }
                        }

                        Text {
                            text: appController && appController.studentController
                                  ? ("Terpakai bulan ini: "
                                     + appController.studentController.formatRupiah(appController.studentController.totalSpentThisMonth)
                                     + " • " + appController.studentController.daysUntilPayday + " hari menuju kiriman tgl "
                                     + appController.studentController.paydayDay)
                                  : ""
                            font.pixelSize: 11
                            color: Theme.textSecondary
                        }
                    }
                }

                // Ringkasan Kategori Pengeluaran (Horizontal)
                RowLayout {
                    visible: appController && appController.studentController && appController.studentController.expenseCategorySummary.length > 0
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        model: appController && appController.studentController
                               ? appController.studentController.expenseCategorySummary
                               : []

                        Rectangle {
                            required property var modelData
                            Layout.preferredHeight: 28
                            implicitWidth: catChipText.implicitWidth + 16
                            radius: 9
                            color: Theme.surface
                            border.width: 1
                            border.color: Theme.border

                            Text {
                                id: catChipText
                                anchors.centerIn: parent
                                text: analyticsRoot.categoryIcon(modelData.category) + " " + modelData.category + " " + modelData.percent + "%"
                                font.pixelSize: 10
                                font.bold: true
                                color: Theme.textPrimary
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }
                }

                // Header Daftar Pengeluaran + Tombol Catat
                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: "Riwayat Pengeluaran Bulan Ini"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.textPrimary
                    }

                    Rectangle {
                        Layout.preferredWidth: 122
                        Layout.preferredHeight: 34
                        radius: 10
                        color: Theme.primary

                        Text {
                            anchors.centerIn: parent
                            text: "+ Pengeluaran"
                            font.pixelSize: 12
                            font.bold: true
                            color: "#FFFFFF"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                expenseTitleInput.text = ""
                                expenseAmountInput.text = ""
                                analyticsRoot.selectedExpenseCategory = "Makan"
                                expenseModal.visible = true
                            }
                        }
                    }
                }

                // Daftar Transaksi Pengeluaran Kost
                ListView {
                    id: expenseListView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 8
                    model: appController && appController.studentController
                           ? appController.studentController.expenses
                           : []

                    footer: Item {
                        width: expenseListView.width
                        height: expenseListView.count === 0 ? 120 : 10

                        Rectangle {
                            visible: expenseListView.count === 0
                            anchors.fill: parent
                            radius: Theme.radiusLarge
                            color: Theme.surface
                            border.width: 1
                            border.color: Theme.border

                            ColumnLayout {
                                anchors.centerIn: parent
                                width: parent.width - 36
                                spacing: 4
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: "Belum ada pengeluaran tercatat"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.textPrimary
                                }
                                Text {
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.WordWrap
                                    text: "Catat jajan makan, ngopi, print tugas, atau bayar kost biar batas jajan harian selalu terpantau."
                                    font.pixelSize: 11
                                    color: Theme.textSecondary
                                }
                            }
                        }
                    }

                    delegate: Rectangle {
                        required property var modelData
                        width: expenseListView.width
                        height: 62
                        radius: Theme.radiusMedium
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.border

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 10

                            Rectangle {
                                Layout.preferredWidth: 38
                                Layout.preferredHeight: 38
                                radius: 11
                                color: Theme.surfaceElevated

                                Text {
                                    anchors.centerIn: parent
                                    text: analyticsRoot.categoryIcon(modelData.category)
                                    font.pixelSize: 18
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                    text: modelData.title
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.textPrimary
                                }
                                Text {
                                    text: modelData.category + " • " + modelData.dateText
                                    font.pixelSize: 11
                                    color: Theme.textSecondary
                                }
                            }

                            Text {
                                text: "-" + modelData.amountText
                                font.pixelSize: 13
                                font.bold: true
                                color: "#FF6B7A"
                            }

                            Rectangle {
                                Layout.preferredWidth: 26
                                Layout.preferredHeight: 26
                                radius: 7
                                color: "#3A2028"

                                Text {
                                    anchors.centerIn: parent
                                    text: "×"
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: "#FF6B7A"
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: appController.studentController.deleteExpense(modelData.expenseId)
                                }
                            }
                        }
                    }
                }
            }

            // =====================================================
            // SUB-TAB 2: SIMULASI IP (IPS SEMESTER)
            // =====================================================
            ColumnLayout {
                spacing: 10

                // Kartu Proyeksi IPS
                Rectangle {
                    readonly property double ips: appController && appController.studentController
                                                  ? appController.studentController.projectedIps : 0.0
                    Layout.fillWidth: true
                    Layout.preferredHeight: 92
                    radius: Theme.radiusLarge
                    color: Theme.surface
                    border.width: 1
                    border.color: ips >= 3.5 ? Theme.success : (ips >= 3.0 ? Theme.primary : Theme.warning)

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3

                            Text {
                                text: "Proyeksi IPS Semester"
                                font.pixelSize: 12
                                color: Theme.textSecondary
                            }
                            Text {
                                text: {
                                    if (ips >= 3.51) return "Target Cumlaude • Pertahankan!"
                                    if (ips >= 3.00) return "Sangat Memuaskan"
                                    if (ips > 0.0) return "Perlu dongkrak nilai UAS"
                                    return "Tambahkan mata kuliahmu"
                                }
                                font.pixelSize: 13
                                font.bold: true
                                color: Theme.textPrimary
                            }
                            Text {
                                text: "Total SKS: " + (appController && appController.studentController
                                      ? appController.studentController.totalCredits : 0) + " SKS"
                                font.pixelSize: 11
                                color: Theme.textSecondary
                            }
                        }

                        Text {
                            text: ips.toFixed(2)
                            font.pixelSize: 34
                            font.bold: true
                            color: ips >= 3.5 ? Theme.success : Theme.primary
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: "Ketuk huruf nilai untuk simulasi instan"
                        font.pixelSize: 11
                        color: Theme.textSecondary
                    }

                    Rectangle {
                        Layout.preferredWidth: 120
                        Layout.preferredHeight: 34
                        radius: 10
                        color: Theme.primary

                        Text {
                            anchors.centerIn: parent
                            text: "+ Mata Kuliah"
                            font.pixelSize: 12
                            font.bold: true
                            color: "#FFFFFF"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                gpaCourseInput.text = ""
                                analyticsRoot.selectedCredits = 3
                                analyticsRoot.selectedGrade = "A"
                                gpaModal.visible = true
                            }
                        }
                    }
                }

                // Daftar Matkul Simulasi IP
                ListView {
                    id: gpaListView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 10
                    model: appController && appController.studentController
                           ? appController.studentController.gpaCourses
                           : []

                    footer: Item {
                        width: gpaListView.width
                        height: gpaListView.count === 0 ? 120 : 10

                        Rectangle {
                            visible: gpaListView.count === 0
                            anchors.fill: parent
                            radius: Theme.radiusLarge
                            color: Theme.surface
                            border.width: 1
                            border.color: Theme.border

                            ColumnLayout {
                                anchors.centerIn: parent
                                width: parent.width - 36
                                spacing: 4
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: "Belum ada mata kuliah simulasi"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.textPrimary
                                }
                                Text {
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.WordWrap
                                    text: "Masukkan matkul beserta SKS semester ini lalu uji kombinasi nilai A/AB/B untuk mencapai target IP."
                                    font.pixelSize: 11
                                    color: Theme.textSecondary
                                }
                            }
                        }
                    }

                    delegate: Rectangle {
                        id: gpaCard
                        required property var modelData
                        width: gpaListView.width
                        implicitHeight: gpaCardCol.implicitHeight + 24
                        radius: Theme.radiusMedium
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.border

                        ColumnLayout {
                            id: gpaCardCol
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text {
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
                                        text: gpaCard.modelData.name
                                        font.pixelSize: 14
                                        font.bold: true
                                        color: Theme.textPrimary
                                    }
                                    Text {
                                        text: gpaCard.modelData.credits + " SKS • Bobot " + gpaCard.modelData.gradePoint.toFixed(1)
                                        font.pixelSize: 11
                                        color: Theme.textSecondary
                                    }
                                }

                                Rectangle {
                                    Layout.preferredWidth: 28
                                    Layout.preferredHeight: 28
                                    radius: 8
                                    color: "#3A2028"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "×"
                                        font.pixelSize: 15
                                        font.bold: true
                                        color: "#FF6B7A"
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: appController.studentController.deleteGpaCourse(gpaCard.modelData.gpaId)
                                    }
                                }
                            }

                            // Pilihan Nilai Cepat Langsung di Kartu
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 5

                                Repeater {
                                    model: analyticsRoot.availableGrades

                                    Rectangle {
                                        required property string modelData
                                        readonly property bool isPicked: gpaCard.modelData.grade === modelData
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 30
                                        radius: 8
                                        color: isPicked ? Theme.primary : Theme.surfaceElevated

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData
                                            font.pixelSize: 11
                                            font.bold: true
                                            color: isPicked ? "#FFFFFF" : Theme.textSecondary
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: appController.studentController.updateGpaGrade(gpaCard.modelData.gpaId, modelData)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // =====================================================
    // MODAL 1: ATUR BUDGET BULANAN & TANGGAL KIRIMAN
    // =====================================================
    Rectangle {
        id: budgetModal
        anchors.fill: parent
        color: "#B0000000"
        visible: false
        z: 25

        MouseArea { anchors.fill: parent; onClicked: budgetModal.visible = false }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 40
            implicitHeight: bModalCol.implicitHeight + 32
            radius: Theme.radiusLarge
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: bModalCol
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                Text {
                    text: "Atur Dompet Anak Kos"
                    font.pixelSize: 16
                    font.bold: true
                    color: Theme.textPrimary
                }

                Text { text: "Anggaran Bulanan (Rp)"; font.pixelSize: 12; color: Theme.textSecondary }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 10
                    color: Theme.surfaceElevated
                    border.width: 1
                    border.color: Theme.border

                    TextField {
                        id: budgetInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        inputMethodHints: Qt.ImhDigitsOnly
                        placeholderText: "Misal: 1500000"
                        placeholderTextColor: Theme.textSecondary
                        color: Theme.textPrimary
                        font.pixelSize: 13
                        background: Item {}
                    }
                }

                Text { text: "Tanggal Kiriman / Gajian (1 - 31)"; font.pixelSize: 12; color: Theme.textSecondary }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 10
                    color: Theme.surfaceElevated
                    border.width: 1
                    border.color: Theme.border

                    TextField {
                        id: paydayInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        inputMethodHints: Qt.ImhDigitsOnly
                        placeholderText: "Misal: 1 atau 25"
                        placeholderTextColor: Theme.textSecondary
                        color: Theme.textPrimary
                        font.pixelSize: 13
                        background: Item {}
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: Theme.surfaceElevated
                        Text { anchors.centerIn: parent; text: "Batal"; font.bold: true; color: Theme.textSecondary }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: budgetModal.visible = false }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: Theme.primary
                        Text { anchors.centerIn: parent; text: "Simpan"; font.bold: true; color: "#FFFFFF" }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                var b = analyticsRoot.parseRupiahDigits(budgetInput.text)
                                var d = analyticsRoot.parseRupiahDigits(paydayInput.text)
                                if (b > 0 && appController && appController.studentController) {
                                    appController.studentController.updateWalletConfig(b, d > 0 ? d : 1)
                                    budgetModal.visible = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // =====================================================
    // MODAL 2: CATAT PENGELUARAN KOST
    // =====================================================
    Rectangle {
        id: expenseModal
        anchors.fill: parent
        color: "#B0000000"
        visible: false
        z: 25

        MouseArea { anchors.fill: parent; onClicked: expenseModal.visible = false }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 40
            implicitHeight: eModalCol.implicitHeight + 32
            radius: Theme.radiusLarge
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: eModalCol
                anchors.fill: parent
                anchors.margins: 16
                spacing: 11

                Text {
                    text: "Catat Pengeluaran Kost"
                    font.pixelSize: 16
                    font.bold: true
                    color: Theme.textPrimary
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 10
                    color: Theme.surfaceElevated
                    border.width: 1
                    border.color: Theme.border

                    TextField {
                        id: expenseTitleInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        placeholderText: "Keterangan (mis. Nasi Lalapan / Token Listrik)"
                        placeholderTextColor: Theme.textSecondary
                        color: Theme.textPrimary
                        font.pixelSize: 13
                        background: Item {}
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 10
                    color: Theme.surfaceElevated
                    border.width: 1
                    border.color: Theme.border

                    TextField {
                        id: expenseAmountInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        inputMethodHints: Qt.ImhDigitsOnly
                        placeholderText: "Nominal Rp (mis. 18000)"
                        placeholderTextColor: Theme.textSecondary
                        color: Theme.textPrimary
                        font.pixelSize: 13
                        background: Item {}
                    }
                }

                Text { text: "Kategori"; font.pixelSize: 12; font.bold: true; color: Theme.textSecondary }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 3
                    rowSpacing: 6
                    columnSpacing: 6

                    Repeater {
                        model: analyticsRoot.expenseCategories

                        Rectangle {
                            required property string modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 34
                            radius: 9
                            color: analyticsRoot.selectedExpenseCategory === modelData ? Theme.primary : Theme.surfaceElevated

                            Text {
                                anchors.centerIn: parent
                                text: analyticsRoot.categoryIcon(modelData) + " " + modelData
                                font.pixelSize: 11
                                font.bold: true
                                color: analyticsRoot.selectedExpenseCategory === modelData ? "#FFFFFF" : Theme.textSecondary
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: analyticsRoot.selectedExpenseCategory = modelData
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: Theme.surfaceElevated
                        Text { anchors.centerIn: parent; text: "Batal"; font.bold: true; color: Theme.textSecondary }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: expenseModal.visible = false }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: Theme.primary
                        Text { anchors.centerIn: parent; text: "Simpan"; font.bold: true; color: "#FFFFFF" }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                var amt = analyticsRoot.parseRupiahDigits(expenseAmountInput.text)
                                if (expenseTitleInput.text.trim().length > 0 && amt > 0 && appController && appController.studentController) {
                                    appController.studentController.addExpense(
                                        expenseTitleInput.text.trim(),
                                        analyticsRoot.selectedExpenseCategory,
                                        amt
                                    )
                                    expenseModal.visible = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // =====================================================
    // MODAL 3: TAMBAH MATA KULIAH SIMULASI IP
    // =====================================================
    Rectangle {
        id: gpaModal
        anchors.fill: parent
        color: "#B0000000"
        visible: false
        z: 25

        MouseArea { anchors.fill: parent; onClicked: gpaModal.visible = false }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 40
            implicitHeight: gModalCol.implicitHeight + 32
            radius: Theme.radiusLarge
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: gModalCol
                anchors.fill: parent
                anchors.margins: 16
                spacing: 11

                Text {
                    text: "Tambah Mata Kuliah (Simulasi IP)"
                    font.pixelSize: 15
                    font.bold: true
                    color: Theme.textPrimary
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 10
                    color: Theme.surfaceElevated
                    border.width: 1
                    border.color: Theme.border

                    TextField {
                        id: gpaCourseInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        placeholderText: "Nama mata kuliah (mis. Struktur Data)"
                        placeholderTextColor: Theme.textSecondary
                        color: Theme.textPrimary
                        font.pixelSize: 13
                        background: Item {}
                    }
                }

                Text { text: "Jumlah SKS"; font.pixelSize: 12; font.bold: true; color: Theme.textSecondary }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        model: [1, 2, 3, 4]
                        Rectangle {
                            required property int modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 34
                            radius: 9
                            color: analyticsRoot.selectedCredits === modelData ? Theme.primary : Theme.surfaceElevated

                            Text {
                                anchors.centerIn: parent
                                text: modelData + " SKS"
                                font.pixelSize: 11
                                font.bold: true
                                color: analyticsRoot.selectedCredits === modelData ? "#FFFFFF" : Theme.textSecondary
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: analyticsRoot.selectedCredits = modelData
                            }
                        }
                    }
                }

                Text { text: "Prediksi Nilai Awal"; font.pixelSize: 12; font.bold: true; color: Theme.textSecondary }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 5

                    Repeater {
                        model: analyticsRoot.availableGrades
                        Rectangle {
                            required property string modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 32
                            radius: 8
                            color: analyticsRoot.selectedGrade === modelData ? Theme.primary : Theme.surfaceElevated

                            Text {
                                anchors.centerIn: parent
                                text: modelData
                                font.pixelSize: 11
                                font.bold: true
                                color: analyticsRoot.selectedGrade === modelData ? "#FFFFFF" : Theme.textSecondary
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: analyticsRoot.selectedGrade = modelData
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: Theme.surfaceElevated
                        Text { anchors.centerIn: parent; text: "Batal"; font.bold: true; color: Theme.textSecondary }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gpaModal.visible = false }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: Theme.primary
                        Text { anchors.centerIn: parent; text: "Simpan"; font.bold: true; color: "#FFFFFF" }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (gpaCourseInput.text.trim().length > 0 && appController && appController.studentController) {
                                    appController.studentController.addGpaCourse(
                                        gpaCourseInput.text.trim(),
                                        analyticsRoot.selectedCredits,
                                        analyticsRoot.selectedGrade
                                    )
                                    gpaModal.visible = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}