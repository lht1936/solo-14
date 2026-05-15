import Foundation
import Combine

class MusicSearchViewModel: ObservableObject {
    @Published var searchKeyword = ""
    @Published var selectedPlatform: SourcePlatform = .douyin
    @Published var searchResults: [MusicItem] = []
    @Published var isSearching = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    func search() {
        guard !searchKeyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "请输入搜索关键词"
            return
        }
        
        isSearching = true
        errorMessage = nil
        searchResults = []
        
        SearchService.shared.searchMusic(keyword: searchKeyword, platform: selectedPlatform) { [weak self] result in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isSearching = false
                
                switch result {
                case .success(let items):
                    self.searchResults = items
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
