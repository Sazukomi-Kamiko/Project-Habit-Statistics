#ifndef APPCONTROLLER_H
#define APPCONTROLLER_H

#include <QObject>
#include <QString>
#include "database/DatabaseManager.h"
#include "models/HabitModel.h"
#include "managers/StudentController.h"

class AppController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool isDarkMode READ isDarkMode WRITE setIsDarkMode NOTIFY isDarkModeChanged)
    Q_PROPERTY(QString statusMessage READ statusMessage NOTIFY statusMessageChanged)
    Q_PROPERTY(QString greetingText READ greetingText NOTIFY dateTimeChanged)
    Q_PROPERTY(QString todayDateText READ todayDateText NOTIFY dateTimeChanged)
    Q_PROPERTY(HabitModel* habitModel READ habitModel CONSTANT)
    Q_PROPERTY(StudentController* studentController READ studentController CONSTANT)
    Q_PROPERTY(QString databasePath READ databasePath CONSTANT)

    // Profil Mahasiswa & Preferensi
    Q_PROPERTY(QString userName READ userName NOTIFY profileChanged)
    Q_PROPERTY(QString userMajor READ userMajor NOTIFY profileChanged)
    Q_PROPERTY(QString userSemester READ userSemester NOTIFY profileChanged)
    Q_PROPERTY(bool notificationsEnabled READ notificationsEnabled WRITE setNotificationsEnabled NOTIFY settingsChanged)
    Q_PROPERTY(QString language READ language WRITE setLanguage NOTIFY settingsChanged)
    Q_PROPERTY(QString backupDirPath READ backupDirPath CONSTANT)
    Q_PROPERTY(QString latestBackupName READ latestBackupName NOTIFY backupChanged)

public:
    explicit AppController(QObject *parent = nullptr);

    bool isDarkMode() const;
    void setIsDarkMode(bool darkMode);

    QString statusMessage() const;
    QString greetingText() const;
    QString todayDateText() const;
    HabitModel* habitModel() const;
    StudentController* studentController() const;
    QString databasePath() const;

    QString userName() const;
    QString userMajor() const;
    QString userSemester() const;
    bool notificationsEnabled() const;
    Q_INVOKABLE void setNotificationsEnabled(bool enabled);
    QString language() const;
    Q_INVOKABLE void setLanguage(const QString &lang);
    QString backupDirPath() const;
    QString latestBackupName() const;

    Q_INVOKABLE void toggleTheme();
    Q_INVOKABLE void refreshDateTime();
    Q_INVOKABLE bool saveProfile(const QString &name, const QString &major, const QString &semester);
    Q_INVOKABLE QString backupDatabaseNow();
    Q_INVOKABLE QString restoreLatestBackupNow();
    Q_INVOKABLE bool resetAllDataNow();

signals:
    void isDarkModeChanged();
    void statusMessageChanged();
    void dateTimeChanged();
    void profileChanged();
    void settingsChanged();
    void backupChanged();

private:
    void loadSettingsFromDb();
    void refreshAllModels();

    bool m_isDarkMode = true;
    bool m_notificationsEnabled = true;
    QString m_language = QStringLiteral("id");
    QString m_userName = QStringLiteral("Mahasiswa");
    QString m_userMajor = QStringLiteral("Teknik Informatika");
    QString m_userSemester = QStringLiteral("3");
    QString m_statusMessage;

    DatabaseManager m_dbManager;
    HabitModel *m_habitModel = nullptr;
    StudentController *m_studentController = nullptr;
};

#endif // APPCONTROLLER_H