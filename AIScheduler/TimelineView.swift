import SwiftUI

struct TimelineView: View {
    let schedule: [ScheduledEvent]
    
    // Define the time range for the timeline (e.g., 8 AM to 6 PM)
    private let startHour = 8
    private let endHour = 18 // 6 PM
    
    var body: some View {
        // Use a GeometryReader to get the available height for drawing
        GeometryReader { geometry in
            let totalHours = CGFloat(endHour - startHour)
            let hourHeight = geometry.size.height / totalHours

            ZStack(alignment: .top) {
                // --- 1. Draw the background hour lines ---
                VStack(spacing: 0) {
                    ForEach(startHour..<endHour, id: \.self) { hour in
                        HStack {
                            Text(hour > 12 ? "\(hour - 12) PM" : "\(hour) AM")
                                .font(.caption)
                                .frame(width: 50, alignment: .trailing)
                            
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.gray.opacity(0.3))
                        }
                        .frame(height: hourHeight)
                    }
                }
                
                // --- 2. Draw the events on top ---
                ForEach(schedule) { event in
                    // Calculate the position and height of the event block
                    let eventTopOffset = calculateOffset(for: event.start_time, hourHeight: hourHeight)
                    let eventHeight = calculateHeight(from: event.start_time, to: event.end_time, hourHeight: hourHeight)

                    // Only draw events that are at least partially within the timeline's hours
                    if eventHeight > 0 && eventTopOffset < geometry.size.height {
                        VStack(alignment: .leading) {
                            Text(event.title)
                                .font(.footnote)
                                .fontWeight(.semibold)
                                .lineLimit(1)
                            Text("\(formatTime(event.start_time)) - \(formatTime(event.end_time))")
                                .font(.caption2)
                        }
                        .padding(4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.blue.opacity(0.7))
                        .foregroundColor(.white)
                        .cornerRadius(4)
                        .shadow(radius: 2)
                        .offset(y: eventTopOffset)
                        .padding(.leading, 60) // Indent to align with hour lines
                        .frame(height: eventHeight, alignment: .top)
                    }
                }
            }
        }
        .padding(.vertical)
        .background(Color(.windowBackgroundColor))
    }
    
    // --- Helper Functions ---

    private func timeToMinutes(_ timeString: String) -> CGFloat {
        let components = Calendar.current.dateComponents([.hour, .minute], from: date(from: timeString))
        return CGFloat(components.hour ?? 0) * 60 + CGFloat(components.minute ?? 0)
    }

    private func calculateOffset(for timeString: String, hourHeight: CGFloat) -> CGFloat {
        let eventMinutes = timeToMinutes(timeString)
        let timelineStartMinutes = CGFloat(startHour) * 60
        return ((eventMinutes - timelineStartMinutes) / 60) * hourHeight
    }
    
    private func calculateHeight(from startString: String, to endString: String, hourHeight: CGFloat) -> CGFloat {
        let startMinutes = timeToMinutes(startString)
        let endMinutes = timeToMinutes(endString)
        let duration = max(0, endMinutes - startMinutes) // Ensure no negative height
        return (duration / 60) * hourHeight
    }
    
    private func formatTime(_ timeString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date(from: timeString))
    }
    
    private func date(from string: String) -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.date(from: string) ?? Date()
    }
}