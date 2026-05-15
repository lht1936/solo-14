import Foundation
import AVFoundation
import Combine

class MusicPlayerViewModel: ObservableObject {
    @Published var currentMusic: MusicItem?
    @Published var isPlaying = false
    @Published var isExtracting = false
    @Published var extractionProgress: Double = 0
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var volume: Double = 0.7 {
        didSet {
            player?.volume = Float(volume)
        }
    }
    
    private var player: AVPlayer?
    private var timeObserver: Any?
    private var cancellables = Set<AnyCancellable>()
    
    func playMusic(_ musicItem: MusicItem) {
        currentMusic = musicItem
        isExtracting = true
        extractionProgress = 0
        
        AudioExtractor.shared.extractAudio(
            from: musicItem.videoURL,
            progress: { [weak self] progress in
                DispatchQueue.main.async {
                    self?.extractionProgress = progress
                }
            },
            completion: { [weak self] result in
                guard let self = self else { return }
                
                DispatchQueue.main.async {
                    self.isExtracting = false
                    
                    switch result {
                    case .success(let audioURL):
                        self.playAudio(from: audioURL)
                        HistoryManager.shared.addToHistory(musicItem)
                    case .failure(let error):
                        print("音频提取失败: \(error)")
                    }
                }
            }
        )
    }
    
    private func playAudio(from url: URL) {
        let playerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: playerItem)
        player?.volume = Float(volume)
        
        duration = CMTimeGetSeconds(playerItem.asset.duration)
        
        setupTimeObserver()
        
        player?.play()
        isPlaying = true
    }
    
    private func setupTimeObserver() {
        guard let player = player else { return }
        
        let interval = CMTime(seconds: 0.1, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            self?.currentTime = CMTimeGetSeconds(time)
        }
    }
    
    func togglePlayPause() {
        guard let player = player else { return }
        
        if isPlaying {
            player.pause()
        } else {
            player.play()
        }
        isPlaying.toggle()
    }
    
    func stop() {
        player?.pause()
        player = nil
        isPlaying = false
        currentTime = 0
        duration = 0
    }
    
    func seek(to time: TimeInterval) {
        guard let player = player else { return }
        let cmTime = CMTime(seconds: time, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        player.seek(to: cmTime)
    }
    
    deinit {
        if let timeObserver = timeObserver {
            player?.removeTimeObserver(timeObserver)
        }
    }
}
