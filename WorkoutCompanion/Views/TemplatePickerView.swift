import SwiftUI

struct TemplatePickerView: View {
    let templates: [WorkoutTemplate]
    let onSelect: (WorkoutTemplate) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Preset Templates")) {
                    ForEach(templates.filter { $0.isPreset }) { template in
                        Button(action: { onSelect(template) }) {
                            TemplateRow(template: template)
                        }
                    }
                }

                if !templates.filter({ !$0.isPreset }).isEmpty {
                    Section(header: Text("My Templates")) {
                        ForEach(templates.filter { !$0.isPreset }) { template in
                            Button(action: { onSelect(template) }) {
                                TemplateRow(template: template)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct TemplateRow: View {
    let template: WorkoutTemplate

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(template.name)
                .font(.headline)
                .foregroundColor(.primary)

            if let description = template.templateDescription {
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            HStack {
                Label(template.workoutType.rawValue, systemImage: "figure.strengthtraining.traditional")
                    .font(.caption)
                    .foregroundColor(.orange)

                Text("•")
                    .foregroundColor(.secondary)

                Text(template.focusArea.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text("•")
                    .foregroundColor(.secondary)

                Text("\(template.exerciseTemplates.count) exercises")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
