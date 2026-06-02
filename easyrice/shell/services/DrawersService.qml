pragma Singleton
import QtQuick

QtObject {
    id: root

    property bool launcherOpen: false
    property bool dashboardOpen: false
    property bool notificationsOpen: false

    function toggleLauncher() {
        launcherOpen = !launcherOpen;
        if (launcherOpen) {
            dashboardOpen = false;
            notificationsOpen = false;
        }
    }

    function toggleDashboard() {
        dashboardOpen = !dashboardOpen;
        if (dashboardOpen) {
            launcherOpen = false;
            notificationsOpen = false;
        }
    }

    function toggleNotifications() {
        notificationsOpen = !notificationsOpen;
        if (notificationsOpen) {
            launcherOpen = false;
            dashboardOpen = false;
        }
    }

    function closeAll() {
        launcherOpen = false;
        dashboardOpen = false;
        notificationsOpen = false;
    }
}
