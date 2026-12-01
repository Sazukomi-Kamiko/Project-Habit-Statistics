import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import HABITKIT.qml.styles

Item {
    id: habitsRoot

    // Sub-tab aktif: 0 = Template Kampus, 1 = Absen Guard, 2 = Deadline & Fokus
    property int subTabIndex: 0
    property string toastText: ""

    // State Pomodoro Timer
    property bool isBreakMode: false
    property int secondsLeft: 25 * 60
    property bool timerRunning: false

    // State Modal Tambah Matkul & Deadline
    property int selectedMeetings: 14
    property int selectedDueDays: 3

    function showToast(msg) {
        toastText = msg
        toastBanner.visible = true
        toastTimer.restart()
    }

    function formatClock(totalSec) {
        var m = Math.floor(totalSec / 60)
        var s = totalSec % 60
        return (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s
    }

    Timer {
        id: toastTimer
        interval: 2600
        onTriggered: toastBanner.visible = false
    }

    Timer {
        id: pomodoroTimer
        interval: 1000
        repeat: true
        running: habitsRoot.timerRunning
        onTriggered: {
            if (habitsRoot.secondsLeft > 0) {
                habitsRoot.secondsLeft -= 1
            } else {
                habitsRoot.timerRunning = false
                habitsRoot.isBreakMode = !habitsRoot.isBreakMode
                habitsRoot.secondsLeft = habitsRoot.isBreakMode ? (5 * 60) : (25 * 60)
                habitsRoot.showToast(habitsRoot.isBreakMode
                                     ? "Sesi fokus selesai! Istirahat 5 menit dulu."
                                     : "Istirahat selesai! Siap lanjut fokus 25 menit.")
            }
        }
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
                text: "Hub Mahasiswa"
                font.pixelSize: 21
                font.bold: true
                color: Theme.textPrimary
            }

            Text {
                text: "Template kampus, jatah bolos 75% UAS, & fokus nugas"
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
                        { label: "Template" },
                        { label: "Absen Guard" },
                        { label: "Deadline" }
                    ]

                    Rectangle {
                        required property int index
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 10
                        color: habitsRoot.subTabIndex === index ? Theme.primary : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            font.pixelSize: 12
                            font.bold: true
                            color: habitsRoot.subTabIndex === index ? "#FFFFFF" : Theme.textSecondary
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: habitsRoot.subTabIndex = index
                        }
                    }
                }
            }
        }

        // Konten 3 Sub-Tab
        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: habitsRoot.subTabIndex

            // =====================================================
            // SUB-TAB 0: TEMPLATE KAMPUS (1-KLIK)
            // =====================================================
            ListView {
                id: templateList
                clip: true
                spacing: 10
                model: [
                    {
                        key: "uts_uas",
                        icon: "🎯",
                        color: "#FF6B7A",
                        title: "Mode Minggu UTS / UAS",
                        desc: "Latihan soal 1 paket, review ringkasan materi, dan tidur sebelum jam 23.00."
                    },
                    {
                        key: "skripsi",
                        icon: "💻",
                        color: "#6C8CFF",
                        title: "Pejuang Skripsi",
                        desc: "Tulis minimal 300 kata, baca 2 jurnal referensi, dan backup file rutin."
                    },
                    {
                        key: "organisasi",
                        icon: "⚡",
                        color: "#FFB547",
                        title: "Anak Organisasi & Kepanitiaan",
                        desc: "Cek jadwal rapat & kuliah, cicil tugas 30 menit, dan minum air 2 liter."
                    },
                    {
                        key: "sleep_fix",
                        icon: "🛌",
                        color: "#A78BFA",
                        title: "Perbaiki Jam Tidur Mahasiswa",
                        desc: "Matahari pagi 10 menit, stop kopi sore, dan jauhkan HP sebelum tidur."
                    }
                ]

                delegate: Rectangle {
                    required property var modelData
                    width: templateList.width
                    implicitHeight: tplCol.implicitHeight + 28
                    radius: Theme.radiusLarge
                    color: Theme.surface
                    border.width: 1
                    border.color: Theme.border

                    ColumnLayout {
                        id: tplCol
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            Rectangle {
                                Layout.preferredWidth: 44
                                Layout.preferredHeight: 44
                                radius: 13
                                color: modelData.color

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.icon
                                    font.pixelSize: 20
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 3

                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.title
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: Theme.textPrimary
                                }

                                Text {
                                    Layout.fillWidth: true
                                    wrapMode: Text.WordWrap
                                    text: modelData.desc
                                    font.pixelSize: 12
                                    color: Theme.textSecondary
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 36
                            radius: 10
                            color: Theme.surfaceElevated
                            border.width: 1
                            border.color: Theme.border

                            Text {
                                anchors.centerIn: parent
                                text: "+ Pasang 3 Habit ke Halaman Today"
                                font.pixelSize: 12
                                font.bold: true
                                color: Theme.primary
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (appController && appController.studentController) {
                                        var added = appController.studentController.applyCampusTemplate(modelData.key)
                                        habitsRoot.showToast(added + " habit \"" + modelData.title + "\" ditambahkan ke Today!")
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // =====================================================
            // SUB-TAB 1: ABSEN GUARD (JATAH BOLOS 75% UAS)
            // =====================================================
            ColumnLayout {
                spacing: 10

                // Baris Info & Tombol Tambah Matkul
                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: "Syarat UAS minimal hadir 75%"
                        font.pixelSize: 12
                        color: Theme.textSecondary
                    }

                    Rectangle {
                        Layout.preferredWidth: 124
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
                                courseNameInput.text = ""
                                habitsRoot.selectedMeetings = 14
                                courseModal.visible = true
                            }
                        }
                    }
                }

                ListView {
                    id: courseList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 10
                    model: appController && appController.studentController
                           ? appController.studentController.courses
                           : []

                    footer: Item {
                        width: courseList.width
                        height: courseList.count === 0 ? 150 : 12

                        Rectangle {
                            visible: courseList.count === 0
                            anchors.fill: parent
                            radius: Theme.radiusLarge
                            color: Theme.surface
                            border.width: 1
                            border.color: Theme.border

                            ColumnLayout {
                                anchors.centerIn: parent
                                width: parent.width - 36
                                spacing: 6

                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: "Belum ada mata kuliah"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: Theme.textPrimary
                                }
                                Text {
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.WordWrap
                                    text: "Tambahkan mata kuliahmu untuk memantau jatah absen otomatis sebelum menyentuh batas 75% UAS."
                                    font.pixelSize: 12
                                    color: Theme.textSecondary
                                }
                            }
                        }
                    }

                    delegate: Rectangle {
                        required property var modelData
                        readonly property color badgeColor: modelData.statusLevel === "safe"
                                                            ? Theme.success
                                                            : (modelData.statusLevel === "warning" ? Theme.warning : "#FF6B7A")

                        width: courseList.width
                        implicitHeight: courseCol.implicitHeight + 26
                        radius: Theme.radiusLarge
                        color: Theme.surface
                        border.width: 1
                        border.color: badgeColor

                        ColumnLayout {
                            id: courseCol
                            anchors.fill: parent
                            anchors.margins: 13
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
                                        text: modelData.name
                                        font.pixelSize: 14
                                        font.bold: true
                                        color: Theme.textPrimary
                                    }

                                    Text {
                                        text: modelData.statusText
                                        font.pixelSize: 11
                                        font.bold: true
                                        color: badgeColor
                                    }
                                }

                                Text {
                                    text: modelData.attendancePct + "%"
                                    font.pixelSize: 18
                                    font.bold: true
                                    color: badgeColor
                                }
                            }

                            // Progress Bar Kehadiran
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 8
                                radius: 4
                                color: Theme.surfaceElevated

                                Rectangle {
                                    height: parent.height
                                    radius: 4
                                    width: parent.width * (modelData.attendancePct / 100.0)
                                    color: badgeColor
                                    Behavior on width { NumberAnimation { duration: 220 } }
                                }
                            }

                            // Kontrol Absen (- / +) & Hapus
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Text {
                                    text: "Absen: " + modelData.absentCount + " / maks " + modelData.maxAllowedAbsent + " (" + modelData.totalMeetings + "x)"
                                    font.pixelSize: 11
                                    color: Theme.textSecondary
                                }

                                Item { Layout.fillWidth: true }

                                Rectangle {
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 30
                                    radius: 8
                                    color: Theme.surfaceElevated

                                    Text {
                                        anchors.centerIn: parent
                                        text: "-"
                                        font.pixelSize: 16
                                        font.bold: true
                                        color: Theme.textPrimary
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: appController.studentController.changeAbsent(
                                            modelData.courseId, modelData.absentCount, -1, modelData.totalMeetings
                                        )
                                    }
                                }

                                Rectangle {
                                    Layout.preferredWidth: 32
                                    Layout.preferredHeight: 30
                                    radius: 8
                                    color: Theme.surfaceElevated

                                    Text {
                                        anchors.centerIn: parent
                                        text: "+"
                                        font.pixelSize: 16
                                        font.bold: true
                                        color: "#FF6B7A"
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: appController.studentController.changeAbsent(
                                            modelData.courseId, modelData.absentCount, 1, modelData.totalMeetings
                                        )
                                    }
                                }

                                Rectangle {
                                    Layout.preferredWidth: 48
                                    Layout.preferredHeight: 30
                                    radius: 8
                                    color: "#3A2028"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "Hapus"
                                        font.pixelSize: 10
                                        font.bold: true
                                        color: "#FF6B7A"
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: appController.studentController.deleteCourse(modelData.courseId)
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // =====================================================
            // SUB-TAB 2: DEADLINE RADAR & TIMER FOKUS POMODORO
            // =====================================================
            ColumnLayout {
                spacing: 10

                // Kartu Timer Fokus Pomodoro
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: pomoRow.implicitHeight + 24
                    radius: Theme.radiusLarge
                    color: Theme.surface
                    border.width: 1
                    border.color: habitsRoot.timerRunning ? Theme.primary : Theme.border

                    RowLayout {
                        id: pomoRow
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 10

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: habitsRoot.isBreakMode ? "☕ Mode Istirahat" : "⏱ Timer Fokus Nugas"
                                font.pixelSize: 12
                                font.bold: true
                                color: habitsRoot.isBreakMode ? Theme.success : Theme.primary
                            }

                            Text {
                                text: habitsRoot.formatClock(habitsRoot.secondsLeft)
                                font.pixelSize: 28
                                font.bold: true
                                color: Theme.textPrimary
                            }
                        }

                        Rectangle {
                            Layout.preferredWidth: 74
                            Layout.preferredHeight: 38
                            radius: 10
                            color: habitsRoot.timerRunning ? Theme.warning : Theme.primary

                            Text {
                                anchors.centerIn: parent
                                text: habitsRoot.timerRunning ? "Jeda" : "Mulai"
                                font.pixelSize: 12
                                font.bold: true
                                color: "#FFFFFF"
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: habitsRoot.timerRunning = !habitsRoot.timerRunning
                            }
                        }

                        Rectangle {
                            Layout.preferredWidth: 56
                            Layout.preferredHeight: 38
                            radius: 10
                            color: Theme.surfaceElevated

                            Text {
                                anchors.centerIn: parent
                                text: "Reset"
                                font.pixelSize: 12
                                font.bold: true
                                color: Theme.textSecondary
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    habitsRoot.timerRunning = false
                                    habitsRoot.isBreakMode = false
                                    habitsRoot.secondsLeft = 25 * 60
                                }
                            }
                        }
                    }
                }

                // Header Daftar Deadline
                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: "Deadline Tugas (" + (appController && appController.studentController
                              ? appController.studentController.pendingDeadlineCount : 0) + " aktif)"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.textPrimary
                    }

                    Rectangle {
                        Layout.preferredWidth: 112
                        Layout.preferredHeight: 34
                        radius: 10
                        color: Theme.primary

                        Text {
                            anchors.centerIn: parent
                            text: "+ Deadline"
                            font.pixelSize: 12
                            font.bold: true
                            color: "#FFFFFF"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                deadlineTitleInput.text = ""
                                deadlineCourseInput.text = ""
                                habitsRoot.selectedDueDays = 3
                                deadlineModal.visible = true
                            }
                        }
                    }
                }

                // Daftar Deadline dari SQLite
                ListView {
                    id: deadlineList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 8
                    model: appController && appController.studentController
                           ? appController.studentController.deadlines
                           : []

                    footer: Item {
                        width: deadlineList.width
                        height: deadlineList.count === 0 ? 130 : 12

                        Rectangle {
                            visible: deadlineList.count === 0
                            anchors.fill: parent
                            radius: Theme.radiusLarge
                            color: Theme.surface
                            border.width: 1
                            border.color: Theme.border

                            ColumnLayout {
                                anchors.centerIn: parent
                                width: parent.width - 36
                                spacing: 5

                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: "Tidak ada deadline aktif"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: Theme.textPrimary
                                }
                                Text {
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.WordWrap
                                    text: "Catat tugas kuliah, laporan praktikum, atau proyek di sini supaya tidak lupa mepet pengumpulan."
                                    font.pixelSize: 12
                                    color: Theme.textSecondary
                                }
                            }
                        }
                    }

                    delegate: Rectangle {
                        required property var modelData
                        readonly property color urgColor: modelData.urgency === "done"
                                                          ? Theme.success
                                                          : (modelData.urgency === "urgent"
                                                             ? "#FF6B7A"
                                                             : (modelData.urgency === "warning" ? Theme.warning : Theme.primary))

                        width: deadlineList.width
                        height: 68
                        radius: Theme.radiusMedium
                        color: Theme.surface
                        border.width: 1
                        border.color: modelData.isDone ? Theme.border : urgColor

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 11
                            spacing: 10

                            // Checkbox Selesai
                            Rectangle {
                                Layout.preferredWidth: 32
                                Layout.preferredHeight: 32
                                radius: 9
                                color: modelData.isDone ? Theme.success : Theme.surfaceElevated
                                border.width: 1
                                border.color: modelData.isDone ? Theme.success : Theme.border

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.isDone ? "✓" : ""
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: "#FFFFFF"
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: appController.studentController.toggleDeadline(modelData.deadlineId)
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
                                    font.strikeout: modelData.isDone
                                    color: modelData.isDone ? Theme.textSecondary : Theme.textPrimary
                                }

                                Text {
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                    text: modelData.courseName + " • " + modelData.dueDate
                                    font.pixelSize: 11
                                    color: Theme.textSecondary
                                }
                            }

                            // Badge Hitung Mundur
                            Rectangle {
                                Layout.preferredHeight: 26
                                implicitWidth: badgeLbl.implicitWidth + 14
                                radius: 8
                                color: Theme.surfaceElevated

                                Text {
                                    id: badgeLbl
                                    anchors.centerIn: parent
                                    text: modelData.badgeText
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: urgColor
                                }
                            }

                            // Hapus
                            Rectangle {
                                Layout.preferredWidth: 28
                                Layout.preferredHeight: 28
                                radius: 8
                                color: "#3A2028"

                                Text {
                                    anchors.centerIn: parent
                                    text: "×"
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#FF6B7A"
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: appController.studentController.deleteDeadline(modelData.deadlineId)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Toast Konfirmasi
    Rectangle {
        id: toastBanner
        visible: false
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 16
        width: parent.width - 36
        height: 44
        radius: 12
        color: Theme.success
        z: 30

        Text {
            anchors.centerIn: parent
            width: parent.width - 24
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: habitsRoot.toastText
            font.pixelSize: 12
            font.bold: true
            color: "#FFFFFF"
        }
    }

    // Modal Tambah Mata Kuliah (Absen Guard)
    Rectangle {
        id: courseModal
        anchors.fill: parent
        color: "#B0000000"
        visible: false
        z: 25

        MouseArea {
            anchors.fill: parent
            onClicked: courseModal.visible = false
        }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 40
            implicitHeight: cModalCol.implicitHeight + 32
            radius: Theme.radiusLarge
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: cModalCol
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                Text {
                    text: "Tambah Mata Kuliah"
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
                        id: courseNameInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        placeholderText: "Nama matkul (mis. Algoritma & Pemrograman)"
                        placeholderTextColor: Theme.textSecondary
                        color: Theme.textPrimary
                        font.pixelSize: 13
                        background: Item {}
                    }
                }

                Text {
                    text: "Total Pertemuan Per Semester"
                    font.pixelSize: 12
                    font.bold: true
                    color: Theme.textSecondary
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: [12, 14, 16]

                        Rectangle {
                            required property int modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 36
                            radius: 10
                            color: habitsRoot.selectedMeetings === modelData ? Theme.primary : Theme.surfaceElevated

                            Text {
                                anchors.centerIn: parent
                                text: modelData + "x"
                                font.pixelSize: 12
                                font.bold: true
                                color: habitsRoot.selectedMeetings === modelData ? "#FFFFFF" : Theme.textSecondary
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: habitsRoot.selectedMeetings = modelData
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

                        Text {
                            anchors.centerIn: parent
                            text: "Batal"
                            font.bold: true
                            color: Theme.textSecondary
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: courseModal.visible = false
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: Theme.primary

                        Text {
                            anchors.centerIn: parent
                            text: "Simpan"
                            font.bold: true
                            color: "#FFFFFF"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (courseNameInput.text.trim().length > 0 && appController && appController.studentController) {
                                    appController.studentController.addCourse(courseNameInput.text.trim(), habitsRoot.selectedMeetings)
                                    courseModal.visible = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Modal Tambah Deadline Tugas
    Rectangle {
        id: deadlineModal
        anchors.fill: parent
        color: "#B0000000"
        visible: false
        z: 25

        MouseArea {
            anchors.fill: parent
            onClicked: deadlineModal.visible = false
        }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 40
            implicitHeight: dModalCol.implicitHeight + 32
            radius: Theme.radiusLarge
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: dModalCol
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                Text {
                    text: "Tambah Deadline Tugas"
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
                        id: deadlineTitleInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        placeholderText: "Nama tugas (mis. Laporan Praktikum 4)"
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
                        id: deadlineCourseInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        placeholderText: "Mata kuliah (opsional)"
                        placeholderTextColor: Theme.textSecondary
                        color: Theme.textPrimary
                        font.pixelSize: 13
                        background: Item {}
                    }
                }

                Text {
                    text: "Tenggat Waktu Pengumpulan"
                    font.pixelSize: 12
                    font.bold: true
                    color: Theme.textSecondary
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        model: [
                            { label: "Hari Ini", days: 0 },
                            { label: "Besok", days: 1 },
                            { label: "3 Hari", days: 3 },
                            { label: "7 Hari", days: 7 }
                        ]

                        Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 34
                            radius: 9
                            color: habitsRoot.selectedDueDays === modelData.days ? Theme.primary : Theme.surfaceElevated

                            Text {
                                anchors.centerIn: parent
                                text: modelData.label
                                font.pixelSize: 11
                                font.bold: true
                                color: habitsRoot.selectedDueDays === modelData.days ? "#FFFFFF" : Theme.textSecondary
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: habitsRoot.selectedDueDays = modelData.days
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

                        Text {
                            anchors.centerIn: parent
                            text: "Batal"
                            font.bold: true
                            color: Theme.textSecondary
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: deadlineModal.visible = false
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: Theme.primary

                        Text {
                            anchors.centerIn: parent
                            text: "Simpan"
                            font.bold: true
                            color: "#FFFFFF"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (deadlineTitleInput.text.trim().length > 0 && appController && appController.studentController) {
                                    appController.studentController.addDeadlineDays(
                                        deadlineTitleInput.text.trim(),
                                        deadlineCourseInput.text.trim(),
                                        habitsRoot.selectedDueDays
                                    )
                                    deadlineModal.visible = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}