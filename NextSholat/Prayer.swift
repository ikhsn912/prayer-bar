import Foundation

struct Prayer: Identifiable, Codable {
    let id = UUID()
    let name: String
    let time: String   // "HH:mm" display string
    let date: Date     // absolute Date in local tz, used for comparisons
    let icon: String
}
