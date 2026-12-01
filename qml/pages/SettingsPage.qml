import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import HABITKIT.qml.styles

Item {
    id: settingsRoot

    property string toastText: ""
    property bool toastIsError: false

    function showToast(msg, isError) {
        toastText = msg
        toastIsError = !!isError
        toastBanner.visible = true
        toastTimer.restart()
    }

    function initialLetter(nameStr) {
        if (!nameStr || nameStr.trim().length === 0) return "M"
        return nameStr.trim().charAt(0).toUpperCase()
    }

    Timer {
        id: toastTimer
        interval: 2800
        onTriggered: toastBanner.visible = false
    }

    Flickable {
        anchors.fill: parent
        anchors.leftMargin: Theme.spacingMedium
        anchors.rightMargin: Theme.spacingMedium
        topMargin: Qt.platform.os === "android" ? 24 : Theme.spacingMedium
        bottomMargin: 28
        clip: true
        contentWidth: width
        contentHeight: settingsCol.implicitHeight + 24

        ColumnLayout {
            id: settingsCol
            width: parent.width
            spacing: 14

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: Theme.tr("settings_title")
                    font.pixelSize: 21
                    font.bold: true
                    color: Theme.textPrimary
                }
                Text {
                    text: Theme.tr("settings_subtitle")
                    font.pixelSize: 12
                    color: Theme.textSecondary
                }
            }

            // 1. Kartu Profil Mahasiswa
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: profileRow.implicitHeight + 28
                radius: Theme.radiusLarge
                color: Theme.surface
                border.width: 1
                border.color: Theme.border

                RowLayout {
                    id: profileRow
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 52
                        Layout.preferredHeight: 52
                        radius: 26
                        color: Theme.primary

                        Text {
                            anchors.centerIn: parent
                            text: settingsRoot.initialLetter(appController ? appController.userName : "M")
                            font.pixelSize: 22
                            font.bold: true
                            color: "#FFFFFF"
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: appController ? appController.userName : Theme.tr("hello_student")
                            font.pixelSize: 16
                            font.bold: true
                            color: Theme.textPrimary
                        }
                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: appController
                                  ? (appController.userMajor + " • " + Theme.tr("semester_prefix") + " " + appController.userSemester)
                                  : ""
                            font.pixelSize: 12
                            color: Theme.textSecondary
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 64
                        Layout.preferredHeight: 34
                        radius: 10
                        color: Theme.surfaceElevated
                        border.width: 1
                        border.color: Theme.border

                        Text {
                            anchors.centerIn: parent
                            text: Theme.tr("edit")
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.primary
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (appController) {
                                    nameInput.text = appController.userName
                                    majorInput.text = appController.userMajor
                                    semesterInput.text = appController.userSemester
                                }
                                profileModal.visible = true
                            }
                        }
                    }
                }
            }

            // 2. Kartu Tampilan & Preferensi
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: prefCol.implicitHeight + 28
                radius: Theme.radiusLarge
                color: Theme.surface
                border.width: 1
                border.color: Theme.border

                ColumnLayout {
                    id: prefCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    Text {
                        text: Theme.tr("appearance_pref")
                        font.pixelSize: 14
                        font.bold: true
                        color: Theme.textPrimary
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                text: Theme.isDark ? Theme.tr("dark_mode_active") : Theme.tr("light_mode_active")
                                font.pixelSize: 13
                                font.bold: true
                                color: Theme.textPrimary
                            }
                            Text {
                                text: Theme.tr("theme_saved_hint")
                                font.pixelSize: 11
                                color: Theme.textSecondary
                            }
                        }

                        Rectangle {
                            Layout.preferredWidth: 52
                            Layout.preferredHeight: 28
                            radius: 14
                            color: Theme.isDark ? Theme.primary : Theme.surfaceElevated
                            border.width: 1
                            border.color: Theme.isDark ? Theme.primary : Theme.border

                            Rectangle {
                                width: 22
                                height: 22
                                radius: 11
                                anchors.verticalCenter: parent.verticalCenter
                                x: Theme.isDark ? (parent.width - width - 3) : 3
                                color: "#FFFFFF"
                                Behavior on x { NumberAnimation { duration: 160 } }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: if (appController) appController.toggleTheme()
                            }
                        }
                    }

                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.border }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                text: Theme.tr("daily_reminder")
                                font.pixelSize: 13
                                font.bold: true
                                color: Theme.textPrimary
                            }
                            Text {
                                text: Theme.tr("reminder_desc")
                                font.pixelSize: 11
                                color: Theme.textSecondary
                            }
                        }

                        Rectangle {
                            readonly property bool notifOn: appController ? appController.notificationsEnabled : true
                            Layout.preferredWidth: 52
                            Layout.preferredHeight: 28
                            radius: 14
                            color: notifOn ? Theme.success : Theme.surfaceElevated
                            border.width: 1
                            border.color: notifOn ? Theme.success : Theme.border

                            Rectangle {
                                width: 22
                                height: 22
                                radius: 11
                                anchors.verticalCenter: parent.verticalCenter
                                x: parent.notifOn ? (parent.width - width - 3) : 3
                                color: "#FFFFFF"
                                Behavior on x { NumberAnimation { duration: 160 } }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (appController) {
                                        appController.setNotificationsEnabled(!appController.notificationsEnabled)
                                    }
                                }
                            }
                        }
                    }

                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.border }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                text: Theme.tr("app_language")
                                font.pixelSize: 13
                                font.bold: true
                                color: Theme.textPrimary
                            }
                            Text {
                                text: Theme.tr("language_desc")
                                font.pixelSize: 11
                                color: Theme.textSecondary
                            }
                        }

                        RowLayout {
                            spacing: 6

                            Rectangle {
                                readonly property bool isId: appController ? (appController.language !== "en") : true
                                Layout.preferredWidth: 44
                                Layout.preferredHeight: 30
                                radius: 8
                                color: isId ? Theme.primary : Theme.surfaceElevated

                                Text {
                                    anchors.centerIn: parent
                                    text: "ID"
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: parent.isId ? "#FFFFFF" : Theme.textSecondary
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: if (appController) appController.setLanguage("id")
                                }
                            }

                            Rectangle {
                                readonly property bool isEn: appController ? (appController.language === "en") : false
                                Layout.preferredWidth: 44
                                Layout.preferredHeight: 30
                                radius: 8
                                color: isEn ? Theme.primary : Theme.surfaceElevated

                                Text {
                                    anchors.centerIn: parent
                                    text: "EN"
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: parent.isEn ? "#FFFFFF" : Theme.textSecondary
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: if (appController) appController.setLanguage("en")
                                }
                            }
                        }
                    }
                }
            }

            // 3. Kartu Backup, Restore, & Reset Database SQLite
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: dbCol.implicitHeight + 28
                radius: Theme.radiusLarge
                color: Theme.surface
                border.width: 1
                border.color: Theme.border

                ColumnLayout {
                    id: dbCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10

                    Text {
                        text: Theme.tr("db_backup_title")
                        font.pixelSize: 14
                        font.bold: true
                        color: Theme.textPrimary
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: pathInfoCol.implicitHeight + 16
                        radius: 10
                        color: Theme.surfaceElevated

                        ColumnLayout {
                            id: pathInfoCol
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 4

                            Text {
                                Layout.fillWidth: true
                                elide: Text.ElideMiddle
                                text: Theme.tr("db_file_label") + ": " + (appController ? appController.databasePath : "-")
                                font.pixelSize: 10
                                color: Theme.textSecondary
                            }
                            Text {
                                Layout.fillWidth: true
                                elide: Text.ElideMiddle
                                text: Theme.tr("latest_backup_label") + ": " + (appController ? appController.latestBackupName : "-")
                                font.pixelSize: 11
                                font.bold: true
                                color: Theme.primary
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 11
                        color: Theme.primary

                        Text {
                            anchors.centerIn: parent
                            text: Theme.tr("backup_now_btn")
                            font.pixelSize: 13
                            font.bold: true
                            color: "#FFFFFF"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (appController) {
                                    var res = appController.backupDatabaseNow()
                                    settingsRoot.showToast(res, res.indexOf("Gagal") === 0)
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 11
                        color: Theme.surfaceElevated
                        border.width: 1
                        border.color: Theme.border

                        Text {
                            anchors.centerIn: parent
                            text: Theme.tr("restore_latest_btn")
                            font.pixelSize: 13
                            font.bold: true
                            color: Theme.textPrimary
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: restoreConfirmModal.visible = true
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 11
                        color: "#3A2028"
                        border.width: 1
                        border.color: "#FF6B7A"

                        Text {
                            anchors.centerIn: parent
                            text: Theme.tr("reset_all_btn")
                            font.pixelSize: 13
                            font.bold: true
                            color: "#FF6B7A"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: resetConfirmModal.visible = true
                        }
                    }
                }
            }

            // 4. Info Aplikasi
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: aboutCol.implicitHeight + 24
                radius: Theme.radiusLarge
                color: Theme.surface
                border.width: 1
                border.color: Theme.border

                ColumnLayout {
                    id: aboutCol
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 3

                    Text {
                        text: Theme.tr("app_edition")
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.textPrimary
                    }
                    Text {
                        text: Theme.tr("app_stack_desc")
                        font.pixelSize: 11
                        color: Theme.textSecondary
                    }
                }
            }
        }
    }

    Rectangle {
        id: toastBanner
        visible: false
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 16
        width: parent.width - 36
        height: 44
        radius: 12
        color: settingsRoot.toastIsError ? "#D94356" : Theme.success
        z: 30

        Text {
            anchors.centerIn: parent
            width: parent.width - 24
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: settingsRoot.toastText
            font.pixelSize: 12
            font.bold: true
            color: "#FFFFFF"
        }
    }

    // MODAL 1: EDIT PROFIL MAHASISWA
    Rectangle {
        id: profileModal
        anchors.fill: parent
        color: "#B0000000"
        visible: false
        z: 25

        MouseArea { anchors.fill: parent; onClicked: profileModal.visible = false }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 40
            implicitHeight: profModalCol.implicitHeight + 32
            radius: Theme.radiusLarge
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: profModalCol
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10

                Text {
                    text: Theme.tr("edit_profile_title")
                    font.pixelSize: 16
                    font.bold: true
                    color: Theme.textPrimary
                }

                Text { text: Theme.tr("nickname_label"); font.pixelSize: 12; color: Theme.textSecondary }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 10
                    color: Theme.surfaceElevated
                    border.width: 1
                    border.color: Theme.border

                    TextField {
                        id: nameInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        placeholderText: Theme.tr("nickname_ph")
                        placeholderTextColor: Theme.textSecondary
                        color: Theme.textPrimary
                        font.pixelSize: 13
                        background: Item {}
                    }
                }

                Text { text: Theme.tr("major_label"); font.pixelSize: 12; color: Theme.textSecondary }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 10
                    color: Theme.surfaceElevated
                    border.width: 1
                    border.color: Theme.border

                    TextField {
                        id: majorInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        placeholderText: Theme.tr("major_ph")
                        placeholderTextColor: Theme.textSecondary
                        color: Theme.textPrimary
                        font.pixelSize: 13
                        background: Item {}
                    }
                }

                Text { text: Theme.tr("semester_label"); font.pixelSize: 12; color: Theme.textSecondary }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 42
                    radius: 10
                    color: Theme.surfaceElevated
                    border.width: 1
                    border.color: Theme.border

                    TextField {
                        id: semesterInput
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        inputMethodHints: Qt.ImhDigitsOnly
                        placeholderText: Theme.tr("semester_ph")
                        placeholderTextColor: Theme.textSecondary
                        color: Theme.textPrimary
                        font.pixelSize: 13
                        background: Item {}
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 4
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: Theme.surfaceElevated
                        Text { anchors.centerIn: parent; text: Theme.tr("cancel"); font.bold: true; color: Theme.textSecondary }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: profileModal.visible = false }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: Theme.primary
                        Text { anchors.centerIn: parent; text: Theme.tr("save"); font.bold: true; color: "#FFFFFF" }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (appController) {
                                    appController.saveProfile(nameInput.text, majorInput.text, semesterInput.text)
                                    profileModal.visible = false
                                    settingsRoot.showToast(Theme.tr("profile_updated_toast"), false)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // MODAL 2: KONFIRMASI RESTORE BACKUP
    Rectangle {
        id: restoreConfirmModal
        anchors.fill: parent
        color: "#B0000000"
        visible: false
        z: 25

        MouseArea { anchors.fill: parent; onClicked: restoreConfirmModal.visible = false }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 44
            implicitHeight: restCol.implicitHeight + 32
            radius: Theme.radiusLarge
            color: Theme.surface
            border.width: 1
            border.color: Theme.border

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: restCol
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                Text {
                    text: Theme.tr("restore_title")
                    font.pixelSize: 16
                    font.bold: true
                    color: Theme.textPrimary
                }
                Text {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: Theme.trFmt("restore_desc_fmt", appController ? appController.latestBackupName : "-")
                    font.pixelSize: 12
                    color: Theme.textSecondary
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: Theme.surfaceElevated
                        Text { anchors.centerIn: parent; text: Theme.tr("cancel"); font.bold: true; color: Theme.textSecondary }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: restoreConfirmModal.visible = false }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: Theme.primary
                        Text { anchors.centerIn: parent; text: Theme.tr("yes_restore"); font.bold: true; color: "#FFFFFF" }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                restoreConfirmModal.visible = false
                                if (appController) {
                                    var msg = appController.restoreLatestBackupNow()
                                    settingsRoot.showToast(msg, msg.indexOf("Belum") === 0)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // MODAL 3: KONFIRMASI RESET SEMUA DATA
    Rectangle {
        id: resetConfirmModal
        anchors.fill: parent
        color: "#B0000000"
        visible: false
        z: 25

        MouseArea { anchors.fill: parent; onClicked: resetConfirmModal.visible = false }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 44
            implicitHeight: resetCol.implicitHeight + 32
            radius: Theme.radiusLarge
            color: Theme.surface
            border.width: 1
            border.color: "#FF6B7A"

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: resetCol
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                Text {
                    text: Theme.tr("reset_title")
                    font.pixelSize: 16
                    font.bold: true
                    color: "#FF6B7A"
                }
                Text {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: Theme.tr("reset_desc")
                    font.pixelSize: 12
                    color: Theme.textSecondary
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: Theme.surfaceElevated
                        Text { anchors.centerIn: parent; text: Theme.tr("cancel"); font.bold: true; color: Theme.textSecondary }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: resetConfirmModal.visible = false }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        radius: 10
                        color: "#D94356"
                        Text { anchors.centerIn: parent; text: Theme.tr("delete_all"); font.bold: true; color: "#FFFFFF" }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                resetConfirmModal.visible = false
                                if (appController && appController.resetAllDataNow()) {
                                    settingsRoot.showToast(Theme.tr("reset_done_toast"), false)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}