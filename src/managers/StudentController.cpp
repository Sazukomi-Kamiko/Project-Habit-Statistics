#include "managers/StudentController.h"

#include <QVariantMap>
#include <QDate>
#include <QMap>
#include <QtMath>

StudentController::StudentController(DatabaseManager *dbManager,
                                     HabitModel *habitModel,
                                     QObject *parent)
    : QObject(parent)
    , m_dbManager(dbManager)
    , m_habitModel(habitModel)
    , m_selectedYear(QDate::currentDate().year())
{
    if (m_habitModel) {
        connect(m_habitModel, &HabitModel::statsChanged, this, &StudentController::refreshAnalytics);
    }

    refreshCourses();
    refreshDeadlines();
    refreshAnalytics();
    refreshWallet();
    refreshGpa();
}

// ============================================================
// GETTERS
// ============================================================

QVariantList StudentController::courses() const { return m_courses; }
QVariantList StudentController::deadlines() const { return m_deadlines; }
int StudentController::pendingDeadlineCount() const { return m_pendingDeadlineCount; }

int StudentController::selectedYear() const { return m_selectedYear; }
void StudentController::setSelectedYear(int year)
{
    const int clamped = qBound(2020, year, 2100);
    if (m_selectedYear == clamped) {
        return;
    }
    m_selectedYear = clamped;
    refreshAnalytics();
}

QVariantList StudentController::yearMonthsData() const { return m_yearMonthsData; }
int StudentController::yearTotalCompletions() const { return m_yearTotalCompletions; }
int StudentController::yearActiveDays() const { return m_yearActiveDays; }
QString StudentController::bestMonthName() const { return m_bestMonthName; }
int StudentController::weeklyRatePercent() const { return m_weeklyRatePercent; }
int StudentController::totalCompletionsAllTime() const { return m_totalCompletionsAllTime; }
int StudentController::longestStreakEver() const { return m_longestStreakEver; }
QString StudentController::mostConsistentHabit() const { return m_mostConsistentHabit; }
QString StudentController::mostMissedHabit() const { return m_mostMissedHabit; }
QVariantList StudentController::last7DaysStats() const { return m_last7DaysStats; }

int StudentController::monthlyBudget() const { return m_monthlyBudget; }
int StudentController::paydayDay() const { return m_paydayDay; }
int StudentController::totalSpentThisMonth() const { return m_totalSpentThisMonth; }
int StudentController::remainingBudget() const { return m_remainingBudget; }
int StudentController::daysUntilPayday() const { return m_daysUntilPayday; }
int StudentController::dailySafeLimit() const { return m_dailySafeLimit; }
int StudentController::spentToday() const { return m_spentToday; }
QVariantList StudentController::expenses() const { return m_expenses; }
QVariantList StudentController::expenseCategorySummary() const { return m_expenseCategorySummary; }

QVariantList StudentController::gpaCourses() const { return m_gpaCourses; }
double StudentController::projectedIps() const { return m_projectedIps; }
int StudentController::totalCredits() const { return m_totalCredits; }

// ============================================================
// ABSEN GUARD (COURSES)
// ============================================================

void StudentController::refreshCourses()
{
    m_courses.clear();
    if (!m_dbManager) {
        emit coursesChanged();
        return;
    }

    const QList<CourseRecord> records = m_dbManager->getAllCourses();
    for (const CourseRecord &c : records) {
        const int total = c.totalMeetings > 0 ? c.totalMeetings : 14;
        const int absent = qBound(0, c.absentCount, total);
        const int maxAllowedAbsent = qFloor(total * 0.25);
        const int remainingQuota = maxAllowedAbsent - absent;
        const int attendancePct = qRound((static_cast<double>(total - absent) / total) * 100.0);

        QString statusText;
        QString statusLevel;
        if (remainingQuota >= 2) {
            statusLevel = QStringLiteral("safe");
            statusText = QStringLiteral("Aman • Sisa %1 jatah bolos").arg(remainingQuota);
        } else if (remainingQuota == 1) {
            statusLevel = QStringLiteral("warning");
            statusText = QStringLiteral("Hati-hati • Sisa 1 jatah lagi");
        } else if (remainingQuota == 0) {
            statusLevel = QStringLiteral("danger");
            statusText = QStringLiteral("Batas Maksimal • Wajib Hadir!");
        } else {
            statusLevel = QStringLiteral("danger");
            statusText = QStringLiteral("Di Bawah 75% • Terancam UAS");
        }

        QVariantMap item;
        item.insert(QStringLiteral("courseId"), c.id);
        item.insert(QStringLiteral("name"), c.name);
        item.insert(QStringLiteral("totalMeetings"), total);
        item.insert(QStringLiteral("absentCount"), absent);
        item.insert(QStringLiteral("maxAllowedAbsent"), maxAllowedAbsent);
        item.insert(QStringLiteral("remainingQuota"), remainingQuota);
        item.insert(QStringLiteral("attendancePct"), attendancePct);
        item.insert(QStringLiteral("statusLevel"), statusLevel);
        item.insert(QStringLiteral("statusText"), statusText);
        m_courses.append(item);
    }

    emit coursesChanged();
}

bool StudentController::addCourse(const QString &name, int totalMeetings)
{
    if (!m_dbManager || name.trimmed().isEmpty()) {
        return false;
    }

    CourseRecord rec;
    rec.name = name.trimmed();
    rec.totalMeetings = totalMeetings > 0 ? totalMeetings : 14;
    rec.absentCount = 0;

    if (m_dbManager->createCourse(rec)) {
        refreshCourses();
        return true;
    }
    return false;
}

bool StudentController::changeAbsent(int courseId, int currentAbsent, int delta, int totalMeetings)
{
    if (!m_dbManager) {
        return false;
    }

    const int nextVal = qBound(0, currentAbsent + delta, totalMeetings);
    if (m_dbManager->updateCourseAbsent(courseId, nextVal)) {
        refreshCourses();
        return true;
    }
    return false;
}

bool StudentController::deleteCourse(int courseId)
{
    if (!m_dbManager) {
        return false;
    }

    if (m_dbManager->deleteCourse(courseId)) {
        refreshCourses();
        return true;
    }
    return false;
}

// ============================================================
// DEADLINE RADAR
// ============================================================

void StudentController::refreshDeadlines()
{
    m_deadlines.clear();
    m_pendingDeadlineCount = 0;

    if (!m_dbManager) {
        emit deadlinesChanged();
        return;
    }

    const QDate today = QDate::currentDate();
    const QList<DeadlineRecord> records = m_dbManager->getAllDeadlines();

    for (const DeadlineRecord &d : records) {
        if (!d.isDone) {
            ++m_pendingDeadlineCount;
        }

        const QDate due = QDate::fromString(d.dueDate, Qt::ISODate);
        const int daysLeft = due.isValid() ? static_cast<int>(today.daysTo(due)) : 0;

        QString badgeText;
        QString urgency;
        if (d.isDone) {
            badgeText = QStringLiteral("Selesai");
            urgency = QStringLiteral("done");
        } else if (daysLeft < 0) {
            badgeText = QStringLiteral("Lewat %1h").arg(qAbs(daysLeft));
            urgency = QStringLiteral("urgent");
        } else if (daysLeft == 0) {
            badgeText = QStringLiteral("Hari Ini!");
            urgency = QStringLiteral("urgent");
        } else if (daysLeft == 1) {
            badgeText = QStringLiteral("Besok!");
            urgency = QStringLiteral("warning");
        } else {
            badgeText = QStringLiteral("H-%1").arg(daysLeft);
            urgency = (daysLeft <= 3) ? QStringLiteral("warning") : QStringLiteral("normal");
        }

        QVariantMap item;
        item.insert(QStringLiteral("deadlineId"), d.id);
        item.insert(QStringLiteral("title"), d.title);
        item.insert(QStringLiteral("courseName"), d.courseName);
        item.insert(QStringLiteral("dueDate"), due.isValid() ? due.toString(QStringLiteral("dd MMM yyyy")) : d.dueDate);
        item.insert(QStringLiteral("isDone"), d.isDone);
        item.insert(QStringLiteral("badgeText"), badgeText);
        item.insert(QStringLiteral("urgency"), urgency);
        m_deadlines.append(item);
    }

    emit deadlinesChanged();
}

bool StudentController::addDeadlineDays(const QString &title, const QString &courseName, int daysFromToday)
{
    if (!m_dbManager || title.trimmed().isEmpty()) {
        return false;
    }

    const QDate targetDate = QDate::currentDate().addDays(qMax(0, daysFromToday));
    DeadlineRecord rec;
    rec.title = title.trimmed();
    rec.courseName = courseName.trimmed().isEmpty() ? QStringLiteral("Umum") : courseName.trimmed();
    rec.dueDate = targetDate.toString(Qt::ISODate);

    if (m_dbManager->createDeadline(rec)) {
        refreshDeadlines();
        return true;
    }
    return false;
}

bool StudentController::toggleDeadline(int deadlineId)
{
    if (!m_dbManager) {
        return false;
    }

    if (m_dbManager->toggleDeadlineDone(deadlineId)) {
        refreshDeadlines();
        return true;
    }
    return false;
}

bool StudentController::deleteDeadline(int deadlineId)
{
    if (!m_dbManager) {
        return false;
    }

    if (m_dbManager->deleteDeadline(deadlineId)) {
        refreshDeadlines();
        return true;
    }
    return false;
}

// ============================================================
// TEMPLATE KAMPUS (1-KLIK)
// ============================================================

int StudentController::applyCampusTemplate(const QString &templateKey)
{
    if (!m_habitModel) {
        return 0;
    }

    struct TemplateItem {
        QString name;
        QString desc;
        QString icon;
        QString color;
        QString category;
    };

    QList<TemplateItem> items;

    if (templateKey == QStringLiteral("uts_uas")) {
        items = {
            {QStringLiteral("Latihan Soal 1 Paket"), QStringLiteral("Fokus bahas soal tahun lalu"), QStringLiteral("🎯"), QStringLiteral("#FF6B7A"), QStringLiteral("Siang")},
            {QStringLiteral("Review Ringkasan Materi"), QStringLiteral("30 menit sebelum tidur"), QStringLiteral("📚"), QStringLiteral("#6C8CFF"), QStringLiteral("Malam")},
            {QStringLiteral("Tidur Maksimal Jam 23.00"), QStringLiteral("Jaga fokus saat ujian"), QStringLiteral("🛌"), QStringLiteral("#A78BFA"), QStringLiteral("Malam")}
        };
    } else if (templateKey == QStringLiteral("skripsi")) {
        items = {
            {QStringLiteral("Nulis Skripsi Min. 300 Kata"), QStringLiteral("Konsisten tiap hari"), QStringLiteral("💻"), QStringLiteral("#6C8CFF"), QStringLiteral("Pagi")},
            {QStringLiteral("Baca 2 Jurnal Referensi"), QStringLiteral("Catat poin sitasi penting"), QStringLiteral("📚"), QStringLiteral("#38BDF8"), QStringLiteral("Siang")},
            {QStringLiteral("Backup File Skripsi ke Cloud"), QStringLiteral("Anti file hilang mendadak"), QStringLiteral("⚡"), QStringLiteral("#39C98A"), QStringLiteral("Malam")}
        };
    } else if (templateKey == QStringLiteral("organisasi")) {
        items = {
            {QStringLiteral("Cek Jadwal Kuliah & Rapat"), QStringLiteral("Atur prioritas harian"), QStringLiteral("🎯"), QStringLiteral("#FFB547"), QStringLiteral("Pagi")},
            {QStringLiteral("Cicil Tugas Kuliah 30 Menit"), QStringLiteral("Jangan sampai keteteran"), QStringLiteral("📚"), QStringLiteral("#6C8CFF"), QStringLiteral("Siang")},
            {QStringLiteral("Minum Air Putih 2 Liter"), QStringLiteral("Biar tidak gampang tumbang"), QStringLiteral("💧"), QStringLiteral("#38BDF8"), QStringLiteral("Pagi")}
        };
    } else if (templateKey == QStringLiteral("sleep_fix")) {
        items = {
            {QStringLiteral("Kena Matahari Pagi 10 Menit"), QStringLiteral("Reset jam biologis"), QStringLiteral("🏃"), QStringLiteral("#FFB547"), QStringLiteral("Pagi")},
            {QStringLiteral("Stop Kopi Setelah Jam 16.00"), QStringLiteral("Biar malam gampang tidur"), QStringLiteral("💧"), QStringLiteral("#39C98A"), QStringLiteral("Siang")},
            {QStringLiteral("Taruh HP 30 Menit Sebelum Tidur"), QStringLiteral("Tidur lebih nyenyak"), QStringLiteral("🛌"), QStringLiteral("#A78BFA"), QStringLiteral("Malam")}
        };
    }

    int added = 0;
    for (const TemplateItem &t : items) {
        if (m_habitModel->addHabit(t.name, t.desc, t.icon, t.color, 1, 7, QStringLiteral("1,2,3,4,5,6,7"), t.category, QString())) {
            ++added;
        }
    }
    return added;
}

// ============================================================
// YEAR OVERVIEW HEATMAP & ANALYTICS
// ============================================================

void StudentController::changeYear(int delta)
{
    setSelectedYear(m_selectedYear + delta);
}

void StudentController::refreshAnalytics()
{
    m_yearMonthsData.clear();
    m_last7DaysStats.clear();
    m_yearTotalCompletions = 0;
    m_yearActiveDays = 0;
    m_bestMonthName = QStringLiteral("-");
    m_weeklyRatePercent = 0;
    m_totalCompletionsAllTime = 0;
    m_longestStreakEver = 0;
    m_mostConsistentHabit = QStringLiteral("-");
    m_mostMissedHabit = QStringLiteral("-");

    if (!m_dbManager) {
        emit analyticsChanged();
        return;
    }

    const QList<HabitRecord> allHabits = m_dbManager->getAllHabits();
    const int habitCount = allHabits.size();
    const int denomHabit = qMax(1, habitCount);

    // 1. Year Overview Heatmap (12 Bulan)
    static const QStringList monthNames = {
        QStringLiteral("Januari"), QStringLiteral("Februari"), QStringLiteral("Maret"),
        QStringLiteral("April"), QStringLiteral("Mei"), QStringLiteral("Juni"),
        QStringLiteral("Juli"), QStringLiteral("Agustus"), QStringLiteral("September"),
        QStringLiteral("Oktober"), QStringLiteral("November"), QStringLiteral("Desember")
    };

    const QMap<QString, int> yearCounts = m_dbManager->getCompletionCountsByYear(m_selectedYear);
    const QString todayIso = QDate::currentDate().toString(Qt::ISODate);
    int bestMonthScore = 0;

    for (int m = 1; m <= 12; ++m) {
        const QDate firstDay(m_selectedYear, m, 1);
        const int daysInMonth = firstDay.daysInMonth();
        QVariantList daysList;
        int monthTotal = 0;

        for (int d = 1; d <= daysInMonth; ++d) {
            const QDate dateObj(m_selectedYear, m, d);
            const QString iso = dateObj.toString(Qt::ISODate);
            const int cnt = yearCounts.value(iso, 0);

            if (cnt > 0) {
                monthTotal += cnt;
                m_yearTotalCompletions += cnt;
                ++m_yearActiveDays;
            }

            int level = 0;
            if (cnt > 0) {
                const double ratio = static_cast<double>(cnt) / denomHabit;
                if (ratio >= 0.95) level = 4;
                else if (ratio >= 0.65) level = 3;
                else if (ratio >= 0.35) level = 2;
                else level = 1;
            }

            QVariantMap dayMap;
            dayMap.insert(QStringLiteral("dateStr"), dateObj.toString(QStringLiteral("dd MMM yyyy")));
            dayMap.insert(QStringLiteral("dayNum"), d);
            dayMap.insert(QStringLiteral("count"), cnt);
            dayMap.insert(QStringLiteral("level"), level);
            dayMap.insert(QStringLiteral("isToday"), iso == todayIso);
            daysList.append(dayMap);
        }

        if (monthTotal > bestMonthScore) {
            bestMonthScore = monthTotal;
            m_bestMonthName = monthNames.at(m - 1);
        }

        QVariantMap monthMap;
        monthMap.insert(QStringLiteral("monthName"), monthNames.at(m - 1));
        monthMap.insert(QStringLiteral("monthCompletions"), monthTotal);
        monthMap.insert(QStringLiteral("days"), daysList);
        m_yearMonthsData.append(monthMap);
    }

    // 2. Grafik 7 Hari Terakhir & Completion Rate Mingguan
    static const QStringList shortDays = {
        QStringLiteral("Sen"), QStringLiteral("Sel"), QStringLiteral("Rab"),
        QStringLiteral("Kam"), QStringLiteral("Jum"), QStringLiteral("Sab"), QStringLiteral("Min")
    };

    const QDate today = QDate::currentDate();
    const QDate start7 = today.addDays(-6);
    const QMap<QString, int> weekCounts = m_dbManager->getCompletionCountsBetween(
        start7.toString(Qt::ISODate), today.toString(Qt::ISODate)
        );

    int totalWeekDone = 0;
    for (int i = 0; i < 7; ++i) {
        const QDate d = start7.addDays(i);
        const QString iso = d.toString(Qt::ISODate);
        const int cnt = weekCounts.value(iso, 0);
        totalWeekDone += cnt;

        const int pct = habitCount > 0 ? qMin(100, qRound((static_cast<double>(cnt) / habitCount) * 100.0)) : 0;
        const int dayIdx = d.dayOfWeek() - 1;

        QVariantMap bar;
        bar.insert(QStringLiteral("dayLabel"), (dayIdx >= 0 && dayIdx < shortDays.size()) ? shortDays.at(dayIdx) : QString());
        bar.insert(QStringLiteral("dateLabel"), d.toString(QStringLiteral("dd/MM")));
        bar.insert(QStringLiteral("count"), cnt);
        bar.insert(QStringLiteral("percent"), pct);
        bar.insert(QStringLiteral("isToday"), d == today);
        m_last7DaysStats.append(bar);
    }

    if (habitCount > 0) {
        m_weeklyRatePercent = qMin(100, qRound((static_cast<double>(totalWeekDone) / (habitCount * 7.0)) * 100.0));
    }

    // 3. Statistik Total, Longest Streak, & Insights Habit
    m_totalCompletionsAllTime = m_dbManager->getTotalCompletionsAllTime();

    if (!allHabits.isEmpty()) {
        int bestCount = -1;
        int worstCount = 999999;
        QString bestName;
        QString worstName;

        for (const HabitRecord &h : allHabits) {
            const int ls = m_dbManager->calculateLongestStreakForHabit(h.id);
            if (ls > m_longestStreakEver) {
                m_longestStreakEver = ls;
            }

            const int c30 = m_dbManager->getHabitCompletionCountLastDays(h.id, 30);
            if (c30 > bestCount) {
                bestCount = c30;
                bestName = h.name;
            }
            if (c30 < worstCount) {
                worstCount = c30;
                worstName = h.name;
            }
        }

        m_mostConsistentHabit = QStringLiteral("%1 (%2x / 30 hari)").arg(bestName).arg(bestCount);
        if (allHabits.size() == 1 && bestCount > 0) {
            m_mostMissedHabit = QStringLiteral("Semua habit terjaga baik");
        } else {
            m_mostMissedHabit = QStringLiteral("%1 (%2x / 30 hari)").arg(worstName).arg(worstCount);
        }
    }

    emit analyticsChanged();
}

// ============================================================
// DOMPET ANAK KOS (PENGELUARAN KOST)
// ============================================================

QString StudentController::formatRupiah(int amount) const
{
    const bool negative = amount < 0;
    const qint64 absVal = qAbs(static_cast<qint64>(amount));
    const QString digits = QString::number(absVal);
    QString formatted;
    int count = 0;

    for (int i = digits.size() - 1; i >= 0; --i) {
        if (count > 0 && count % 3 == 0) {
            formatted.prepend(QLatin1Char('.'));
        }
        formatted.prepend(digits.at(i));
        ++count;
    }

    return negative ? (QStringLiteral("-Rp") + formatted) : (QStringLiteral("Rp") + formatted);
}

void StudentController::refreshWallet()
{
    m_expenses.clear();
    m_expenseCategorySummary.clear();
    m_totalSpentThisMonth = 0;
    m_spentToday = 0;

    if (!m_dbManager) {
        emit walletChanged();
        return;
    }

    m_monthlyBudget = qMax(0, m_dbManager->getSetting(QStringLiteral("kos_monthly_budget"), QStringLiteral("1500000")).toInt());
    m_paydayDay = qBound(1, m_dbManager->getSetting(QStringLiteral("kos_payday_day"), QStringLiteral("1")).toInt(), 31);

    const QDate today = QDate::currentDate();
    const QString todayIso = today.toString(Qt::ISODate);
    const QList<ExpenseRecord> monthExpenses = m_dbManager->getExpensesForMonth(today.year(), today.month());

    QMap<QString, int> categoryTotals;
    for (const ExpenseRecord &e : monthExpenses) {
        m_totalSpentThisMonth += e.amount;
        if (e.expenseDate == todayIso) {
            m_spentToday += e.amount;
        }
        categoryTotals[e.category] += e.amount;

        const QDate d = QDate::fromString(e.expenseDate, Qt::ISODate);
        QVariantMap item;
        item.insert(QStringLiteral("expenseId"), e.id);
        item.insert(QStringLiteral("title"), e.title);
        item.insert(QStringLiteral("category"), e.category);
        item.insert(QStringLiteral("amount"), e.amount);
        item.insert(QStringLiteral("amountText"), formatRupiah(e.amount));
        item.insert(QStringLiteral("dateText"), d.isValid() ? d.toString(QStringLiteral("dd MMM")) : e.expenseDate);
        m_expenses.append(item);
    }

    // Ringkasan pengeluaran per kategori
    static const QStringList categoryOrder = {
        QStringLiteral("Makan"), QStringLiteral("Ngopi"), QStringLiteral("Transport"),
        QStringLiteral("Tugas"), QStringLiteral("Kost"), QStringLiteral("Lainnya")
    };

    for (const QString &cat : categoryOrder) {
        const int val = categoryTotals.value(cat, 0);
        if (val > 0) {
            const int pct = m_totalSpentThisMonth > 0
                                ? qRound((static_cast<double>(val) / m_totalSpentThisMonth) * 100.0)
                                : 0;
            QVariantMap catItem;
            catItem.insert(QStringLiteral("category"), cat);
            catItem.insert(QStringLiteral("amountText"), formatRupiah(val));
            catItem.insert(QStringLiteral("percent"), pct);
            m_expenseCategorySummary.append(catItem);
        }
    }

    // Hitung sisa saldo & sisa hari menuju tanggal kiriman berikutnya
    m_remainingBudget = m_monthlyBudget - m_totalSpentThisMonth;

    const int clampedThis = qBound(1, m_paydayDay, today.daysInMonth());
    QDate candidate(today.year(), today.month(), clampedThis);
    QDate nextPayday;
    if (candidate <= today) {
        const QDate nextMonth = today.addMonths(1);
        const int clampedNext = qBound(1, m_paydayDay, nextMonth.daysInMonth());
        nextPayday = QDate(nextMonth.year(), nextMonth.month(), clampedNext);
    } else {
        nextPayday = candidate;
    }

    m_daysUntilPayday = qMax(1, static_cast<int>(today.daysTo(nextPayday)));
    m_dailySafeLimit = m_remainingBudget > 0 ? (m_remainingBudget / m_daysUntilPayday) : 0;

    emit walletChanged();
}

bool StudentController::updateWalletConfig(int budget, int paydayDay)
{
    if (!m_dbManager || budget < 0) {
        return false;
    }

    const int safeDay = qBound(1, paydayDay, 31);
    m_dbManager->setSetting(QStringLiteral("kos_monthly_budget"), QString::number(budget));
    m_dbManager->setSetting(QStringLiteral("kos_payday_day"), QString::number(safeDay));
    refreshWallet();
    return true;
}

bool StudentController::addExpense(const QString &title, const QString &category, int amount)
{
    if (!m_dbManager || title.trimmed().isEmpty() || amount <= 0) {
        return false;
    }

    ExpenseRecord rec;
    rec.title = title.trimmed();
    rec.category = category.trimmed().isEmpty() ? QStringLiteral("Makan") : category.trimmed();
    rec.amount = amount;
    rec.expenseDate = QDate::currentDate().toString(Qt::ISODate);

    if (m_dbManager->createExpense(rec)) {
        refreshWallet();
        return true;
    }
    return false;
}

bool StudentController::deleteExpense(int expenseId)
{
    if (!m_dbManager) {
        return false;
    }

    if (m_dbManager->deleteExpense(expenseId)) {
        refreshWallet();
        return true;
    }
    return false;
}

// ============================================================
// SIMULASI IP (IPS SEMESTER)
// ============================================================

double StudentController::gradeToPoint(const QString &grade)
{
    const QString g = grade.trimmed().toUpper();
    if (g == QStringLiteral("A")) return 4.0;
    if (g == QStringLiteral("AB") || g == QStringLiteral("A-")) return 3.5;
    if (g == QStringLiteral("B")) return 3.0;
    if (g == QStringLiteral("BC") || g == QStringLiteral("B-")) return 2.5;
    if (g == QStringLiteral("C")) return 2.0;
    if (g == QStringLiteral("D")) return 1.0;
    return 0.0;
}

void StudentController::refreshGpa()
{
    m_gpaCourses.clear();
    m_totalCredits = 0;
    m_projectedIps = 0.0;

    if (!m_dbManager) {
        emit gpaChanged();
        return;
    }

    const QList<GpaCourseRecord> list = m_dbManager->getAllGpaCourses();
    double weightedSum = 0.0;

    for (const GpaCourseRecord &c : list) {
        const double pts = gradeToPoint(c.grade);
        m_totalCredits += c.credits;
        weightedSum += (pts * c.credits);

        QVariantMap item;
        item.insert(QStringLiteral("gpaId"), c.id);
        item.insert(QStringLiteral("name"), c.name);
        item.insert(QStringLiteral("credits"), c.credits);
        item.insert(QStringLiteral("grade"), c.grade);
        item.insert(QStringLiteral("gradePoint"), pts);
        m_gpaCourses.append(item);
    }

    if (m_totalCredits > 0) {
        m_projectedIps = weightedSum / static_cast<double>(m_totalCredits);
    }

    emit gpaChanged();
}

bool StudentController::addGpaCourse(const QString &name, int credits, const QString &grade)
{
    if (!m_dbManager || name.trimmed().isEmpty()) {
        return false;
    }

    GpaCourseRecord rec;
    rec.name = name.trimmed();
    rec.credits = qBound(1, credits, 6);
    rec.grade = grade.trimmed().isEmpty() ? QStringLiteral("A") : grade.trimmed().toUpper();

    if (m_dbManager->createGpaCourse(rec)) {
        refreshGpa();
        return true;
    }
    return false;
}

bool StudentController::updateGpaGrade(int courseId, const QString &grade)
{
    if (!m_dbManager) {
        return false;
    }

    if (m_dbManager->updateGpaCourseGrade(courseId, grade.trimmed().toUpper())) {
        refreshGpa();
        return true;
    }
    return false;
}

bool StudentController::deleteGpaCourse(int courseId)
{
    if (!m_dbManager) {
        return false;
    }

    if (m_dbManager->deleteGpaCourse(courseId)) {
        refreshGpa();
        return true;
    }
    return false;
}