pragma Singleton
import QtQuick

QtObject {
    id: theme

    property bool isDark: appController ? appController.isDarkMode : true
    readonly property string currentLang: appController ? appController.language : "id"
    readonly property bool isEnglish: currentLang === "en"

    // Palet Warna Dark Mode & Light Mode HABITKIT
    readonly property color background: isDark ? "#101827" : "#F5F7FB"
    readonly property color surface: isDark ? "#1B2638" : "#FFFFFF"
    readonly property color surfaceElevated: isDark ? "#24324A" : "#EEF2F9"
    readonly property color border: isDark ? "#2A3952" : "#E2E8F0"
    readonly property color primary: isDark ? "#6C8CFF" : "#4569E8"
    readonly property color success: isDark ? "#39C98A" : "#20A675"
    readonly property color warning: "#FFB547"
    readonly property color textPrimary: isDark ? "#F4F6FA" : "#182235"
    readonly property color textSecondary: isDark ? "#9AA7BA" : "#7C8799"

    // Spacing & Radius standar
    readonly property int radiusSmall: 10
    readonly property int radiusMedium: 16
    readonly property int radiusLarge: 22
    readonly property int spacingSmall: 8
    readonly property int spacingMedium: 16
    readonly property int spacingLarge: 24

    readonly property var _id: ({
        "nav_today": "Today",
        "nav_habits": "Habits",
        "nav_overview": "Overview",
        "nav_analytics": "Analytics",
        "nav_settings": "Settings",
        "hello_student": "Halo, Mahasiswa",
        "today_progress": "Progres Hari Ini",
        "habits_completed_fmt": "%1 dari %2 kebiasaan selesai",
        "best_streak_fmt": "Streak Terbaik: %1 hari",
        "days_suffix": "hari",
        "target_done": "Target tuntas!",
        "halfway_there": "Setengah jalan lagi!",
        "start_now": "Ayo mulai sekarang",
        "routine_summary": "Ringkasan Rutinitas",
        "show_all": "Tampilkan Semua",
        "morning": "Pagi",
        "afternoon": "Siang",
        "evening": "Malam",
        "college": "Kuliah",
        "completed_slot_fmt": "%1/%2 selesai",
        "today_habit_list": "Daftar Habit Hari Ini",
        "routine_habit_fmt": "Habit Rutinitas %1",
        "items_suffix": "item",
        "empty_habits_title": "Belum ada habit di daftar ini",
        "empty_habits_desc": "Tekan tombol + di kanan bawah untuk menambahkan kebiasaan harian atau target kuliahmu.",
        "edit_habit": "Edit Habit",
        "add_new_habit": "Tambah Habit Baru",
        "delete": "Hapus",
        "habit_name_ph": "Nama habit (mis. Review Materi Kuliah)",
        "habit_desc_ph": "Catatan singkat (opsional, mis. 30 menit)",
        "routine_time": "Waktu Rutinitas",
        "choose_icon": "Pilih Ikon",
        "choose_color": "Pilih Warna",
        "cancel": "Batal",
        "save_changes": "Simpan Perubahan",
        "add_habit_btn": "Tambah Habit",
        "overview_title": "Year Overview",
        "overview_subtitle": "Peta konsistensi kebiasaan sepanjang tahun",
        "total_checkins": "Total Centang",
        "active_days": "Hari Aktif",
        "best_month": "Bulan Terbaik",
        "select_date_hint": "Ketuk kotak tanggal mana pun untuk melihat jumlah habit selesai.",
        "intensity_label": "Intensitas:",
        "intensity_range": "(Kosong - Tuntas)",
        "month_done_fmt": "%1 selesai",
        "date_detail_fmt": "%1 — %2 habit diselesaikan",
        "settings_title": "Pengaturan",
        "settings_subtitle": "Profil mahasiswa, tampilan permanen, & backup SQLite",
        "semester_prefix": "Semester",
        "edit": "Edit",
        "appearance_pref": "Tampilan & Preferensi",
        "dark_mode_active": "Dark Mode Aktif",
        "light_mode_active": "Light Mode Aktif",
        "theme_saved_hint": "Tersimpan otomatis saat aplikasi dibuka ulang",
        "daily_reminder": "Pengingat Harian",
        "reminder_desc": "Aktifkan status pengingat kebiasaan & deadline",
        "app_language": "Bahasa Aplikasi",
        "language_desc": "Bahasa antarmuka, sapaan, & tanggal",
        "db_backup_title": "Database & Backup SQLite",
        "db_file_label": "File DB",
        "latest_backup_label": "Backup Terakhir",
        "backup_now_btn": "Backup Database Sekarang",
        "restore_latest_btn": "Restore dari Backup Terakhir",
        "reset_all_btn": "Reset Semua Data Aplikasi",
        "app_edition": "HABITKIT • Student Edition v1.0",
        "app_stack_desc": "Dibangun dengan C++17, Qt 6 Quick/QML, & SQLite Offline-First.",
        "edit_profile_title": "Edit Profil Mahasiswa",
        "nickname_label": "Nama Panggilan",
        "nickname_ph": "Misal: Raka",
        "major_label": "Jurusan / Program Studi",
        "major_ph": "Misal: Teknik Informatika",
        "semester_label": "Semester Saat Ini",
        "semester_ph": "Misal: 3",
        "save": "Simpan",
        "profile_updated_toast": "Profil mahasiswa diperbarui!",
        "restore_title": "Pulihkan Database?",
        "restore_desc_fmt": "Data saat ini akan diganti dengan file backup terakhir (%1). Lanjutkan?",
        "yes_restore": "Ya, Pulihkan",
        "reset_title": "Reset Semua Data?",
        "reset_desc": "Seluruh habit, riwayat centang, absen kuliah, deadline, pengeluaran kost, dan simulasi IP akan dihapus permanen.",
        "delete_all": "Hapus Semua",
        "reset_done_toast": "Semua data aplikasi berhasil direset."
    })

    readonly property var _en: ({
        "nav_today": "Today",
        "nav_habits": "Habits",
        "nav_overview": "Overview",
        "nav_analytics": "Analytics",
        "nav_settings": "Settings",
        "hello_student": "Hello, Student",
        "today_progress": "Today's Progress",
        "habits_completed_fmt": "%1 of %2 habits completed",
        "best_streak_fmt": "Best Streak: %1 days",
        "days_suffix": "days",
        "target_done": "All targets done!",
        "halfway_there": "Halfway there!",
        "start_now": "Let's start today",
        "routine_summary": "Routine Summary",
        "show_all": "Show All",
        "morning": "Morning",
        "afternoon": "Afternoon",
        "evening": "Evening",
        "college": "Study",
        "completed_slot_fmt": "%1/%2 done",
        "today_habit_list": "Today's Habits",
        "routine_habit_fmt": "%1 Routine Habits",
        "items_suffix": "items",
        "empty_habits_title": "No habits in this list yet",
        "empty_habits_desc": "Tap the + button at the bottom right to add daily habits or study targets.",
        "edit_habit": "Edit Habit",
        "add_new_habit": "Add New Habit",
        "delete": "Delete",
        "habit_name_ph": "Habit name (e.g. Review Lecture Notes)",
        "habit_desc_ph": "Short note (optional, e.g. 30 minutes)",
        "routine_time": "Routine Slot",
        "choose_icon": "Choose Icon",
        "choose_color": "Choose Color",
        "cancel": "Cancel",
        "save_changes": "Save Changes",
        "add_habit_btn": "Add Habit",
        "overview_title": "Year Overview",
        "overview_subtitle": "Habit consistency map across the year",
        "total_checkins": "Total Check-ins",
        "active_days": "Active Days",
        "best_month": "Best Month",
        "select_date_hint": "Tap any date box to see completed habits for that day.",
        "intensity_label": "Intensity:",
        "intensity_range": "(None - Full)",
        "month_done_fmt": "%1 done",
        "date_detail_fmt": "%1 — %2 habits completed",
        "settings_title": "Settings",
        "settings_subtitle": "Student profile, persistent theme, & SQLite backup",
        "semester_prefix": "Semester",
        "edit": "Edit",
        "appearance_pref": "Appearance & Preferences",
        "dark_mode_active": "Dark Mode Active",
        "light_mode_active": "Light Mode Active",
        "theme_saved_hint": "Automatically saved when reopening the app",
        "daily_reminder": "Daily Reminders",
        "reminder_desc": "Enable reminder status for habits & deadlines",
        "app_language": "App Language",
        "language_desc": "Interface language, greeting, & date",
        "db_backup_title": "SQLite Database & Backup",
        "db_file_label": "DB File",
        "latest_backup_label": "Latest Backup",
        "backup_now_btn": "Backup Database Now",
        "restore_latest_btn": "Restore from Latest Backup",
        "reset_all_btn": "Reset All App Data",
        "app_edition": "HABITKIT • Student Edition v1.0",
        "app_stack_desc": "Built with C++17, Qt 6 Quick/QML, & Offline-First SQLite.",
        "edit_profile_title": "Edit Student Profile",
        "nickname_label": "Nickname",
        "nickname_ph": "e.g. Raka",
        "major_label": "Major / Study Program",
        "major_ph": "e.g. Computer Science",
        "semester_label": "Current Semester",
        "semester_ph": "e.g. 3",
        "save": "Save",
        "profile_updated_toast": "Student profile updated!",
        "restore_title": "Restore Database?",
        "restore_desc_fmt": "Current data will be replaced with the latest backup file (%1). Continue?",
        "yes_restore": "Yes, Restore",
        "reset_title": "Reset All Data?",
        "reset_desc": "All habits, check-in history, attendance, deadlines, dorm expenses, and GPA simulations will be permanently deleted.",
        "delete_all": "Delete All",
        "reset_done_toast": "All app data has been reset."
    })

    function tr(key) {
        var lang = appController ? appController.language : "id"
        var map = (lang === "en") ? _en : _id
        if (map && map[key] !== undefined) {
            return String(map[key])
        }
        return String(key)
    }

    function trFmt(key, a, b) {
        var out = tr(key)
        if (a !== undefined) out = out.replace("%1", String(a))
        if (b !== undefined) out = out.replace("%2", String(b))
        return out
    }

    function categoryLabel(cat) {
        var lang = appController ? appController.language : "id"
        if (lang !== "en") return cat
        if (cat === "Pagi") return "Morning"
        if (cat === "Siang") return "Afternoon"
        if (cat === "Malam") return "Evening"
        if (cat === "Kuliah") return "Study"
        return cat
    }
}