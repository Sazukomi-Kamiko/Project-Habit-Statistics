import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import HABITKIT.qml.styles

Item {
    id: todayRoot

    property bool isEditMode: false
    property int editingHabitId: -1
    property string selectedIcon: "📚"
    property string selectedColor: "#6C8CFF"
    property string selectedCategory: "Pagi"

    readonly property var availableIcons: ["📚", "💧", "🏃", "💻", "🧘", "🛌", "🎯", "⚡"]
    readonly property var availableColors: ["#6C8CFF", "#39C98A", "#FFB547", "#FF6B7A", "#A78BFA", "#38BDF8"]
    readonly property var availableCategories: ["Pagi", "Siang", "Malam", "Kuliah"]

    function openAddModal() {
        isEditMode = false
        editingHabitId = -1
        modalNameInput.text = ""
        modalDescInput.text = ""
        selectedIcon = "📚"
        selectedColor = "#6C8CFF"
        selectedCategory = (appController && appController.habitModel && appController.habitModel.categoryFilter !== "Semua")
                           ? appController.habitModel.categoryFilter
                           : "Pagi"
        habitModalOverlay.visible = true
    }

    function openEditModal(id, name, desc, icon, color, category) {
        isEditMode = true
        editingHabitId = id
        modalNameInput.text = name
        modalDescInput.text = desc
        selectedIcon = icon.length > 0 ? icon : "📚"
        selectedColor = color.length > 0 ? color : "#6C8CFF"
        selectedCategory = category.length > 0 ? category : "Pagi"
        habitModalOverlay.visible = true
    }

    function toggleRoutineFilter(slotName) {
        if (!appController || !appController.habitModel) return
        if (appController.habitModel.categoryFilter === slotName) {
            appController.habitModel.setCategoryFilter("Semua")
        } else {
            appController.habitModel.setCategoryFilter(slotName)
        }
    }

    ListView {
        id: habitListView
        anchors.fill: parent
        anchors.leftMargin: Theme.spacingMedium
        anchors.rightMargin: Theme.spacingMedium
        topMargin: Qt.platform.os === "android" ? 24 : Theme.spacingMedium
        bottomMargin: 96
        clip: true
        spacing: 10
        model: appController ? appController.habitModel : null

        header: Item {
            width: habitListView.width
            height: dashboardHeaderCol.implicitHeight + 14

            ColumnLayout {
                id: dashboardHeaderCol
                width: parent.width
                spacing: 14

                // 1. Sapaan Pengguna, Tanggal & Tombol Tema
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Text {
                            text: appController ? appController.todayDateText : ""
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.primary
                        }

                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: appController ? appController.greetingText : "Halo, Mahasiswa"
                            font.pixelSize: 20
                            font.bold: true
                            color: Theme.textPrimary
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 42
                        Layout.preferredHeight: 42
                        radius: 14
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.border

                        Text {
                            anchors.centerIn: parent
                            text: Theme.isDark ? "☀" : "🌙"
                            font.pixelSize: 18
                            color: Theme.warning
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (appController) {
                                    appController.toggleTheme()
                                }
                            }
                        }
                    }
                }

                // 2. Kartu Progres Harian + Progress Bar + Streak Aktif
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: progressCardCol.implicitHeight + 32
                    radius: Theme.radiusLarge
                    color: Theme.surface
                    border.width: 1
                    border.color: Theme.border

                    Behavior on color { ColorAnimation { duration: 200 } }

                    ColumnLayout {
                        id: progressCardCol
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: "Progres Hari Ini"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.textSecondary
                                }

                                Text {
                                    text: appController && appController.habitModel
                                          ? (appController.habitModel.completedTodayCount + " dari "
                                             + appController.habitModel.count + " kebiasaan selesai")
                                          : "0 dari 0 kebiasaan selesai"
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: Theme.textPrimary
                                }
                            }

                            Text {
                                text: appController && appController.habitModel
                                      ? (appController.habitModel.completionPercentage + "%")
                                      : "0%"
                                font.pixelSize: 26
                                font.bold: true
                                color: (appController && appController.habitModel && appController.habitModel.completionPercentage === 100)
                                       ? Theme.success
                                       : Theme.primary
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 10
                            radius: 5
                            color: Theme.surfaceElevated

                            Rectangle {
                                height: parent.height
                                radius: 5
                                width: {
                                    var pct = (appController && appController.habitModel)
                                              ? appController.habitModel.completionPercentage
                                              : 0
                                    return Math.max(pct > 0 ? 12 : 0, parent.width * (pct / 100.0))
                                }
                                color: (appController && appController.habitModel && appController.habitModel.completionPercentage === 100)
                                       ? Theme.success
                                       : Theme.primary

                                Behavior on width {
                                    NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
                                }
                                Behavior on color {
                                    ColorAnimation { duration: 250 }
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Rectangle {
                                Layout.preferredHeight: 28
                                implicitWidth: streakRow.implicitWidth + 18
                                radius: 10
                                color: Theme.surfaceElevated

                                Row {
                                    id: streakRow
                                    anchors.centerIn: parent
                                    spacing: 5

                                    Text {
                                        text: "🔥"
                                        font.pixelSize: 12
                                    }
                                    Text {
                                        text: "Streak Terbaik: " + (appController && appController.habitModel
                                              ? appController.habitModel.bestActiveStreak : 0) + " hari"
                                        font.pixelSize: 11
                                        font.bold: true
                                        color: Theme.warning
                                    }
                                }
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: {
                                    var pct = (appController && appController.habitModel)
                                              ? appController.habitModel.completionPercentage : 0
                                    if (pct === 100 && appController.habitModel.count > 0) return "Target tuntas!"
                                    if (pct >= 50) return "Setengah jalan lagi!"
                                    return "Ayo mulai sekarang"
                                }
                                font.pixelSize: 11
                                color: Theme.textSecondary
                            }
                        }
                    }
                }

                // 3. Ringkasan Rutinitas Pagi, Siang, dan Malam
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: "Ringkasan Rutinitas"
                            font.pixelSize: 14
                            font.bold: true
                            color: Theme.textPrimary
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            visible: appController && appController.habitModel && appController.habitModel.categoryFilter !== "Semua"
                            text: "Tampilkan Semua"
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.primary

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: appController.habitModel.setCategoryFilter("Semua")
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            readonly property bool isSelected: appController && appController.habitModel && appController.habitModel.categoryFilter === "Pagi"
                            Layout.fillWidth: true
                            Layout.preferredHeight: 74
                            radius: Theme.radiusMedium
                            color: isSelected ? Theme.surfaceElevated : Theme.surface
                            border.width: isSelected ? 1.5 : 1
                            border.color: isSelected ? Theme.warning : Theme.border

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 2

                                Text { text: "🌅 Pagi"; font.pixelSize: 12; font.bold: true; color: Theme.textPrimary }
                                Text {
                                    text: appController && appController.habitModel
                                          ? (appController.habitModel.morningCompleted + "/" + appController.habitModel.morningTotal + " selesai")
                                          : "0/0 selesai"
                                    font.pixelSize: 11
                                    color: Theme.textSecondary
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: todayRoot.toggleRoutineFilter("Pagi")
                            }
                        }

                        Rectangle {
                            readonly property bool isSelected: appController && appController.habitModel && appController.habitModel.categoryFilter === "Siang"
                            Layout.fillWidth: true
                            Layout.preferredHeight: 74
                            radius: Theme.radiusMedium
                            color: isSelected ? Theme.surfaceElevated : Theme.surface
                            border.width: isSelected ? 1.5 : 1
                            border.color: isSelected ? Theme.primary : Theme.border

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 2

                                Text { text: "☀ Siang"; font.pixelSize: 12; font.bold: true; color: Theme.textPrimary }
                                Text {
                                    text: appController && appController.habitModel
                                          ? (appController.habitModel.afternoonCompleted + "/" + appController.habitModel.afternoonTotal + " selesai")
                                          : "0/0 selesai"
                                    font.pixelSize: 11
                                    color: Theme.textSecondary
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: todayRoot.toggleRoutineFilter("Siang")
                            }
                        }

                        Rectangle {
                            readonly property bool isSelected: appController && appController.habitModel && appController.habitModel.categoryFilter === "Malam"
                            Layout.fillWidth: true
                            Layout.preferredHeight: 74
                            radius: Theme.radiusMedium
                            color: isSelected ? Theme.surfaceElevated : Theme.surface
                            border.width: isSelected ? 1.5 : 1
                            border.color: isSelected ? "#A78BFA" : Theme.border

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 2

                                Text { text: "🌙 Malam"; font.pixelSize: 12; font.bold: true; color: Theme.textPrimary }
                                Text {
                                    text: appController && appController.habitModel
                                          ? (appController.habitModel.eveningCompleted + "/" + appController.habitModel.eveningTotal + " selesai")
                                          : "0/0 selesai"
                                    font.pixelSize: 11
                                    color: Theme.textSecondary
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: todayRoot.toggleRoutineFilter("Malam")
                            }
                        }
                    }
                }

                // 4. Judul Daftar Habit
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 2

                    Text {
                        text: {
                            var f = (appController && appController.habitModel) ? appController.habitModel.categoryFilter : "Semua"
                            return f === "Semua" ? "Daftar Habit Hari Ini" : ("Habit Rutinitas " + f)
                        }
                        font.pixelSize: 15
                        font.bold: true
                        color: Theme.textPrimary
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: habitListView.count + " item"
                        font.pixelSize: 12
                        color: Theme.textSecondary
                    }
                }
            }
        }

        footer: Item {
            width: habitListView.width
            height: habitListView.count === 0 ? 150 : 12

            Rectangle {
                visible: habitListView.count === 0
                anchors.fill: parent
                anchors.topMargin: 8
                radius: Theme.radiusLarge
                color: Theme.surface
                border.width: 1
                border.color: Theme.border

                ColumnLayout {
                    anchors.centerIn: parent
                    width: parent.width - 40
                    spacing: 6

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Belum ada habit di daftar ini"
                        font.pixelSize: 14
                        font.bold: true
                        color: Theme.textPrimary
                    }

                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        text: "Tekan tombol + di kanan bawah untuk menambahkan kebiasaan harian atau target kuliahmu."
                        font.pixelSize: 12
                        color: Theme.textSecondary
                    }
                }
            }
        }

        // Kartu Setiap Habit
        delegate: Rectangle {
            id: habitCard
            required property int habitId
            required property string name
            required property string description
            required property string icon
            required property string habitColor
            required property string category
            required property bool isCompletedToday
            required property int currentStreak

            width: habitListView.width
            height: 78
            radius: Theme.radiusMedium
            color: Theme.surface
            border.width: 1
            border.color: isCompletedToday ? Theme.success : Theme.border

            Behavior on border.color { ColorAnimation { duration: 180 } }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                // Badge Ikon Berwarna
                Rectangle {
                    Layout.preferredWidth: 44
                    Layout.preferredHeight: 44
                    radius: 13
                    color: habitCard.habitColor.length > 0 ? habitCard.habitColor : Theme.primary
                    opacity: habitCard.isCompletedToday ? 0.55 : 0.95

                    Text {
                        anchors.centerIn: parent
                        text: habitCard.icon.length > 0 ? habitCard.icon : "✓"
                        font.pixelSize: 20
                        color: "#FFFFFF"
                    }
                }

                // Detail Nama, Kategori & Streak
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    Text {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        text: habitCard.name
                        font.pixelSize: 14
                        font.bold: true
                        font.strikeout: habitCard.isCompletedToday
                        color: habitCard.isCompletedToday ? Theme.textSecondary : Theme.textPrimary
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            text: habitCard.category.length > 0 ? habitCard.category : "Pagi"
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.primary
                        }

                        Text {
                            text: "•"
                            font.pixelSize: 11
                            color: Theme.textSecondary
                        }

                        Text {
                            text: "🔥 " + habitCard.currentStreak + " hari"
                            font.pixelSize: 11
                            color: habitCard.currentStreak > 0 ? Theme.warning : Theme.textSecondary
                        }

                        Text {
                            visible: habitCard.description.length > 0
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: "• " + habitCard.description
                            font.pixelSize: 11
                            color: Theme.textSecondary
                        }
                    }
                }

                // Tombol Edit Cepat (Ikon Pensil Vektor Canvas — bebas kotak silang)
                Rectangle {
                    Layout.preferredWidth: 34
                    Layout.preferredHeight: 34
                    radius: 10
                    color: Theme.surfaceElevated

                    Canvas {
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        property color strokeColor: Theme.textSecondary
                        onStrokeColorChanged: requestPaint()
                        Component.onCompleted: requestPaint()

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            ctx.strokeStyle = strokeColor
                            ctx.lineWidth = 1.8
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"

                            ctx.beginPath()
                            ctx.moveTo(11.5, 2.5)
                            ctx.lineTo(13.5, 4.5)
                            ctx.lineTo(5.5, 12.5)
                            ctx.lineTo(2.5, 13.5)
                            ctx.lineTo(3.5, 10.5)
                            ctx.closePath()
                            ctx.stroke()
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: todayRoot.openEditModal(
                            habitCard.habitId,
                            habitCard.name,
                            habitCard.description,
                            habitCard.icon,
                            habitCard.habitColor,
                            habitCard.category
                        )
                    }
                }

                // Tombol Centang Besar
                Rectangle {
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: 42
                    radius: 13
                    color: habitCard.isCompletedToday ? Theme.success : Theme.surfaceElevated
                    border.width: 1.5
                    border.color: habitCard.isCompletedToday ? Theme.success : Theme.border

                    Behavior on color { ColorAnimation { duration: 180 } }

                    Text {
                        anchors.centerIn: parent
                        text: habitCard.isCompletedToday ? "✓" : ""
                        font.pixelSize: 20
                        font.bold: true
                        color: "#FFFFFF"
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (appController && appController.habitModel) {
                                appController.habitModel.toggleToday(habitCard.habitId)
                            }
                        }
                    }
                }
            }
        }
    }

    // Floating Action Button (+ Tambah Habit)
    Rectangle {
        id: fabButton
        width: 56
        height: 56
        radius: 18
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 18
        anchors.bottomMargin: 18
        color: Theme.primary

        Text {
            anchors.centerIn: parent
            text: "+"
            font.pixelSize: 28
            font.bold: true
            color: "#FFFFFF"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: todayRoot.openAddModal()
        }
    }

    // Modal Tambah / Edit Habit
    Rectangle {
        id: habitModalOverlay
        anchors.fill: parent
        color: "#B0000000"
        visible: false
        z: 20

        MouseArea {
            anchors.fill: parent
            onClicked: habitModalOverlay.visible = false
        }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 36
            implicitHeight: modalContentCol.implicitHeight + 36
            radius: Theme.radiusLarge
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: modalContentCol
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: todayRoot.isEditMode ? "Edit Habit" : "Tambah Habit Baru"
                        font.pixelSize: 17
                        font.bold: true
                        color: Theme.textPrimary
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        visible: todayRoot.isEditMode
                        Layout.preferredWidth: 56
                        Layout.preferredHeight: 28
                        radius: 8
                        color: "#3A2028"

                        Text {
                            anchors.centerIn: parent
                            text: "Hapus"
                            font.pixelSize: 11
                            font.bold: true
                            color: "#FF6B7A"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (appController && appController.habitModel && todayRoot.editingHabitId > 0) {
                                    appController.habitModel.deleteHabit(todayRoot.editingHabitId)
                                }
                                habitModalOverlay.visible = false
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    radius: 11
                    color: Theme.surfaceElevated
                    border.width: 1
                    border.color: Theme.border

                    TextField {
                        id: modalNameInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        placeholderText: "Nama habit (mis. Review Materi Kuliah)"
                        placeholderTextColor: Theme.textSecondary
                        color: Theme.textPrimary
                        font.pixelSize: 13
                        background: Item {}
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 11
                    color: Theme.surfaceElevated
                    border.width: 1
                    border.color: Theme.border

                    TextField {
                        id: modalDescInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        placeholderText: "Catatan singkat (opsional, mis. 30 menit)"
                        placeholderTextColor: Theme.textSecondary
                        color: Theme.textPrimary
                        font.pixelSize: 12
                        background: Item {}
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: "Waktu Rutinitas"
                        font.pixelSize: 12
                        font.bold: true
                        color: Theme.textSecondary
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: todayRoot.availableCategories

                            Rectangle {
                                required property string modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: 34
                                radius: 10
                                color: todayRoot.selectedCategory === modelData ? Theme.primary : Theme.surfaceElevated

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: todayRoot.selectedCategory === modelData ? "#FFFFFF" : Theme.textSecondary
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: todayRoot.selectedCategory = modelData
                                }
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: "Pilih Ikon"
                        font.pixelSize: 12
                        font.bold: true
                        color: Theme.textSecondary
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: todayRoot.availableIcons

                            Rectangle {
                                required property string modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: 36
                                radius: 10
                                color: todayRoot.selectedIcon === modelData ? Theme.surfaceElevated : "transparent"
                                border.width: todayRoot.selectedIcon === modelData ? 1.5 : 1
                                border.color: todayRoot.selectedIcon === modelData ? Theme.primary : Theme.border

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData
                                    font.pixelSize: 17
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: todayRoot.selectedIcon = modelData
                                }
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: "Pilih Warna"
                        font.pixelSize: 12
                        font.bold: true
                        color: Theme.textSecondary
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Repeater {
                            model: todayRoot.availableColors

                            Rectangle {
                                required property string modelData
                                Layout.preferredWidth: 32
                                Layout.preferredHeight: 32
                                radius: 16
                                color: modelData
                                border.width: todayRoot.selectedColor === modelData ? 3 : 0
                                border.color: "#FFFFFF"

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: todayRoot.selectedColor = modelData
                                }
                            }
                        }

                        Item { Layout.fillWidth: true }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 6
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 11
                        color: Theme.surfaceElevated

                        Text {
                            anchors.centerIn: parent
                            text: "Batal"
                            font.bold: true
                            color: Theme.textSecondary
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: habitModalOverlay.visible = false
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 11
                        color: Theme.primary

                        Text {
                            anchors.centerIn: parent
                            text: todayRoot.isEditMode ? "Simpan Perubahan" : "Tambah Habit"
                            font.bold: true
                            color: "#FFFFFF"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                var title = modalNameInput.text.trim()
                                if (title.length === 0 || !appController || !appController.habitModel) {
                                    return
                                }

                                if (todayRoot.isEditMode) {
                                    appController.habitModel.updateHabit(
                                        todayRoot.editingHabitId,
                                        title,
                                        modalDescInput.text.trim(),
                                        todayRoot.selectedIcon,
                                        todayRoot.selectedColor,
                                        1,
                                        7,
                                        "1,2,3,4,5,6,7",
                                        todayRoot.selectedCategory,
                                        ""
                                    )
                                } else {
                                    appController.habitModel.addHabit(
                                        title,
                                        modalDescInput.text.trim(),
                                        todayRoot.selectedIcon,
                                        todayRoot.selectedColor,
                                        1,
                                        7,
                                        "1,2,3,4,5,6,7",
                                        todayRoot.selectedCategory,
                                        ""
                                    )
                                }
                                habitModalOverlay.visible = false
                            }
                        }
                    }
                }
            }
        }
    }
}