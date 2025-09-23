import SwiftUI

struct SchedulePreviewView: View {
    @Binding var schedule: [ScheduledEvent]
    @Environment(\.dismiss) var dismiss // To close the sheet

    var onSave: ([ScheduledEvent]) -> Void // A function to call when saving

    var body: some View {
        VStack {
            Text("Preview Schedule")
                .font(.largeTitle)
                .padding()

            List($schedule) { $event in
                VStack(alignment: .leading) {
                    TextField("Title", text: $event.title)
                        .font(.headline)

                    DatePicker("Start", selection: Binding(
                        get: { date(from: event.start_time) },
                        set: { event.start_time = string(from: $0) }
                    ))
                    
                    DatePicker("End", selection: Binding(
                        get: { date(from: event.end_time) },
                        set: { event.end_time = string(from: $0) }
                    ))
                }
                .padding(.vertical, 5)
            }

            HStack {
                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Spacer()

                Button("Save to Calendar") {
                    onSave(schedule)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
            .padding()
        }
        .frame(minWidth: 500, minHeight: 600)
    }

    // Helper functions to convert between String and Date for the DatePicker
    private func date(from string: String) -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.date(from: string) ?? Date()
    }

    private func string(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: date)
    }
}