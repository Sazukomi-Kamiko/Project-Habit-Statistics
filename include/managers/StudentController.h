#ifndef STUDENTCONTROLLER_H
#define STUDENTCONTROLLER_H

#include <QObject>
#include <QString>
#include <QVariantList>
#include "database/DatabaseManager.h"
#include "models/HabitModel.h"

class StudentController : public QObject
{
    Q_OBJECT
    // Absen Guard & Deadline
    Q_PROPERTY(QVariantList courses READ courses NOTIFY coursesChanged)
    Q_PROPERTY(QVariantList deadlines READ deadlines NOTIFY deadlinesChanged)
    Q_PROPERTY(int pendingDeadlineCount READ pendingDeadlineCount NOTIFY deadlinesChanged)

    // Year Overview Heatmap & Analytics
    Q_PROPERTY(int selectedYear READ selectedYear WRITE setSelectedYear NOTIFY analyticsChanged)
    Q_PROPERTY(QVariantList yearMonthsData READ yearMonthsData NOTIFY analyticsChanged)
    Q_PROPERTY(int yearTotalCompletions READ yearTotalCompletions NOTIFY analyticsChanged)
    Q_PROPERTY(int yearActiveDays READ yearActiveDays NOTIFY analyticsChanged)
    Q_PROPERTY(QString bestMonthName READ bestMonthName NOTIFY analyticsChanged)
    Q_PROPERTY(int weeklyRatePercent READ weeklyRatePercent NOTIFY analyticsChanged)
    Q_PROPERTY(int totalCompletionsAllTime READ totalCompletionsAllTime NOTIFY analyticsChanged)
    Q_PROPERTY(int longestStreakEver READ longestStreakEver NOTIFY analyticsChanged)
    Q_PROPERTY(QString mostConsistentHabit READ mostConsistentHabit NOTIFY analyticsChanged)
    Q_PROPERTY(QString mostMissedHabit READ mostMissedHabit NOTIFY analyticsChanged)
    Q_PROPERTY(QVariantList last7DaysStats READ last7DaysStats NOTIFY analyticsChanged)

    // Dompet Anak Kos (Pengeluaran Kost)
    Q_PROPERTY(int monthlyBudget READ monthlyBudget NOTIFY walletChanged)
    Q_PROPERTY(int paydayDay READ paydayDay NOTIFY walletChanged)
    Q_PROPERTY(int totalSpentThisMonth READ totalSpentThisMonth NOTIFY walletChanged)
    Q_PROPERTY(int remainingBudget READ remainingBudget NOTIFY walletChanged)
    Q_PROPERTY(int daysUntilPayday READ daysUntilPayday NOTIFY walletChanged)
    Q_PROPERTY(int dailySafeLimit READ dailySafeLimit NOTIFY walletChanged)
    Q_PROPERTY(int spentToday READ spentToday NOTIFY walletChanged)
    Q_PROPERTY(QVariantList expenses READ expenses NOTIFY walletChanged)
    Q_PROPERTY(QVariantList expenseCategorySummary READ expenseCategorySummary NOTIFY walletChanged)

    // Simulasi IP
    Q_PROPERTY(QVariantList gpaCourses READ gpaCourses NOTIFY gpaChanged)
    Q_PROPERTY(double projectedIps READ projectedIps NOTIFY gpaChanged)
    Q_PROPERTY(int totalCredits READ totalCredits NOTIFY gpaChanged)

public:
    explicit StudentController(DatabaseManager *dbManager,
                               HabitModel *habitModel,
                               QObject *parent = nullptr);

    // Absen Guard & Deadline getters
    QVariantList courses() const;
    QVariantList deadlines() const;
    int pendingDeadlineCount() const;

    // Heatmap & Analytics getters
    int selectedYear() const;
    void setSelectedYear(int year);
    QVariantList yearMonthsData() const;
    int yearTotalCompletions() const;
    int yearActiveDays() const;
    QString bestMonthName() const;
    int weeklyRatePercent() const;
    int totalCompletionsAllTime() const;
    int longestStreakEver() const;
    QString mostConsistentHabit() const;
    QString mostMissedHabit() const;
    QVariantList last7DaysStats() const;

    // Dompet Kos getters
    int monthlyBudget() const;
    int paydayDay() const;
    int totalSpentThisMonth() const;
    int remainingBudget() const;
    int daysUntilPayday() const;
    int dailySafeLimit() const;
    int spentToday() const;
    QVariantList expenses() const;
    QVariantList expenseCategorySummary() const;

    // Simulasi IP getters
    QVariantList gpaCourses() const;
    double projectedIps() const;
    int totalCredits() const;

    // Absen Guard
    Q_INVOKABLE void refreshCourses();
    Q_INVOKABLE bool addCourse(const QString &name, int totalMeetings);
    Q_INVOKABLE bool changeAbsent(int courseId, int currentAbsent, int delta, int totalMeetings);
    Q_INVOKABLE bool deleteCourse(int courseId);

    // Deadline Radar
    Q_INVOKABLE void refreshDeadlines();
    Q_INVOKABLE bool addDeadlineDays(const QString &title, const QString &courseName, int daysFromToday);
    Q_INVOKABLE bool toggleDeadline(int deadlineId);
    Q_INVOKABLE bool deleteDeadline(int deadlineId);

    // Paket Template Kampus (1-Klik)
    Q_INVOKABLE int applyCampusTemplate(const QString &templateKey);

    // Heatmap & Analytics
    Q_INVOKABLE void refreshAnalytics();
    Q_INVOKABLE void changeYear(int delta);

    // Dompet Anak Kos (Pengeluaran Kost)
    Q_INVOKABLE void refreshWallet();
    Q_INVOKABLE bool updateWalletConfig(int budget, int paydayDay);
    Q_INVOKABLE bool addExpense(const QString &title, const QString &category, int amount);
    Q_INVOKABLE bool deleteExpense(int expenseId);
    Q_INVOKABLE QString formatRupiah(int amount) const;

    // Simulasi IP
    Q_INVOKABLE void refreshGpa();
    Q_INVOKABLE bool addGpaCourse(const QString &name, int credits, const QString &grade);
    Q_INVOKABLE bool updateGpaGrade(int courseId, const QString &grade);
    Q_INVOKABLE bool deleteGpaCourse(int courseId);

signals:
    void coursesChanged();
    void deadlinesChanged();
    void analyticsChanged();
    void walletChanged();
    void gpaChanged();

private:
    static double gradeToPoint(const QString &grade);

    DatabaseManager *m_dbManager;
    HabitModel *m_habitModel;

    // Absen & Deadline
    QVariantList m_courses;
    QVariantList m_deadlines;
    int m_pendingDeadlineCount = 0;

    // Heatmap & Analytics
    int m_selectedYear = 2026;
    QVariantList m_yearMonthsData;
    int m_yearTotalCompletions = 0;
    int m_yearActiveDays = 0;
    QString m_bestMonthName = QStringLiteral("-");
    int m_weeklyRatePercent = 0;
    int m_totalCompletionsAllTime = 0;
    int m_longestStreakEver = 0;
    QString m_mostConsistentHabit = QStringLiteral("-");
    QString m_mostMissedHabit = QStringLiteral("-");
    QVariantList m_last7DaysStats;

    // Dompet Kos
    int m_monthlyBudget = 1500000;
    int m_paydayDay = 1;
    int m_totalSpentThisMonth = 0;
    int m_remainingBudget = 1500000;
    int m_daysUntilPayday = 30;
    int m_dailySafeLimit = 50000;
    int m_spentToday = 0;
    QVariantList m_expenses;
    QVariantList m_expenseCategorySummary;

    // Simulasi IP
    QVariantList m_gpaCourses;
    double m_projectedIps = 0.0;
    int m_totalCredits = 0;
};

#endif // STUDENTCONTROLLER_H