#include "models/HabitModel.h"
#include <QDate>
#include <QtMath>

HabitModel::HabitModel(DatabaseManager *dbManager, QObject *parent)
    : QAbstractListModel(parent)
    , m_dbManager(dbManager)
{
    refresh();
}

int HabitModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid()) {
        return 0;
    }
    return m_visibleHabits.size();
}

QVariant HabitModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_visibleHabits.size()) {
        return QVariant();
    }

    const HabitRecord &habit = m_visibleHabits.at(index.row());

    switch (role) {
    case IdRole:
        return habit.id;
    case NameRole:
        return habit.name;
    case DescriptionRole:
        return habit.description;
    case IconRole:
        return habit.icon;
    case ColorRole:
        return habit.color;
    case DailyTargetRole:
        return habit.dailyTarget;
    case WeeklyTargetRole:
        return habit.weeklyTarget;
    case ScheduleDaysRole:
        return habit.scheduleDays;
    case CategoryRole:
        return habit.category;
    case ReminderTimeRole:
        return habit.reminderTime;
    case IsCompletedTodayRole:
        return habit.isCompletedToday;
    case CurrentStreakRole:
        return habit.currentStreak;
    default:
        return QVariant();
    }
}

QHash<int, QByteArray> HabitModel::roleNames() const
{
    QHash<int, QByteArray> roles;
    roles[IdRole] = "habitId";
    roles[NameRole] = "name";
    roles[DescriptionRole] = "description";
    roles[IconRole] = "icon";
    roles[ColorRole] = "habitColor";
    roles[DailyTargetRole] = "dailyTarget";
    roles[WeeklyTargetRole] = "weeklyTarget";
    roles[ScheduleDaysRole] = "scheduleDays";
    roles[CategoryRole] = "category";
    roles[ReminderTimeRole] = "reminderTime";
    roles[IsCompletedTodayRole] = "isCompletedToday";
    roles[CurrentStreakRole] = "currentStreak";
    return roles;
}

QString HabitModel::routineSlotForCategory(const QString &category)
{
    const QString c = category.trimmed().toLower();
    if (c == QStringLiteral("siang") || c == QStringLiteral("afternoon") || c == QStringLiteral("kuliah")) {
        return QStringLiteral("Siang");
    }
    if (c == QStringLiteral("malam") || c == QStringLiteral("evening")) {
        return QStringLiteral("Malam");
    }
    return QStringLiteral("Pagi");
}

int HabitModel::count() const
{
    return m_allHabits.size();
}

int HabitModel::completedTodayCount() const
{
    int total = 0;
    for (const HabitRecord &h : m_allHabits) {
        if (h.isCompletedToday) {
            ++total;
        }
    }
    return total;
}

int HabitModel::completionPercentage() const
{
    if (m_allHabits.isEmpty()) {
        return 0;
    }
    return qRound((static_cast<double>(completedTodayCount()) / m_allHabits.size()) * 100.0);
}

int HabitModel::bestActiveStreak() const
{
    int best = 0;
    for (const HabitRecord &h : m_allHabits) {
        if (h.currentStreak > best) {
            best = h.currentStreak;
        }
    }
    return best;
}

int HabitModel::morningTotal() const
{
    int total = 0;
    for (const HabitRecord &h : m_allHabits) {
        if (routineSlotForCategory(h.category) == QStringLiteral("Pagi")) {
            ++total;
        }
    }
    return total;
}

int HabitModel::morningCompleted() const
{
    int total = 0;
    for (const HabitRecord &h : m_allHabits) {
        if (routineSlotForCategory(h.category) == QStringLiteral("Pagi") && h.isCompletedToday) {
            ++total;
        }
    }
    return total;
}

int HabitModel::afternoonTotal() const
{
    int total = 0;
    for (const HabitRecord &h : m_allHabits) {
        if (routineSlotForCategory(h.category) == QStringLiteral("Siang")) {
            ++total;
        }
    }
    return total;
}

int HabitModel::afternoonCompleted() const
{
    int total = 0;
    for (const HabitRecord &h : m_allHabits) {
        if (routineSlotForCategory(h.category) == QStringLiteral("Siang") && h.isCompletedToday) {
            ++total;
        }
    }
    return total;
}

int HabitModel::eveningTotal() const
{
    int total = 0;
    for (const HabitRecord &h : m_allHabits) {
        if (routineSlotForCategory(h.category) == QStringLiteral("Malam")) {
            ++total;
        }
    }
    return total;
}

int HabitModel::eveningCompleted() const
{
    int total = 0;
    for (const HabitRecord &h : m_allHabits) {
        if (routineSlotForCategory(h.category) == QStringLiteral("Malam") && h.isCompletedToday) {
            ++total;
        }
    }
    return total;
}

QString HabitModel::categoryFilter() const
{
    return m_categoryFilter;
}

void HabitModel::setCategoryFilter(const QString &filter)
{
    const QString normalized = filter.trimmed().isEmpty() ? QStringLiteral("Semua") : filter.trimmed();
    if (m_categoryFilter == normalized) {
        return;
    }

    m_categoryFilter = normalized;
    rebuildVisibleList();
    emit categoryFilterChanged();
}

void HabitModel::rebuildVisibleList()
{
    beginResetModel();
    m_visibleHabits.clear();

    if (m_categoryFilter == QStringLiteral("Semua")) {
        m_visibleHabits = m_allHabits;
    } else {
        for (const HabitRecord &h : m_allHabits) {
            if (routineSlotForCategory(h.category) == m_categoryFilter) {
                m_visibleHabits.append(h);
            }
        }
    }

    endResetModel();
}

void HabitModel::refresh()
{
    if (!m_dbManager) {
        return;
    }

    m_allHabits = m_dbManager->getAllHabits();
    rebuildVisibleList();
    emit statsChanged();
}

bool HabitModel::addHabit(const QString &name,
                          const QString &description,
                          const QString &icon,
                          const QString &color,
                          int dailyTarget,
                          int weeklyTarget,
                          const QString &scheduleDays,
                          const QString &category,
                          const QString &reminderTime)
{
    if (!m_dbManager) {
        return false;
    }

    HabitRecord record;
    record.name = name;
    record.description = description;
    record.icon = icon;
    record.color = color;
    record.dailyTarget = dailyTarget;
    record.weeklyTarget = weeklyTarget;
    record.scheduleDays = scheduleDays;
    record.category = category;
    record.reminderTime = reminderTime;

    if (m_dbManager->createHabit(record)) {
        refresh();
        return true;
    }
    return false;
}

bool HabitModel::updateHabit(int id,
                             const QString &name,
                             const QString &description,
                             const QString &icon,
                             const QString &color,
                             int dailyTarget,
                             int weeklyTarget,
                             const QString &scheduleDays,
                             const QString &category,
                             const QString &reminderTime)
{
    if (!m_dbManager) {
        return false;
    }

    HabitRecord record;
    record.id = id;
    record.name = name;
    record.description = description;
    record.icon = icon;
    record.color = color;
    record.dailyTarget = dailyTarget;
    record.weeklyTarget = weeklyTarget;
    record.scheduleDays = scheduleDays;
    record.category = category;
    record.reminderTime = reminderTime;

    if (m_dbManager->updateHabit(record)) {
        refresh();
        return true;
    }
    return false;
}

bool HabitModel::deleteHabit(int id)
{
    if (!m_dbManager) {
        return false;
    }

    if (m_dbManager->deleteHabit(id)) {
        refresh();
        return true;
    }
    return false;
}

bool HabitModel::toggleToday(int id)
{
    if (!m_dbManager) {
        return false;
    }

    const QString todayStr = QDate::currentDate().toString(Qt::ISODate);
    if (m_dbManager->toggleHabitLog(id, todayStr)) {
        refresh();
        return true;
    }
    return false;
}