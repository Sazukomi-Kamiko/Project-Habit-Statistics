#ifndef HABITMODEL_H
#define HABITMODEL_H

#include <QAbstractListModel>
#include <QList>
#include <QString>
#include "database/DatabaseManager.h"

class HabitModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int count READ count NOTIFY statsChanged)
    Q_PROPERTY(int completedTodayCount READ completedTodayCount NOTIFY statsChanged)
    Q_PROPERTY(int completionPercentage READ completionPercentage NOTIFY statsChanged)
    Q_PROPERTY(int bestActiveStreak READ bestActiveStreak NOTIFY statsChanged)
    Q_PROPERTY(int morningTotal READ morningTotal NOTIFY statsChanged)
    Q_PROPERTY(int morningCompleted READ morningCompleted NOTIFY statsChanged)
    Q_PROPERTY(int afternoonTotal READ afternoonTotal NOTIFY statsChanged)
    Q_PROPERTY(int afternoonCompleted READ afternoonCompleted NOTIFY statsChanged)
    Q_PROPERTY(int eveningTotal READ eveningTotal NOTIFY statsChanged)
    Q_PROPERTY(int eveningCompleted READ eveningCompleted NOTIFY statsChanged)
    Q_PROPERTY(QString categoryFilter READ categoryFilter WRITE setCategoryFilter NOTIFY categoryFilterChanged)

public:
    enum HabitRoles {
        IdRole = Qt::UserRole + 1,
        NameRole,
        DescriptionRole,
        IconRole,
        ColorRole,
        DailyTargetRole,
        WeeklyTargetRole,
        ScheduleDaysRole,
        CategoryRole,
        ReminderTimeRole,
        IsCompletedTodayRole,
        CurrentStreakRole
    };

    explicit HabitModel(DatabaseManager *dbManager, QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    int count() const;
    int completedTodayCount() const;
    int completionPercentage() const;
    int bestActiveStreak() const;

    int morningTotal() const;
    int morningCompleted() const;
    int afternoonTotal() const;
    int afternoonCompleted() const;
    int eveningTotal() const;
    int eveningCompleted() const;

    QString categoryFilter() const;
    Q_INVOKABLE void setCategoryFilter(const QString &filter);

    Q_INVOKABLE void refresh();
    Q_INVOKABLE bool addHabit(const QString &name,
                              const QString &description = QString(),
                              const QString &icon = QStringLiteral("✓"),
                              const QString &color = QStringLiteral("#6C8CFF"),
                              int dailyTarget = 1,
                              int weeklyTarget = 7,
                              const QString &scheduleDays = QStringLiteral("1,2,3,4,5,6,7"),
                              const QString &category = QStringLiteral("Pagi"),
                              const QString &reminderTime = QString());

    Q_INVOKABLE bool updateHabit(int id,
                                 const QString &name,
                                 const QString &description,
                                 const QString &icon,
                                 const QString &color,
                                 int dailyTarget,
                                 int weeklyTarget,
                                 const QString &scheduleDays,
                                 const QString &category,
                                 const QString &reminderTime);

    Q_INVOKABLE bool deleteHabit(int id);
    Q_INVOKABLE bool toggleToday(int id);

signals:
    void statsChanged();
    void categoryFilterChanged();

private:
    void rebuildVisibleList();
    static QString routineSlotForCategory(const QString &category);

    DatabaseManager *m_dbManager;
    QList<HabitRecord> m_allHabits;
    QList<HabitRecord> m_visibleHabits;
    QString m_categoryFilter = QStringLiteral("Semua");
};

#endif // HABITMODEL_H