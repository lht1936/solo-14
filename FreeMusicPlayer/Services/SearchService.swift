import Foundation

class SearchService {
    static let shared = SearchService()
    
    private init() {}
    
    func searchMusic(keyword: String, platform: SourcePlatform, completion: @escaping (Result<[MusicItem], Error>) -> Void) {
        switch platform {
        case .douyin:
            searchDouyin(keyword: keyword, completion: completion)
        case .bilibili:
            searchBilibili(keyword: keyword, completion: completion)
        }
    }
    
    private func searchDouyin(keyword: String, completion: @escaping (Result<[MusicItem], Error>) -> Void) {
        let mockResults = [
            MusicItem(
                title: "\(keyword) - 热门翻唱",
                author: "音乐达人",
                duration: "3:45",
                thumbnailURL: nil,
                videoURL: "https://www.douyin.com/discover",
                audioURL: nil,
                platform: .douyin,
                playCount: "128.5万"
            ),
            MusicItem(
                title: "\(keyword) - 纯音乐版",
                author: "钢琴曲精选",
                duration: "4:20",
                thumbnailURL: nil,
                videoURL: "https://www.douyin.com/discover",
                audioURL: nil,
                platform: .douyin,
                playCount: "89.2万"
            ),
            MusicItem(
                title: "\(keyword) - DJ Remix",
                author: "电音工作室",
                duration: "5:12",
                thumbnailURL: nil,
                videoURL: "https://www.douyin.com/discover",
                audioURL: nil,
                platform: .douyin,
                playCount: "256.8万"
            )
        ]
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            completion(.success(mockResults))
        }
    }
    
    private func searchBilibili(keyword: String, completion: @escaping (Result<[MusicItem], Error>) -> Void) {
        let mockResults = [
            MusicItem(
                title: "\(keyword) - 官方MV",
                author: "B站音乐",
                duration: "4:30",
                thumbnailURL: nil,
                videoURL: "https://www.bilibili.com",
                audioURL: nil,
                platform: .bilibili,
                playCount: "520.3万"
            ),
            MusicItem(
                title: "\(keyword) - 现场版",
                author: "演唱会精选",
                duration: "5:45",
                thumbnailURL: nil,
                videoURL: "https://www.bilibili.com",
                audioURL: nil,
                platform: .bilibili,
                playCount: "312.6万"
            ),
            MusicItem(
                title: "\(keyword) - 乐器演奏",
                author: "乐器达人",
                duration: "3:58",
                thumbnailURL: nil,
                videoURL: "https://www.bilibili.com",
                audioURL: nil,
                platform: .bilibili,
                playCount: "178.9万"
            )
        ]
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            completion(.success(mockResults))
        }
    }
}
