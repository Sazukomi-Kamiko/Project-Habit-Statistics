#include "database/DatabaseManager.h"

#include <QSqlDatabase>
#include <QSqlQuery>
#include <QSqlError>
#include <QStandardPaths>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QDate>
#include <QDateTime>
#include <QSet>
#include <QDebug>

DatabaseManager::DatabaseManager(QObject *parent)
    : QObject(parent)
    , m_connectionName(QStringLiteral("habitkit_sqlite_conn"))
{
}

DatabaseManager::~DatabaseManager()
{
    closeConnection();
}

void DatabaseManager::closeConnection()
{
    if (QSqlDatabase::contains(m_connectionName)) {
        {
            QSqlDatabase db = QSqlDatabase::database(m_connectionName);
            if (db.isOpen()) {
                db.close();
            }
        }
        QSqlDatabase::removeDatabase(m_connectionName);
    }
}

bool DatabaseManager::initialize()
{
    const QString appDataDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir dir(appDataDir);
    if (!dir.exists()) {
        dir.mkpath(QStringLiteral("."));
    }

    m_dbPath = dir.filePath(QStringLiteral("habitkit.db"));

    QSqlDatabase db = QSqlDatabase::contains(m_connectionName)
                          ? QSqlDatabase::database(m_connectionName)
                          : QSqlDatabase::addDatabase(QStringLiteral("QSQLITE"), m_connectionName);

    db.setDatabaseName(m_dbPath);

    if (!db.open()) {
        qWarning() << "Gagal membuka database SQLite:" << db.lastError().text();
        return false;
    }

    QSqlQuery pragmaQuery(db);
    pragmaQuery.exec(QStringLiteral("PRAGMA foreign_keys = ON;"));

    if (!createTables()) {
        return false;
    }

    seedInitialData();
    return true;
}

QString DatabaseManager::databaseFilePath() const
{
    return m_dbPath;
}

QString DatabaseManager::backupDirectoryPath() const
{
#ifdef Q_OS_ANDROID
    QString baseDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
#else
    QString baseDir = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    if (baseDir.isEmpty()) {
        baseDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    }
#endif
    return QDir(baseDir).filePath(QStringLiteral("HABITKIT_Backups"));
}

QString DatabaseManager::latestBackupFileName() const
{
    QDir dir(backupDirectoryPath());
    if (!dir.exists()) {
        return QStringLiteral("Belum ada backup");
    }

    const QFileInfoList files = dir.entryInfoList(
        {QStringLiteral("habitkit_backup_*.db")},
        QDir::Files,
        QDir::Time
        );

    if (files.isEmpty()) {
        return QStringLiteral("Belum ada backup");
    }

    return files.first().fileName();
}

bool DatabaseManager::backupDatabase(QString *outFilePath)
{
    if (m_dbPath.isEmpty() || !QFile::exists(m_dbPath)) {
        return false;
    }

    const QString backupDirStr = backupDirectoryPath();
    QDir dir(backupDirStr);
    if (!dir.exists() && !dir.mkpath(QStringLiteral("."))) {
        qWarning() << "Gagal membuat folder backup:" << backupDirStr;
        return false;
    }

    const QString stamp = QDateTime::currentDateTime().toString(QStringLiteral("yyyyMMdd_HHmmss"));
    const QString destPath = dir.filePath(QStringLiteral("habitkit_backup_%1.db").arg(stamp));

    closeConnection();

    if (QFile::exists(destPath)) {
        QFile::remove(destPath);
    }
    const bool copied = QFile::copy(m_dbPath, destPath);

    initialize();

    if (copied && outFilePath) {
        *outFilePath = destPath;
    }
    return copied;
}

bool DatabaseManager::restoreLatestBackup(QString *outFileName)
{
    QDir dir(backupDirectoryPath());
    if (!dir.exists()) {
        return false;
    }

    const QFileInfoList files = dir.entryInfoList(
        {QStringLiteral("habitkit_backup_*.db")},
        QDir::Files,
        QDir::Time
        );

    if (files.isEmpty()) {
        return false;
    }

    const QFileInfo latest = files.first();
    const QString srcPath = latest.absoluteFilePath();

    closeConnection();

    const QString tempOld = m_dbPath + QStringLiteral(".old");
    if (QFile::exists(tempOld)) {
        QFile::remove(tempOld);
    }
    if (QFile::exists(m_dbPath)) {
        QFile::rename(m_dbPath, tempOld);
    }

    const bool restored = QFile::copy(srcPath, m_dbPath);
    if (!restored) {
        if (QFile::exists(tempOld)) {
            QFile::rename(tempOld, m_dbPath);
        }
        initialize();
        return false;
    }

    if (QFile::exists(tempOld)) {
        QFile::remove(tempOld);
    }

    const bool reinitialized = initialize();
    if (reinitialized && outFileName) {
        *outFileName = latest.fileName();
    }
    return reinitialized;
}

bool DatabaseManager::resetAllData()
{
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);

    const QStringList clearStatements = {
        QStringLiteral("DELETE FROM habit_logs;"),
        QStringLiteral("DELETE FROM habits;"),
        QStringLiteral("DELETE FROM courses;"),
        QStringLiteral("DELETE FROM deadlines;"),
        QStringLiteral("DELETE FROM expenses;"),
        QStringLiteral("DELETE FROM gpa_courses;")
    };

    for (const QString &sql : clearStatements) {
        if (!query.exec(sql)) {
            qWarning() << "Gagal mereset tabel:" << query.lastError().text();
            return false;
        }
    }
    return true;
}

bool DatabaseManager::createTables()
{
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);

    const QStringList ddlStatements = {
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS habits ("
            "  id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "  name TEXT NOT NULL,"
            "  description TEXT DEFAULT '',"
            "  icon TEXT DEFAULT '✓',"
            "  color TEXT DEFAULT '#6C8CFF',"
            "  daily_target INTEGER DEFAULT 1,"
            "  weekly_target INTEGER DEFAULT 7,"
            "  schedule_days TEXT DEFAULT '1,2,3,4,5,6,7',"
            "  category TEXT DEFAULT 'Pagi',"
            "  reminder_time TEXT DEFAULT '',"
            "  is_archived INTEGER DEFAULT 0,"
            "  created_at TEXT NOT NULL,"
            "  updated_at TEXT NOT NULL"
            ");"
            ),
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS habit_logs ("
            "  id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "  habit_id INTEGER NOT NULL,"
            "  log_date TEXT NOT NULL,"
            "  completed_count INTEGER DEFAULT 1,"
            "  is_completed INTEGER DEFAULT 1,"
            "  note TEXT DEFAULT '',"
            "  created_at TEXT NOT NULL,"
            "  UNIQUE(habit_id, log_date),"
            "  FOREIGN KEY(habit_id) REFERENCES habits(id) ON DELETE CASCADE"
            ");"
            ),
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS routines ("
            "  id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "  name TEXT NOT NULL,"
            "  category TEXT NOT NULL,"
            "  scheduled_time TEXT DEFAULT '07:00',"
            "  description TEXT DEFAULT '',"
            "  sort_order INTEGER DEFAULT 0,"
            "  created_at TEXT NOT NULL,"
            "  updated_at TEXT NOT NULL"
            ");"
            ),
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS routine_items ("
            "  id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "  routine_id INTEGER NOT NULL,"
            "  habit_id INTEGER,"
            "  custom_title TEXT DEFAULT '',"
            "  item_time TEXT DEFAULT '',"
            "  duration_minutes INTEGER DEFAULT 15,"
            "  sort_order INTEGER DEFAULT 0,"
            "  created_at TEXT NOT NULL,"
            "  FOREIGN KEY(routine_id) REFERENCES routines(id) ON DELETE CASCADE,"
            "  FOREIGN KEY(habit_id) REFERENCES habits(id) ON DELETE SET NULL"
            ");"
            ),
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS habit_templates ("
            "  id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "  template_group TEXT NOT NULL,"
            "  habit_name TEXT NOT NULL,"
            "  description TEXT DEFAULT '',"
            "  icon TEXT DEFAULT '★',"
            "  color TEXT DEFAULT '#6C8CFF',"
            "  category TEXT DEFAULT 'Pagi',"
            "  daily_target INTEGER DEFAULT 1,"
            "  weekly_target INTEGER DEFAULT 7,"
            "  schedule_days TEXT DEFAULT '1,2,3,4,5,6,7'"
            ");"
            ),
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS user_settings ("
            "  setting_key TEXT PRIMARY KEY,"
            "  setting_value TEXT NOT NULL,"
            "  updated_at TEXT NOT NULL"
            ");"
            ),
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS reminders ("
            "  id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "  habit_id INTEGER NOT NULL,"
            "  reminder_time TEXT NOT NULL,"
            "  days_of_week TEXT DEFAULT '1,2,3,4,5,6,7',"
            "  is_enabled INTEGER DEFAULT 1,"
            "  created_at TEXT NOT NULL,"
            "  FOREIGN KEY(habit_id) REFERENCES habits(id) ON DELETE CASCADE"
            ");"
            ),
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS courses ("
            "  id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "  name TEXT NOT NULL,"
            "  total_meetings INTEGER DEFAULT 14,"
            "  absent_count INTEGER DEFAULT 0,"
            "  created_at TEXT NOT NULL"
            ");"
            ),
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS deadlines ("
            "  id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "  title TEXT NOT NULL,"
            "  course_name TEXT DEFAULT '',"
            "  due_date TEXT NOT NULL,"
            "  is_done INTEGER DEFAULT 0,"
            "  created_at TEXT NOT NULL"
            ");"
            ),
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS expenses ("
            "  id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "  title TEXT NOT NULL,"
            "  category TEXT DEFAULT 'Makan',"
            "  amount INTEGER NOT NULL,"
            "  expense_date TEXT NOT NULL,"
            "  created_at TEXT NOT NULL"
            ");"
            ),
        QStringLiteral(
            "CREATE TABLE IF NOT EXISTS gpa_courses ("
            "  id INTEGER PRIMARY KEY AUTOINCREMENT,"
            "  name TEXT NOT NULL,"
            "  credits INTEGER DEFAULT 3,"
            "  grade TEXT DEFAULT 'A',"
            "  created_at TEXT NOT NULL"
            ");"
            )
    };

    for (const QString &sql : ddlStatements) {
        if (!query.exec(sql)) {
            qWarning() << "Gagal membuat tabel SQLite:" << query.lastError().text();
            return false;
        }
    }

    return true;
}

bool DatabaseManager::seedInitialData()
{
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    const QString now = QDateTime::currentDateTimeUtc().toString(Qt::ISODate);
    QSqlQuery insertSetting(db);
    insertSetting.prepare(QStringLiteral(
        "INSERT OR IGNORE INTO user_settings (setting_key, setting_value, updated_at) "
        "VALUES (:key, :val, :updated);"
        ));

    const QList<QPair<QString, QString>> defaults = {
        {QStringLiteral("user_name"), QStringLiteral("Mahasiswa")},
        {QStringLiteral("user_major"), QStringLiteral("Teknik Informatika")},
        {QStringLiteral("user_semester"), QStringLiteral("3")},
        {QStringLiteral("dark_mode"), QStringLiteral("1")},
        {QStringLiteral("language"), QStringLiteral("id")},
        {QStringLiteral("notifications_enabled"), QStringLiteral("1")},
        {QStringLiteral("kos_monthly_budget"), QStringLiteral("1500000")},
        {QStringLiteral("kos_payday_day"), QStringLiteral("1")}
    };

    for (const auto &pair : defaults) {
        insertSetting.bindValue(QStringLiteral(":key"), pair.first);
        insertSetting.bindValue(QStringLiteral(":val"), pair.second);
        insertSetting.bindValue(QStringLiteral(":updated"), now);
        insertSetting.exec();
    }

    return true;
}

QString DatabaseManager::getSetting(const QString &key, const QString &defaultValue) const
{
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral(
        "SELECT setting_value FROM user_settings WHERE setting_key = :key LIMIT 1;"
        ));
    query.bindValue(QStringLiteral(":key"), key);

    if (query.exec() && query.next()) {
        return query.value(0).toString();
    }
    return defaultValue;
}

bool DatabaseManager::setSetting(const QString &key, const QString &value)
{
    if (key.trimmed().isEmpty()) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    const QString now = QDateTime::currentDateTimeUtc().toString(Qt::ISODate);
    query.prepare(QStringLiteral(
        "INSERT OR REPLACE INTO user_settings (setting_key, setting_value, updated_at) "
        "VALUES (:key, :val, :updated);"
        ));
    query.bindValue(QStringLiteral(":key"), key.trimmed());
    query.bindValue(QStringLiteral(":val"), value);
    query.bindValue(QStringLiteral(":updated"), now);
    return query.exec();
}

bool DatabaseManager::createHabit(const HabitRecord &habit)
{
    if (habit.name.trimmed().isEmpty()) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    const QString now = QDateTime::currentDateTimeUtc().toString(Qt::ISODate);

    query.prepare(QStringLiteral(
        "INSERT INTO habits ("
        "  name, description, icon, color, daily_target, weekly_target,"
        "  schedule_days, category, reminder_time, is_archived, created_at, updated_at"
        ") VALUES ("
        "  :name, :desc, :icon, :color, :daily, :weekly,"
        "  :days, :category, :reminder, 0, :created, :updated"
        ");"
        ));

    query.bindValue(QStringLiteral(":name"), habit.name.trimmed());
    query.bindValue(QStringLiteral(":desc"), habit.description.trimmed());
    query.bindValue(QStringLiteral(":icon"), habit.icon.isEmpty() ? QStringLiteral("✓") : habit.icon);
    query.bindValue(QStringLiteral(":color"), habit.color.isEmpty() ? QStringLiteral("#6C8CFF") : habit.color);
    query.bindValue(QStringLiteral(":daily"), habit.dailyTarget > 0 ? habit.dailyTarget : 1);
    query.bindValue(QStringLiteral(":weekly"), habit.weeklyTarget > 0 ? habit.weeklyTarget : 7);
    query.bindValue(QStringLiteral(":days"), habit.scheduleDays.isEmpty() ? QStringLiteral("1,2,3,4,5,6,7") : habit.scheduleDays);
    query.bindValue(QStringLiteral(":category"), habit.category.isEmpty() ? QStringLiteral("Pagi") : habit.category);
    query.bindValue(QStringLiteral(":reminder"), habit.reminderTime);
    query.bindValue(QStringLiteral(":created"), now);
    query.bindValue(QStringLiteral(":updated"), now);

    if (!query.exec()) {
        qWarning() << "Gagal menambah habit:" << query.lastError().text();
        return false;
    }

    return true;
}

QList<HabitRecord> DatabaseManager::getAllHabits() const
{
    QList<HabitRecord> list;
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);

    const QString todayStr = QDate::currentDate().toString(Qt::ISODate);

    query.prepare(QStringLiteral(
        "SELECT id, name, description, icon, color, daily_target, weekly_target,"
        "       schedule_days, category, reminder_time "
        "FROM habits "
        "WHERE is_archived = 0 "
        "ORDER BY id DESC;"
        ));

    if (!query.exec()) {
        qWarning() << "Gagal mengambil daftar habit:" << query.lastError().text();
        return list;
    }

    while (query.next()) {
        HabitRecord record;
        record.id = query.value(0).toInt();
        record.name = query.value(1).toString();
        record.description = query.value(2).toString();
        record.icon = query.value(3).toString();
        record.color = query.value(4).toString();
        record.dailyTarget = query.value(5).toInt();
        record.weeklyTarget = query.value(6).toInt();
        record.scheduleDays = query.value(7).toString();
        record.category = query.value(8).toString();
        record.reminderTime = query.value(9).toString();
        record.isCompletedToday = isHabitCompletedOnDate(record.id, todayStr);
        record.currentStreak = calculateHabitStreak(record.id);
        list.append(record);
    }

    return list;
}

bool DatabaseManager::updateHabit(const HabitRecord &habit)
{
    if (habit.id <= 0 || habit.name.trimmed().isEmpty()) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    const QString now = QDateTime::currentDateTimeUtc().toString(Qt::ISODate);

    query.prepare(QStringLiteral(
        "UPDATE habits SET "
        "  name = :name,"
        "  description = :desc,"
        "  icon = :icon,"
        "  color = :color,"
        "  daily_target = :daily,"
        "  weekly_target = :weekly,"
        "  schedule_days = :days,"
        "  category = :category,"
        "  reminder_time = :reminder,"
        "  updated_at = :updated "
        "WHERE id = :id;"
        ));

    query.bindValue(QStringLiteral(":name"), habit.name.trimmed());
    query.bindValue(QStringLiteral(":desc"), habit.description.trimmed());
    query.bindValue(QStringLiteral(":icon"), habit.icon);
    query.bindValue(QStringLiteral(":color"), habit.color);
    query.bindValue(QStringLiteral(":daily"), habit.dailyTarget);
    query.bindValue(QStringLiteral(":weekly"), habit.weeklyTarget);
    query.bindValue(QStringLiteral(":days"), habit.scheduleDays);
    query.bindValue(QStringLiteral(":category"), habit.category);
    query.bindValue(QStringLiteral(":reminder"), habit.reminderTime);
    query.bindValue(QStringLiteral(":updated"), now);
    query.bindValue(QStringLiteral(":id"), habit.id);

    if (!query.exec()) {
        qWarning() << "Gagal memperbarui habit:" << query.lastError().text();
        return false;
    }

    return query.numRowsAffected() > 0;
}

bool DatabaseManager::deleteHabit(int habitId)
{
    if (habitId <= 0) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral("DELETE FROM habits WHERE id = :id;"));
    query.bindValue(QStringLiteral(":id"), habitId);

    if (!query.exec()) {
        qWarning() << "Gagal menghapus habit:" << query.lastError().text();
        return false;
    }

    return query.numRowsAffected() > 0;
}

bool DatabaseManager::toggleHabitLog(int habitId, const QString &dateStr)
{
    if (habitId <= 0 || dateStr.isEmpty()) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);

    if (isHabitCompletedOnDate(habitId, dateStr)) {
        QSqlQuery delQuery(db);
        delQuery.prepare(QStringLiteral(
            "DELETE FROM habit_logs WHERE habit_id = :hid AND log_date = :date;"
            ));
        delQuery.bindValue(QStringLiteral(":hid"), habitId);
        delQuery.bindValue(QStringLiteral(":date"), dateStr);
        return delQuery.exec();
    } else {
        const QString now = QDateTime::currentDateTimeUtc().toString(Qt::ISODate);
        QSqlQuery insQuery(db);
        insQuery.prepare(QStringLiteral(
            "INSERT OR REPLACE INTO habit_logs ("
            "  habit_id, log_date, completed_count, is_completed, created_at"
            ") VALUES (:hid, :date, 1, 1, :created);"
            ));
        insQuery.bindValue(QStringLiteral(":hid"), habitId);
        insQuery.bindValue(QStringLiteral(":date"), dateStr);
        insQuery.bindValue(QStringLiteral(":created"), now);
        return insQuery.exec();
    }
}

bool DatabaseManager::isHabitCompletedOnDate(int habitId, const QString &dateStr) const
{
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral(
        "SELECT is_completed FROM habit_logs "
        "WHERE habit_id = :hid AND log_date = :date LIMIT 1;"
        ));
    query.bindValue(QStringLiteral(":hid"), habitId);
    query.bindValue(QStringLiteral(":date"), dateStr);

    if (query.exec() && query.next()) {
        return query.value(0).toInt() == 1;
    }
    return false;
}

int DatabaseManager::calculateHabitStreak(int habitId) const
{
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral(
        "SELECT log_date FROM habit_logs "
        "WHERE habit_id = :hid AND is_completed = 1 "
        "ORDER BY log_date DESC;"
        ));
    query.bindValue(QStringLiteral(":hid"), habitId);

    if (!query.exec()) {
        return 0;
    }

    QSet<QDate> completedDates;
    while (query.next()) {
        const QDate d = QDate::fromString(query.value(0).toString(), Qt::ISODate);
        if (d.isValid()) {
            completedDates.insert(d);
        }
    }

    if (completedDates.isEmpty()) {
        return 0;
    }

    QDate cursor = QDate::currentDate();
    if (!completedDates.contains(cursor)) {
        cursor = cursor.addDays(-1);
        if (!completedDates.contains(cursor)) {
            return 0;
        }
    }

    int streak = 0;
    while (completedDates.contains(cursor)) {
        ++streak;
        cursor = cursor.addDays(-1);
    }

    return streak;
}

int DatabaseManager::calculateLongestStreakForHabit(int habitId) const
{
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral(
        "SELECT DISTINCT log_date FROM habit_logs "
        "WHERE habit_id = :hid AND is_completed = 1 "
        "ORDER BY log_date ASC;"
        ));
    query.bindValue(QStringLiteral(":hid"), habitId);

    if (!query.exec()) {
        return 0;
    }

    int longest = 0;
    int current = 0;
    QDate prevDate;

    while (query.next()) {
        const QDate d = QDate::fromString(query.value(0).toString(), Qt::ISODate);
        if (!d.isValid()) {
            continue;
        }
        if (prevDate.isValid() && prevDate.daysTo(d) == 1) {
            ++current;
        } else {
            current = 1;
        }
        if (current > longest) {
            longest = current;
        }
        prevDate = d;
    }

    return longest;
}

int DatabaseManager::getHabitCompletionCountLastDays(int habitId, int days) const
{
    if (habitId <= 0 || days <= 0) {
        return 0;
    }

    const QString startDate = QDate::currentDate().addDays(-(days - 1)).toString(Qt::ISODate);
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral(
        "SELECT COUNT(*) FROM habit_logs "
        "WHERE habit_id = :hid AND is_completed = 1 AND log_date >= :start;"
        ));
    query.bindValue(QStringLiteral(":hid"), habitId);
    query.bindValue(QStringLiteral(":start"), startDate);

    if (query.exec() && query.next()) {
        return query.value(0).toInt();
    }
    return 0;
}

int DatabaseManager::getTotalCompletionsAllTime() const
{
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    if (query.exec(QStringLiteral("SELECT COUNT(*) FROM habit_logs WHERE is_completed = 1;")) && query.next()) {
        return query.value(0).toInt();
    }
    return 0;
}

QMap<QString, int> DatabaseManager::getCompletionCountsByYear(int year) const
{
    QMap<QString, int> counts;
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral(
        "SELECT log_date, COUNT(*) FROM habit_logs "
        "WHERE is_completed = 1 AND log_date LIKE :prefix "
        "GROUP BY log_date;"
        ));
    query.bindValue(QStringLiteral(":prefix"), QStringLiteral("%1-%").arg(year));

    if (query.exec()) {
        while (query.next()) {
            counts.insert(query.value(0).toString(), query.value(1).toInt());
        }
    }
    return counts;
}

QMap<QString, int> DatabaseManager::getCompletionCountsBetween(const QString &startDate, const QString &endDate) const
{
    QMap<QString, int> counts;
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral(
        "SELECT log_date, COUNT(*) FROM habit_logs "
        "WHERE is_completed = 1 AND log_date >= :start AND log_date <= :end "
        "GROUP BY log_date;"
        ));
    query.bindValue(QStringLiteral(":start"), startDate);
    query.bindValue(QStringLiteral(":end"), endDate);

    if (query.exec()) {
        while (query.next()) {
            counts.insert(query.value(0).toString(), query.value(1).toInt());
        }
    }
    return counts;
}

bool DatabaseManager::createCourse(const CourseRecord &course)
{
    if (course.name.trimmed().isEmpty()) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    const QString now = QDateTime::currentDateTimeUtc().toString(Qt::ISODate);

    query.prepare(QStringLiteral(
        "INSERT INTO courses (name, total_meetings, absent_count, created_at) "
        "VALUES (:name, :total, :absent, :created);"
        ));
    query.bindValue(QStringLiteral(":name"), course.name.trimmed());
    query.bindValue(QStringLiteral(":total"), course.totalMeetings > 0 ? course.totalMeetings : 14);
    query.bindValue(QStringLiteral(":absent"), course.absentCount >= 0 ? course.absentCount : 0);
    query.bindValue(QStringLiteral(":created"), now);

    if (!query.exec()) {
        qWarning() << "Gagal menambah mata kuliah:" << query.lastError().text();
        return false;
    }
    return true;
}

QList<CourseRecord> DatabaseManager::getAllCourses() const
{
    QList<CourseRecord> list;
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);

    query.prepare(QStringLiteral(
        "SELECT id, name, total_meetings, absent_count "
        "FROM courses ORDER BY id DESC;"
        ));

    if (!query.exec()) {
        qWarning() << "Gagal membaca mata kuliah:" << query.lastError().text();
        return list;
    }

    while (query.next()) {
        CourseRecord rec;
        rec.id = query.value(0).toInt();
        rec.name = query.value(1).toString();
        rec.totalMeetings = query.value(2).toInt();
        rec.absentCount = query.value(3).toInt();
        list.append(rec);
    }
    return list;
}

bool DatabaseManager::updateCourseAbsent(int courseId, int newAbsentCount)
{
    if (courseId <= 0) {
        return false;
    }

    const int safeAbsent = newAbsentCount < 0 ? 0 : newAbsentCount;
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral(
        "UPDATE courses SET absent_count = :absent WHERE id = :id;"
        ));
    query.bindValue(QStringLiteral(":absent"), safeAbsent);
    query.bindValue(QStringLiteral(":id"), courseId);

    if (!query.exec()) {
        qWarning() << "Gagal update absen:" << query.lastError().text();
        return false;
    }
    return query.numRowsAffected() > 0;
}

bool DatabaseManager::deleteCourse(int courseId)
{
    if (courseId <= 0) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral("DELETE FROM courses WHERE id = :id;"));
    query.bindValue(QStringLiteral(":id"), courseId);
    return query.exec() && query.numRowsAffected() > 0;
}

bool DatabaseManager::createDeadline(const DeadlineRecord &deadline)
{
    if (deadline.title.trimmed().isEmpty() || deadline.dueDate.trimmed().isEmpty()) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    const QString now = QDateTime::currentDateTimeUtc().toString(Qt::ISODate);

    query.prepare(QStringLiteral(
        "INSERT INTO deadlines (title, course_name, due_date, is_done, created_at) "
        "VALUES (:title, :course, :due, 0, :created);"
        ));
    query.bindValue(QStringLiteral(":title"), deadline.title.trimmed());
    query.bindValue(QStringLiteral(":course"), deadline.courseName.trimmed());
    query.bindValue(QStringLiteral(":due"), deadline.dueDate.trimmed());
    query.bindValue(QStringLiteral(":created"), now);

    if (!query.exec()) {
        qWarning() << "Gagal menambah deadline:" << query.lastError().text();
        return false;
    }
    return true;
}

QList<DeadlineRecord> DatabaseManager::getAllDeadlines() const
{
    QList<DeadlineRecord> list;
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);

    query.prepare(QStringLiteral(
        "SELECT id, title, course_name, due_date, is_done "
        "FROM deadlines "
        "ORDER BY is_done ASC, due_date ASC, id DESC;"
        ));

    if (!query.exec()) {
        qWarning() << "Gagal membaca deadline:" << query.lastError().text();
        return list;
    }

    while (query.next()) {
        DeadlineRecord rec;
        rec.id = query.value(0).toInt();
        rec.title = query.value(1).toString();
        rec.courseName = query.value(2).toString();
        rec.dueDate = query.value(3).toString();
        rec.isDone = query.value(4).toInt() == 1;
        list.append(rec);
    }
    return list;
}

bool DatabaseManager::toggleDeadlineDone(int deadlineId)
{
    if (deadlineId <= 0) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral(
        "UPDATE deadlines SET is_done = CASE WHEN is_done = 1 THEN 0 ELSE 1 END "
        "WHERE id = :id;"
        ));
    query.bindValue(QStringLiteral(":id"), deadlineId);
    return query.exec() && query.numRowsAffected() > 0;
}

bool DatabaseManager::deleteDeadline(int deadlineId)
{
    if (deadlineId <= 0) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral("DELETE FROM deadlines WHERE id = :id;"));
    query.bindValue(QStringLiteral(":id"), deadlineId);
    return query.exec() && query.numRowsAffected() > 0;
}

bool DatabaseManager::createExpense(const ExpenseRecord &expense)
{
    if (expense.title.trimmed().isEmpty() || expense.amount <= 0) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    const QString now = QDateTime::currentDateTimeUtc().toString(Qt::ISODate);
    const QString dateStr = expense.expenseDate.isEmpty()
                                ? QDate::currentDate().toString(Qt::ISODate)
                                : expense.expenseDate;

    query.prepare(QStringLiteral(
        "INSERT INTO expenses (title, category, amount, expense_date, created_at) "
        "VALUES (:title, :cat, :amt, :date, :created);"
        ));
    query.bindValue(QStringLiteral(":title"), expense.title.trimmed());
    query.bindValue(QStringLiteral(":cat"), expense.category.isEmpty() ? QStringLiteral("Makan") : expense.category);
    query.bindValue(QStringLiteral(":amt"), expense.amount);
    query.bindValue(QStringLiteral(":date"), dateStr);
    query.bindValue(QStringLiteral(":created"), now);

    if (!query.exec()) {
        qWarning() << "Gagal menambah pengeluaran kost:" << query.lastError().text();
        return false;
    }
    return true;
}

QList<ExpenseRecord> DatabaseManager::getExpensesForMonth(int year, int month) const
{
    QList<ExpenseRecord> list;
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);

    const QString prefix = QStringLiteral("%1-%2-%")
                               .arg(year)
                               .arg(month, 2, 10, QLatin1Char('0'));

    query.prepare(QStringLiteral(
        "SELECT id, title, category, amount, expense_date "
        "FROM expenses "
        "WHERE expense_date LIKE :prefix "
        "ORDER BY expense_date DESC, id DESC;"
        ));
    query.bindValue(QStringLiteral(":prefix"), prefix);

    if (!query.exec()) {
        qWarning() << "Gagal membaca pengeluaran kost:" << query.lastError().text();
        return list;
    }

    while (query.next()) {
        ExpenseRecord rec;
        rec.id = query.value(0).toInt();
        rec.title = query.value(1).toString();
        rec.category = query.value(2).toString();
        rec.amount = query.value(3).toInt();
        rec.expenseDate = query.value(4).toString();
        list.append(rec);
    }
    return list;
}

bool DatabaseManager::deleteExpense(int expenseId)
{
    if (expenseId <= 0) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral("DELETE FROM expenses WHERE id = :id;"));
    query.bindValue(QStringLiteral(":id"), expenseId);
    return query.exec() && query.numRowsAffected() > 0;
}

bool DatabaseManager::createGpaCourse(const GpaCourseRecord &course)
{
    if (course.name.trimmed().isEmpty()) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    const QString now = QDateTime::currentDateTimeUtc().toString(Qt::ISODate);

    query.prepare(QStringLiteral(
        "INSERT INTO gpa_courses (name, credits, grade, created_at) "
        "VALUES (:name, :credits, :grade, :created);"
        ));
    query.bindValue(QStringLiteral(":name"), course.name.trimmed());
    query.bindValue(QStringLiteral(":credits"), qBound(1, course.credits, 6));
    query.bindValue(QStringLiteral(":grade"), course.grade.isEmpty() ? QStringLiteral("A") : course.grade);
    query.bindValue(QStringLiteral(":created"), now);

    if (!query.exec()) {
        qWarning() << "Gagal menambah matkul simulasi IP:" << query.lastError().text();
        return false;
    }
    return true;
}

QList<GpaCourseRecord> DatabaseManager::getAllGpaCourses() const
{
    QList<GpaCourseRecord> list;
    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);

    query.prepare(QStringLiteral(
        "SELECT id, name, credits, grade FROM gpa_courses ORDER BY id DESC;"
        ));

    if (!query.exec()) {
        qWarning() << "Gagal membaca matkul simulasi IP:" << query.lastError().text();
        return list;
    }

    while (query.next()) {
        GpaCourseRecord rec;
        rec.id = query.value(0).toInt();
        rec.name = query.value(1).toString();
        rec.credits = query.value(2).toInt();
        rec.grade = query.value(3).toString();
        list.append(rec);
    }
    return list;
}

bool DatabaseManager::updateGpaCourseGrade(int courseId, const QString &grade)
{
    if (courseId <= 0 || grade.trimmed().isEmpty()) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral(
        "UPDATE gpa_courses SET grade = :grade WHERE id = :id;"
        ));
    query.bindValue(QStringLiteral(":grade"), grade.trimmed());
    query.bindValue(QStringLiteral(":id"), courseId);
    return query.exec() && query.numRowsAffected() > 0;
}

bool DatabaseManager::deleteGpaCourse(int courseId)
{
    if (courseId <= 0) {
        return false;
    }

    QSqlDatabase db = QSqlDatabase::database(m_connectionName);
    QSqlQuery query(db);
    query.prepare(QStringLiteral("DELETE FROM gpa_courses WHERE id = :id;"));
    query.bindValue(QStringLiteral(":id"), courseId);
    return query.exec() && query.numRowsAffected() > 0;
}