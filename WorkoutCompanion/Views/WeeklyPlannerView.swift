import SwiftUI
import SwiftData

struct WeeklyPlannerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Workout.scheduledDate) private var workouts: [Workout]
    @State private var showingWorkoutBuilder = false
    @State private var selectedDate = Date()

    private var weekDates: [Date] {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: selectedDate)
        let daysToSubtract = weekday - calendar.firstWeekday
        guard let weekStart = calendar.date(byAdding: .day, value: -daysToSubtract, to: selectedDate) else {
            return []
        }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: weekStart) }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Week selector
                weekSelector

                Divider()

                // Workouts list
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(weekDates, id: \.self) { date in
                            DayWorkoutSection(date: date, workouts: workoutsForDate(date))
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Weekly Plan")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingWorkoutBuilder = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.orange)
                    }
                }
            }
            .sheet(isPresented: $showingWorkoutBuilder) {
                WorkoutBuilderView(selectedDate: selectedDate)
            }
        }
    }

    private var weekSelector: some View {
        HStack {
            Button(action: previousWeek) {
                Image(systemName: "chevron.left")
                    .foregroundColor(.orange)
            }

            Spacer()

            Text(weekRangeText)
                .font(.headline)

            Spacer()

            Button(action: nextWeek) {
                Image(systemName: "chevron.right")
                    .foregroundColor(.orange)
            }
        }
        .padding()
    }

    private var weekRangeText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let start = weekDates.first ?? selectedDate
        let end = weekDates.last ?? selectedDate
        return "\(formatter.string(from: start)) - \(formatter.string(from: end))"
    }

    private func previousWeek() {
        selectedDate = Calendar.current.date(byAdding: .day, value: -7, to: selectedDate) ?? selectedDate
    }

    private func nextWeek() {
        selectedDate = Calendar.current.date(byAdding: .day, value: 7, to: selectedDate) ?? selectedDate
    }

    private func workoutsForDate(_ date: Date) -> [Workout] {
        workouts.filter { workout in
            guard let scheduledDate = workout.scheduledDate else { return false }
            return Calendar.current.isDate(scheduledDate, inSameDayAs: date)
        }
    }
}

struct DayWorkoutSection: View {
    let date: Date
    let workouts: [Workout]
    @State private var showingWorkoutBuilder = false

    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    private var dayText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    private var dateText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(dayText)
                        .font(.subheadline)
                        .foregroundColor(isToday ? .orange : .secondary)
                    Text(dateText)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(isToday ? .orange : .primary)
                }

                Spacer()

                Button(action: { showingWorkoutBuilder = true }) {
                    Image(systemName: "plus.circle")
                        .foregroundColor(.orange)
                }
            }

            if workouts.isEmpty {
                Text("Rest day")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.vertical, 8)
            } else {
                ForEach(workouts) { workout in
                    NavigationLink(destination: WorkoutDetailView(workout: workout)) {
                        WorkoutCard(workout: workout)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding()
        .background(isToday ? Color.orange.opacity(0.1) : Color.gray.opacity(0.05))
        .cornerRadius(12)
        .sheet(isPresented: $showingWorkoutBuilder) {
            WorkoutBuilderView(selectedDate: date)
        }
    }
}

struct WorkoutCard: View {
    let workout: Workout

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(workout.name)
                    .font(.headline)
                    .foregroundColor(.primary)

                HStack {
                    Label(workout.workoutType.rawValue, systemImage: workoutIcon)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text("•")
                        .foregroundColor(.secondary)

                    Text(workout.focusArea.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text("•")
                        .foregroundColor(.secondary)

                    Text("\(workout.duration) min")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.caption)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }

    private var workoutIcon: String {
        switch workout.workoutType {
        case .weightTraining: return "dumbbell.fill"
        case .running: return "figure.run"
        case .cycling: return "bicycle"
        case .yoga, .hotYoga: return "figure.mind.and.body"
        case .hiit: return "bolt.fill"
        case .cardio: return "heart.fill"
        case .flexibility: return "figure.flexibility"
        case .other: return "figure.mixed.cardio"
        }
    }
}
