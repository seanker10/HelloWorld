import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var healthKitManager: HealthKitManager
    @Query(sort: \WorkoutLog.date, order: .reverse) private var workoutLogs: [WorkoutLog]

    @State private var selectedDate = Date()
    @State private var selectedMonth = Date()
    @State private var showingSyncHealth = false
    @State private var isSyncingHealth = false

    private var calendar = Calendar.current

    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: selectedMonth)
    }

    private var daysInMonth: [Date] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: selectedMonth),
              let monthFirstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start) else {
            return []
        }

        let dates = calendar.generateDates(
            inside: monthInterval,
            matching: DateComponents(hour: 0, minute: 0, second: 0)
        )

        return dates
    }

    private var logsForSelectedDate: [WorkoutLog] {
        workoutLogs.filter { log in
            calendar.isDate(log.date, inSameDayAs: selectedDate)
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Month navigation
                monthNavigationView

                // Calendar grid
                calendarGridView

                Divider()
                    .padding(.vertical)

                // Selected date workouts
                selectedDateWorkoutsView
            }
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingSyncHealth = true }) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .foregroundColor(.orange)
                    }
                }
            }
            .alert("Sync with Apple Health", isPresented: $showingSyncHealth) {
                Button("Cancel", role: .cancel) { }
                Button("Sync") {
                    syncWithAppleHealth()
                }
            } message: {
                Text("Import workouts from Apple Health and Apple Watch?")
            }
        }
    }

    private var monthNavigationView: some View {
        HStack {
            Button(action: previousMonth) {
                Image(systemName: "chevron.left")
                    .foregroundColor(.orange)
            }

            Spacer()

            Text(monthYearString)
                .font(.headline)

            Spacer()

            Button(action: nextMonth) {
                Image(systemName: "chevron.right")
                    .foregroundColor(.orange)
            }
        }
        .padding()
    }

    private var calendarGridView: some View {
        VStack(spacing: 8) {
            // Day headers
            HStack(spacing: 0) {
                ForEach(calendar.shortWeekdaySymbols, id: \.self) { day in
                    Text(day)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal)

            // Calendar days
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(daysInMonth, id: \.self) { date in
                    CalendarDayCell(
                        date: date,
                        isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                        isCurrentMonth: calendar.isDate(date, equalTo: selectedMonth, toGranularity: .month),
                        workoutCount: workoutCount(for: date)
                    )
                    .onTapGesture {
                        selectedDate = date
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private var selectedDateWorkoutsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(selectedDateString)
                .font(.headline)
                .padding(.horizontal)

            if logsForSelectedDate.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "calendar.badge.exclamationmark")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary)

                    Text("No workouts logged")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(logsForSelectedDate) { log in
                            NavigationLink(destination: WorkoutLogDetailView(workoutLog: log)) {
                                WorkoutLogCard(workoutLog: log)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }

    private var selectedDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d, yyyy"
        return formatter.string(from: selectedDate)
    }

    private func workoutCount(for date: Date) -> Int {
        workoutLogs.filter { log in
            calendar.isDate(log.date, inSameDayAs: date)
        }.count
    }

    private func previousMonth() {
        if let newMonth = calendar.date(byAdding: .month, value: -1, to: selectedMonth) {
            selectedMonth = newMonth
        }
    }

    private func nextMonth() {
        if let newMonth = calendar.date(byAdding: .month, value: 1, to: selectedMonth) {
            selectedMonth = newMonth
        }
    }

    private func syncWithAppleHealth() {
        isSyncingHealth = true

        healthKitManager.fetchRecentWorkouts { hkWorkouts in
            for hkWorkout in hkWorkouts {
                // Check if workout already exists
                let uuid = hkWorkout.uuid.uuidString
                let existingLog = workoutLogs.first { $0.appleWorkoutUUID == uuid }

                if existingLog == nil {
                    let workoutLog = healthKitManager.convertHKWorkoutToLog(hkWorkout)
                    modelContext.insert(workoutLog)
                }
            }

            try? modelContext.save()
            isSyncingHealth = false
        }
    }
}

struct CalendarDayCell: View {
    let date: Date
    let isSelected: Bool
    let isCurrentMonth: Bool
    let workoutCount: Int

    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    var body: some View {
        VStack(spacing: 4) {
            Text(dayNumber)
                .font(.system(size: 14, weight: isSelected ? .bold : .regular))
                .foregroundColor(foregroundColor)
                .frame(width: 32, height: 32)
                .background(backgroundColor)
                .clipShape(Circle())

            // Workout indicators
            if workoutCount > 0 {
                HStack(spacing: 2) {
                    ForEach(0..<min(workoutCount, 3), id: \.self) { _ in
                        Circle()
                            .fill(Color.orange)
                            .frame(width: 4, height: 4)
                    }
                }
            }
        }
        .frame(height: 50)
        .opacity(isCurrentMonth ? 1.0 : 0.3)
    }

    private var foregroundColor: Color {
        if isSelected {
            return .white
        } else if isToday {
            return .orange
        } else {
            return .primary
        }
    }

    private var backgroundColor: Color {
        if isSelected {
            return .orange
        } else if isToday {
            return .orange.opacity(0.2)
        } else {
            return .clear
        }
    }
}

struct WorkoutLogCard: View {
    let workoutLog: WorkoutLog

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(workoutLog.workoutName)
                        .font(.headline)
                        .foregroundColor(.primary)

                    if workoutLog.isFromAppleWatch {
                        Image(systemName: "applewatch")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }

                HStack {
                    Label("\(workoutLog.duration) min", systemImage: "clock")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if let calories = workoutLog.caloriesBurned {
                        Text("•")
                            .foregroundColor(.secondary)

                        Label("\(calories) cal", systemImage: "flame")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    if let hr = workoutLog.heartRateAverage {
                        Text("•")
                            .foregroundColor(.secondary)

                        Label("\(hr) bpm", systemImage: "heart")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Text(workoutLog.focusArea.rawValue)
                    .font(.caption)
                    .foregroundColor(.orange)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.caption)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(10)
    }
}

extension Calendar {
    func generateDates(
        inside interval: DateInterval,
        matching components: DateComponents
    ) -> [Date] {
        var dates: [Date] = []
        dates.append(interval.start)

        enumerateDates(
            startingAfter: interval.start,
            matching: components,
            matchingPolicy: .nextTime
        ) { date, _, stop in
            if let date = date {
                if date < interval.end {
                    dates.append(date)
                } else {
                    stop = true
                }
            }
        }

        return dates
    }
}
