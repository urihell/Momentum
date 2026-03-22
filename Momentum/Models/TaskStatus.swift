import Foundation

enum TaskStatus: Int, Codable, CaseIterable {
    case todo = 0
    case inProgress = 1
    case done = 2
}
