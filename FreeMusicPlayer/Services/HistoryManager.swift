import Foundation

class HistoryManager: ObservableObject {
    static let shared = HistoryManager()
    
    @Published var history: [HistoryItem] = []
    
    private init() {
        loadHistory()
    }
    
    private var historyFileURL: URL {
        let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
        return URL(fileURLWithPath: documentsPath).appendingPathComponent("play_history.json")
    }
    
    func addToHistory(_ musicItem: MusicItem) {
        let historyItem = HistoryItem(musicItem: musicItem, playDate: Date())
        history.insert(historyItem, at: 0)
        
        if history.count > 100 {
            history.removeLast()
        }
        
        saveHistory()
    }
    
    func clearHistory() {
        history.removeAll()
        saveHistory()
    }
    
    private func saveHistory() {
        do {
            let data = try JSONEncoder().encode(history)
            try data.write(to: historyFileURL)
        } catch {
            print("保存历史记录失败: \(error)")
        }
    }
    
    private func loadHistory() {
        do {
            let data = try Data(contentsOf: historyFileURL)
            history = try JSONDecoder().decode([HistoryItem].self, from: data)
        } catch {
            print("加载历史记录失败: \(error)")
            history = []
        }
    }
}
