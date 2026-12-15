import SwiftUI

/// 月のカレンダー。目標を達成した日に肉球のスタンプを出す。
struct GoalCalendarView: View {
    let month: GoalCalendarMonth
    let onPrevious: () -> Void
    let onNext: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            header
            Grid(horizontalSpacing: 0, verticalSpacing: 8) {
                GridRow {
                    // 言語によっては同じ記号の曜日がある(英語の S、T)ので、位置で区別する。
                    ForEach(month.weekdaySymbols.indices, id: \.self) { index in
                        Text(month.weekdaySymbols[index])
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                .accessibilityHidden(true)
                ForEach(month.weeks, id: \.self) { week in
                    GridRow {
                        ForEach(week.indices, id: \.self) { index in
                            cell(for: week[index])
                        }
                    }
                }
            }
            // 月が変わったら、日付のマスをまとめてフェードで入れ替える。
            .id(month.monthStart)
            .transition(.opacity)
        }
        .padding(.vertical, 8)
    }

    /// 「2026年12月」のような見出しと、月を切り替えるボタン。
    private var header: some View {
        HStack {
            Button(action: onPrevious) {
                Image(systemName: "chevron.left")
                    .frame(minWidth: 44, minHeight: 44)
            }
            .disabled(!month.canGoToPrevious)
            .accessibilityLabel("前の月")
            Spacer()
            Text(month.monthStart, format: .dateTime.year().month(.wide))
                .font(.headline)
                .contentTransition(.numericText())
            Spacer()
            Button(action: onNext) {
                Image(systemName: "chevron.right")
                    .frame(minWidth: 44, minHeight: 44)
            }
            .disabled(!month.canGoToNext)
            .accessibilityLabel("次の月")
        }
        // リストの行の中でも、ボタンごとに押せるようにする。
        .buttonStyle(.borderless)
    }

    /// 1日分のマス。日付のないマスは場所だけを取る。
    @ViewBuilder
    private func cell(for day: GoalCalendarDay?) -> some View {
        if let day {
            VStack(spacing: 2) {
                Text("\(day.dayNumber)")
                    .font(.callout)
                    .fontWeight(day.isToday ? .bold : .regular)
                    .foregroundStyle(day.isToday ? Color.accentColor : Color.primary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Image(systemName: "pawprint.fill")
                    .font(.caption)
                    .foregroundStyle(Color.streakBronze)
                    .opacity(day.isAchieved ? 1 : 0)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement()
            .accessibilityLabel(accessibilityLabel(for: day))
        } else {
            Color.clear
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
        }
    }

    private func accessibilityLabel(for day: GoalCalendarDay) -> String {
        let date = day.date.formatted(.dateTime.month().day())
        return [date, day.isToday ? "今日" : nil, day.isAchieved ? "目標達成" : nil]
            .compactMap { $0 }
            .joined(separator: "、")
    }
}

#Preview("達成した日あり") {
    let today = Date()
    let records = (0..<5).map {
        DailyRecord(
            day: Calendar.current.startOfDay(for: today.addingTimeInterval(Double(-$0) * 86_400)),
            attemptCount: 20,
            correctCount: 15
        )
    }
    return List {
        GoalCalendarView(
            month: DailyGoalService().calendarMonth(from: records, today: today, monthOffset: 0),
            onPrevious: {},
            onNext: {}
        )
    }
}

#Preview("記録なし") {
    List {
        GoalCalendarView(
            month: DailyGoalService().calendarMonth(from: [], today: Date(), monthOffset: 0),
            onPrevious: {},
            onNext: {}
        )
    }
}
