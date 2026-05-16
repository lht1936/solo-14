import SwiftUI
import AVFoundation

struct ContentView: View {
    @StateObject private var searchViewModel = MusicSearchViewModel()
    @StateObject private var playerViewModel = MusicPlayerViewModel()
    @StateObject private var historyManager = HistoryManager.shared
    @State private var selectedTab = 0
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            
            TabView(selection: $selectedTab) {
                searchView
                    .tabItem {
                        Image(systemName: "magnifyingglass")
                        Text("搜索")
                    }
                    .tag(0)
                
                historyView
                    .tabItem {
                        Image(systemName: "clock")
                        Text("历史")
                    }
                    .tag(1)
            }
            .padding(.top, 8)
            
            playerBar
        }
        .background(Color(NSColor.windowBackgroundColor))
    }
    
    private var headerView: some View {
        HStack {
            Text("🎵 免费音乐播放器")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Spacer()
            
            Picker("平台", selection: $searchViewModel.selectedPlatform) {
                Text("抖音").tag(SourcePlatform.douyin)
                Text("B站").tag(SourcePlatform.bilibili)
            }
            .pickerStyle(.segmented)
            .frame(width: 150)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color(NSColor.controlBackgroundColor))
    }
    
    private var searchView: some View {
        VStack(spacing: 16) {
            searchBar
            
            if let errorMessage = searchViewModel.errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.subheadline)
            }
            
            if searchViewModel.isSearching {
                ProgressView("搜索中...")
                    .progressViewStyle(.linear)
            }
            
            if !searchViewModel.searchResults.isEmpty && !searchViewModel.isSearching {
                searchResultsList
            } else if searchViewModel.searchResults.isEmpty && !searchViewModel.isSearching {
                    emptyStateView
                }
            }
            .padding(.horizontal, 20)
        }
    
    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("输入歌名搜索...", text: $searchViewModel.searchKeyword)
                .textFieldStyle(.plain)
                .onSubmit {
                    searchViewModel.search()
                }
            
            Button(action: {
                searchViewModel.search()
            }) {
                Text("搜索")
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(Color.accentColor)
                    .cornerRadius(6)
            }
            .disabled(searchViewModel.searchKeyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(12)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(10)
    }
    
    private var searchResultsList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(searchViewModel.searchResults) { item in
                    MusicItemRow(item: item, isPlaying: playerViewModel.currentMusic == item && playerViewModel.isPlaying) {
                        playerViewModel.playMusic(item)
                    }
                }
            }
            .padding(.vertical, 8)
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "music.note.list")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("搜索你喜欢的音乐")
                .font(.title2)
                .foregroundColor(.secondary)
            
            Text("支持从抖音和B站搜索免费音乐")
                .font(.subheadline)
                .foregroundColor(.secondary.opacity(0.8))
        }
        .frame(maxHeight: .infinity)
    }
    
    private var historyView: some View {
        VStack(spacing: 16) {
            HStack {
                Text("播放历史")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                if !historyManager.history.isEmpty {
                    Button("清空历史") {
                        historyManager.clearHistory()
                    }
                    .disabled(historyManager.history.isEmpty)
                }
            }
            
            if historyManager.history.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "clock")
                        .font(.system(size: 50))
                        .foregroundColor(.secondary)
                    
                    Text("暂无播放历史")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    
                    Text("播放的音乐会自动保存到这里")
                        .font(.subheadline)
                        .foregroundColor(.secondary.opacity(0.8))
                }
                .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(historyManager.history) { historyItem in
                            MusicItemRow(item: historyItem.musicItem, isPlaying: playerViewModel.currentMusic == historyItem.musicItem && playerViewModel.isPlaying, showDate: historyItem.playDate) {
                                playerViewModel.playMusic(historyItem.musicItem)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
        }
        .padding(.horizontal, 20)
    }
    
    private var playerBar: some View {
        VStack(spacing: 0) {
            Divider()
            
            VStack(spacing: 8) {
                if let errorMessage = playerViewModel.errorMessage {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.orange)
                        Spacer()
                        Button(action: {
                            playerViewModel.errorMessage = nil
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
                
                VStack(spacing: 12) {
                    if let currentMusic = playerViewModel.currentMusic {
                        HStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(currentMusic.title)
                                    .font(.headline)
                                    .lineLimit(1)
                                
                                Text(currentMusic.author)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if playerViewModel.isExtracting {
                                HStack(spacing: 8) {
                                    ProgressView(value: playerViewModel.extractionProgress)
                                        .progressViewStyle(.linear)
                                        .frame(width: 100)
                                    
                                    Text("提取音频中...")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            } else {
                                Button(action: {
                                    playerViewModel.togglePlayPause()
                                }) {
                                    Image(systemName: playerViewModel.isPlaying ? "pause.fill" : "play.fill")
                                        .font(.title)
                                        .foregroundColor(.accentColor)
                                }
                                .buttonStyle(.plain)
                                
                                Button(action: {
                                    playerViewModel.stop()
                                }) {
                                    Image(systemName: "stop.fill")
                                        .font(.title2)
                                        .foregroundColor(.secondary)
                                }
                                .buttonStyle(.plain)
                                
                                VStack(spacing: 4) {
                                    Slider(value: Binding(
                                        get: { playerViewModel.currentTime },
                                        set: { playerViewModel.seek(to: $0) }
                                    ), in: 0...max(playerViewModel.duration, 1))
                                    .accentColor(.accentColor)
                                    
                                    HStack {
                                        Text(formatTime(playerViewModel.currentTime))
                                        Spacer()
                                        Text(formatTime(playerViewModel.duration))
                                    }
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                }
                                .frame(width: 200)
                                
                                HStack(spacing: 4) {
                                    Image(systemName: "speaker.fill")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    
                                    Slider(value: $playerViewModel.volume, in: 0...1)
                                        .accentColor(.secondary)
                                        .frame(width: 80)
                                }
                            }
                        }
                    } else {
                        HStack {
                            Text("未在播放")
                                .foregroundColor(.secondary)
                            
                            Spacer()
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .background(Color(NSColor.controlBackgroundColor))
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

struct MusicItemRow: View {
    let item: MusicItem
    let isPlaying: Bool
    var showDate: Date?
    let onPlay: () -> Void
    
    var body: some View {
        Button(action: onPlay) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: isPlaying ? "waveform" : "music.note")
                        .foregroundColor(.secondary)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    HStack(spacing: 8) {
                        Text(item.author)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("•")
                            .foregroundColor(.secondary)
                        
                        Text(item.duration)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        if let playCount = item.playCount {
                            Text("•")
                                .foregroundColor(.secondary)
                            
                            Text(playCount)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if let date = showDate {
                        Text(formatDate(date))
                            .font(.caption)
                            .foregroundColor(.secondary.opacity(0.8))
                    }
                }
                
                Spacer()
                
                Text(item.platform.rawValue)
                    .font(.caption)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(item.platform == .douyin ? Color.pink : Color.blue)
                    .cornerRadius(4)
                
                Image(systemName: "play.circle.fill")
                    .font(.title2)
                    .foregroundColor(.accentColor)
            }
            .padding(12)
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(10)
        }
        .buttonStyle(.plain)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
