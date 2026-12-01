#ifndef DATABASEMANAGER_H
#define DATABASEMANAGER_H

#include <QObject>
#include <QString>
#include <QList>
#include <QMap>

struct HabitRecord {
    int id = 0;
    QString name;
    QString description;
    QString icon = QStringLiteral("✓");
    QString color = QStringLiteral("#6C8CFF");
    int dailyTarget = 1;
    int weeklyTarget = 7;
    QString scheduleDays = QStringLiteral("1,2,3,4,5,6,7");
    QString category = QStringLiteral("Pagi");
    QString reminderTime;
    bool isCompletedToday = false;
    int currentStreak = 0;
};

struct CourseRecord {
    int id = 0;
    QString name;
    int totalMeetings = 14;
    int absentCount = 0;
};

struct DeadlineRecord {
    int id = 0;
    QString title;
    QString courseName;
    QString dueDate; // Format ISO YYYY-MM-DD
    bool isDone = false;
};

struct ExpenseRecord {
    int id = 0;
    QString title;
    QString category = QStringLiteral("Makan");
    int amount = 0;
    QString expenseDate; // Format ISO YYYY-MM-DD
};

struct GpaCourseRecord {
    int id = 0;
    QString name;
    int credits = 3;
    QString grade = QStringLiteral("A");
};

class DatabaseManager : public QObject
{
    Q_OBJECT
public:
    explicit DatabaseManager(QObject *parent = nullptr);
    ~DatabaseManager() override;

    bool initialize();
    QString databaseFilePath() const;

    // Backup, Restore, & Reset Database (Milestone 6)
    QString backupDirectoryPath() const;
    QString latestBackupFileName() const;
    bool backupDatabase(QString *outFilePath = nullptr);
    bool restoreLatestBackup(QString *outFileName = nullptr);
    bool resetAllData();

    // Pengaturan Umum (user_settings)
    QString getSetting(const QString &key, const QString &defaultValue = QString()) const;
    bool setSetting(const QString &key, const QString &value);

    // CRUD Habit
    bool createHabit(const HabitRecord &habit);
    QList<HabitRecord> getAllHabits() const;
    bool updateHabit(const HabitRecord &habit);
    bool deleteHabit(int habitId);

    // Log Penyelesaian Harian, Streak, Heatmap, & Analytics
    bool toggleHabitLog(int habitId, const QString &dateStr);
    bool isHabitCompletedOnDate(int habitId, const QString &dateStr) const;
    int calculateHabitStreak(int habitId) const;
    int calculateLongestStreakForHabit(int habitId) const;
    int getHabitCompletionCountLastDays(int habitId, int days) const;
    int getTotalCompletionsAllTime() const;
    QMap<QString, int> getCompletionCountsByYear(int year) const;
    QMap<QString, int> getCompletionCountsBetween(const QString &startDate, const QString &endDate) const;

    // Fitur Mahasiswa: Absen Guard (Courses)
    bool createCourse(const CourseRecord &course);
    QList<CourseRecord> getAllCourses() const;
    bool updateCourseAbsent(int courseId, int newAbsentCount);
    bool deleteCourse(int courseId);

    // Fitur Mahasiswa: Deadline Radar
    bool createDeadline(const DeadlineRecord &deadline);
    QList<DeadlineRecord> getAllDeadlines() const;
    bool toggleDeadlineDone(int deadlineId);
    bool deleteDeadline(int deadlineId);

    // Fitur Mahasiswa: Dompet Anak Kos (Pengeluaran Kost)
    bool createExpense(const ExpenseRecord &expense);
    QList<ExpenseRecord> getExpensesForMonth(int year, int month) const;
    bool deleteExpense(int expenseId);

    // Fitur Mahasiswa: Simulasi IP
    bool createGpaCourse(const GpaCourseRecord &course);
    QList<GpaCourseRecord> getAllGpaCourses() const;
    bool updateGpaCourseGrade(int courseId, const QString &grade);
    bool deleteGpaCourse(int courseId);

private:
    void closeConnection();
    bool createTables();
    bool seedInitialData();

    QString m_connectionName;
    QString m_dbPath;
};

#endif // DATABASEMANAGER_H