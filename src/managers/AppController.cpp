#include "managers/AppController.h"
#include <QDate>
#include <QTime>
#include <QFileInfo>

AppController::AppController(QObject *parent)
    : QObject(parent)
{
    const bool dbReady = m_dbManager.initialize();
    loadSettingsFromDb();

    m_habitModel = new HabitModel(&m_dbManager, this);
    m_studentController = new StudentController(&m_dbManager, m_habitModel, this);

    m_statusMessage = dbReady
                          ? QStringLiteral("SQLite Siap • Penyimpanan Offline Aktif")
                          : QStringLiteral("Gagal Memuat Database SQLite");
}

void AppController::loadSettingsFromDb()
{
    m_isDarkMode = (m_dbManager.getSetting(QStringLiteral("dark_mode"), QStringLiteral("1")) == QStringLiteral("1"));
    m_notificationsEnabled = (m_dbManager.getSetting(QStringLiteral("notifications_enabled"), QStringLiteral("1")) == QStringLiteral("1"));
    m_language = m_dbManager.getSetting(QStringLiteral("language"), QStringLiteral("id"));
    m_userName = m_dbManager.getSetting(QStringLiteral("user_name"), QStringLiteral("Mahasiswa"));
    m_userMajor = m_dbManager.getSetting(QStringLiteral("user_major"), QStringLiteral("Teknik Informatika"));
    m_userSemester = m_dbManager.getSetting(QStringLiteral("user_semester"), QStringLiteral("3"));
}

void AppController::refreshAllModels()
{
    if (m_habitModel) {
        m_habitModel->refresh();
    }
    if (m_studentController) {
        m_studentController->refreshCourses();
        m_studentController->refreshDeadlines();
        m_studentController->refreshAnalytics();
        m_studentController->refreshWallet();
        m_studentController->refreshGpa();
    }
}

bool AppController::isDarkMode() const
{
    return m_isDarkMode;
}

void AppController::setIsDarkMode(bool darkMode)
{
    if (m_isDarkMode == darkMode)
        return;

    m_isDarkMode = darkMode;
    m_dbManager.setSetting(QStringLiteral("dark_mode"), darkMode ? QStringLiteral("1") : QStringLiteral("0"));
    emit isDarkModeChanged();
}

QString AppController::statusMessage() const
{
    return m_statusMessage;
}

QString AppController::greetingText() const
{
    const int hour = QTime::currentTime().hour();
    const QString displayName = m_userName.trimmed().isEmpty() ? QStringLiteral("Mahasiswa") : m_userName.trimmed();

    if (m_language == QStringLiteral("en")) {
        if (hour >= 4 && hour < 11) return QStringLiteral("Good Morning, %1").arg(displayName);
        if (hour >= 11 && hour < 15) return QStringLiteral("Good Afternoon, %1").arg(displayName);
        if (hour >= 15 && hour < 18) return QStringLiteral("Good Evening, %1").arg(displayName);
        return QStringLiteral("Good Night, %1").arg(displayName);
    }

    if (hour >= 4 && hour < 11) {
        return QStringLiteral("Selamat Pagi, %1").arg(displayName);
    } else if (hour >= 11 && hour < 15) {
        return QStringLiteral("Selamat Siang, %1").arg(displayName);
    } else if (hour >= 15 && hour < 18) {
        return QStringLiteral("Selamat Sore, %1").arg(displayName);
    }
    return QStringLiteral("Selamat Malam, %1").arg(displayName);
}

QString AppController::todayDateText() const
{
    const QDate today = QDate::currentDate();

    if (m_language == QStringLiteral("en")) {
        static const QStringList enDays = {
            QStringLiteral("Monday"), QStringLiteral("Tuesday"), QStringLiteral("Wednesday"),
            QStringLiteral("Thursday"), QStringLiteral("Friday"), QStringLiteral("Saturday"),
            QStringLiteral("Sunday")
        };
        static const QStringList enMonths = {
            QStringLiteral("January"), QStringLiteral("February"), QStringLiteral("March"),
            QStringLiteral("April"), QStringLiteral("May"), QStringLiteral("June"),
            QStringLiteral("July"), QStringLiteral("August"), QStringLiteral("September"),
            QStringLiteral("October"), QStringLiteral("November"), QStringLiteral("December")
        };
        const int dIdx = today.dayOfWeek() - 1;
        const int mIdx = today.month() - 1;
        return QStringLiteral("%1, %2 %3 %4")
            .arg((dIdx >= 0 && dIdx < enDays.size()) ? enDays.at(dIdx) : QString())
            .arg((mIdx >= 0 && mIdx < enMonths.size()) ? enMonths.at(mIdx) : QString())
            .arg(today.day())
            .arg(today.year());
    }

    static const QStringList dayNames = {
        QStringLiteral("Senin"), QStringLiteral("Selasa"), QStringLiteral("Rabu"),
        QStringLiteral("Kamis"), QStringLiteral("Jumat"), QStringLiteral("Sabtu"),
        QStringLiteral("Minggu")
    };
    static const QStringList monthNames = {
        QStringLiteral("Januari"), QStringLiteral("Februari"), QStringLiteral("Maret"),
        QStringLiteral("April"), QStringLiteral("Mei"), QStringLiteral("Juni"),
        QStringLiteral("Juli"), QStringLiteral("Agustus"), QStringLiteral("September"),
        QStringLiteral("Oktober"), QStringLiteral("November"), QStringLiteral("Desember")
    };

    const int dayIdx = today.dayOfWeek() - 1;
    const int monthIdx = today.month() - 1;

    return QStringLiteral("%1, %2 %3 %4")
        .arg((dayIdx >= 0 && dayIdx < dayNames.size()) ? dayNames.at(dayIdx) : QString())
        .arg(today.day())
        .arg((monthIdx >= 0 && monthIdx < monthNames.size()) ? monthNames.at(monthIdx) : QString())
        .arg(today.year());
}

HabitModel* AppController::habitModel() const
{
    return m_habitModel;
}

StudentController* AppController::studentController() const
{
    return m_studentController;
}

QString AppController::databasePath() const
{
    return m_dbManager.databaseFilePath();
}

QString AppController::userName() const { return m_userName; }
QString AppController::userMajor() const { return m_userMajor; }
QString AppController::userSemester() const { return m_userSemester; }
bool AppController::notificationsEnabled() const { return m_notificationsEnabled; }
QString AppController::language() const { return m_language; }
QString AppController::backupDirPath() const { return m_dbManager.backupDirectoryPath(); }
QString AppController::latestBackupName() const { return m_dbManager.latestBackupFileName(); }

void AppController::setNotificationsEnabled(bool enabled)
{
    if (m_notificationsEnabled == enabled)
        return;

    m_notificationsEnabled = enabled;
    m_dbManager.setSetting(QStringLiteral("notifications_enabled"), enabled ? QStringLiteral("1") : QStringLiteral("0"));
    emit settingsChanged();
}

void AppController::setLanguage(const QString &lang)
{
    const QString normalized = (lang.trimmed().toLower() == QStringLiteral("en")) ? QStringLiteral("en") : QStringLiteral("id");
    if (m_language == normalized)
        return;

    m_language = normalized;
    m_dbManager.setSetting(QStringLiteral("language"), m_language);
    emit settingsChanged();
    emit dateTimeChanged();
}

void AppController::toggleTheme()
{
    setIsDarkMode(!m_isDarkMode);
}

void AppController::refreshDateTime()
{
    emit dateTimeChanged();
}

bool AppController::saveProfile(const QString &name, const QString &major, const QString &semester)
{
    const QString cleanName = name.trimmed().isEmpty() ? QStringLiteral("Mahasiswa") : name.trimmed();
    const QString cleanMajor = major.trimmed().isEmpty() ? QStringLiteral("Umum") : major.trimmed();
    const QString cleanSemester = semester.trimmed().isEmpty() ? QStringLiteral("1") : semester.trimmed();

    m_userName = cleanName;
    m_userMajor = cleanMajor;
    m_userSemester = cleanSemester;

    m_dbManager.setSetting(QStringLiteral("user_name"), m_userName);
    m_dbManager.setSetting(QStringLiteral("user_major"), m_userMajor);
    m_dbManager.setSetting(QStringLiteral("user_semester"), m_userSemester);

    emit profileChanged();
    emit dateTimeChanged();
    return true;
}

QString AppController::backupDatabaseNow()
{
    QString outPath;
    if (m_dbManager.backupDatabase(&outPath)) {
        emit backupChanged();
        return QStringLiteral("Backup tersimpan: %1").arg(QFileInfo(outPath).fileName());
    }
    return QStringLiteral("Gagal membuat backup database.");
}

QString AppController::restoreLatestBackupNow()
{
    QString restoredFile;
    if (m_dbManager.restoreLatestBackup(&restoredFile)) {
        loadSettingsFromDb();
        emit isDarkModeChanged();
        emit profileChanged();
        emit settingsChanged();
        emit dateTimeChanged();
        emit backupChanged();
        refreshAllModels();
        return QStringLiteral("Data dipulihkan dari: %1").arg(restoredFile);
    }
    return QStringLiteral("Belum ada file backup untuk dipulihkan.");
}

bool AppController::resetAllDataNow()
{
    if (m_dbManager.resetAllData()) {
        refreshAllModels();
        return true;
    }
    return false;
}