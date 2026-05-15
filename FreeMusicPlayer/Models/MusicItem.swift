import Foundation

enum SourcePlatform: String, Codable {
    case douyin = "抖音"
    case bilibili = "B站"
}

struct MusicItem: Identifiable, Codable, Equatable {
    let id = UUID()
    let title: String
    let author: String
    let duration: String
    let thumbnailURL: String?
    let videoURL: String
    let audioURL: String?
    let platform: SourcePlatform
    let playCount: String?
    
    enum CodingKeys: String, CodingKey {
        case title, author, duration, thumbnailURL, videoURL, audioURL, platform, playCount
    }
    
    static func == (lhs: MusicItem, rhs: MusicItem) -> Bool {
        lhs.id == rhs.id
    }
}
