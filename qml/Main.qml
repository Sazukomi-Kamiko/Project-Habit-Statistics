import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import HABITKIT.qml.styles
import HABITKIT.qml.components
import HABITKIT.qml.pages

ApplicationWindow {
    id: window
    width: 412
    height: 840
    minimumWidth: 340
    minimumHeight: 600
    visible: true
    title: "HABITKIT"
    color: Theme.background

    Behavior on color {
        ColorAnimation { duration: 200 }
    }

    Binding {
        target: Theme
        property: "isDark"
        value: appController ? appController.isDarkMode : true
    }

    Binding {
        target: Theme
        property: "isEnglish"
        value: appController ? (appController.language === "en") : false
    }

    property int activeTabIndex: 0

    StackLayout {
        anchors.fill: parent
        currentIndex: window.activeTabIndex

        TodayPage {}
        HabitsPage {}
        OverviewPage {}
        AnalyticsPage {}
        SettingsPage {}
    }

    footer: BottomNavBar {
        currentIndex: window.activeTabIndex
        onTabSelected: function(index) {
            window.activeTabIndex = index
        }
    }
}