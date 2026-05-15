import Foundation

struct HistoryItem: Identifiable, Codable, Equatable {
    let id = UUID()
    let musicItem: MusicItem
    let playDate: Date
    
    enum CodingKeys: String, CodingKey {
        case musicItem, playDate
    }
    
    static func == (lhs: HistoryItem, rhs: HistoryItem) -> Bool {
        lhs.id == rhs.id
    }
}
