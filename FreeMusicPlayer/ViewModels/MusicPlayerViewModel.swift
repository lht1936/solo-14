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
    @Published var errorMessage: String?
    @Published var volume: Double = 0.7 {
        didSet {
            player?.volume = Float(volume)
        }
    }
    
    private var player: AVPlayer?
    private var timeObserver: Any?
    private var statusObserver: NSKeyValueObservation?
    private var durationObserver: NSKeyValueObservation?
    private var cancellables = Set<AnyCancellable>()
    
    func playMusic(_ musicItem: MusicItem) {
        stop()
        currentMusic = musicItem
        isExtracting = true
        extractionProgress = 0
        errorMessage = nil
        
        let audioDuration = parseDurationString(musicItem.duration)
        
        AudioExtractor.shared.extractAudio(
            from: musicItem.videoURL,
            duration: audioDuration,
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
                        self.errorMessage = "音频提取失败: \(error.localizedDescription)"
                        print("音频提取失败: \(error)")
                    }
                }
            }
        )
    }
    
    private func parseDurationString(_ durationStr: String) -> TimeInterval {
        let components = durationStr.components(separatedBy: ":")
        if components.count == 2 {
            let minutes = Double(components[0]) ?? 0
            let seconds = Double(components[1]) ?? 0
            return minutes * 60 + seconds
        }
        return 180.0
    }
    
    private func playAudio(from url: URL) {
        let playerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: playerItem)
        player?.volume = Float(volume)
        
        setupObservers(for: playerItem)
        
        player?.play()
        isPlaying = true
    }
    
    private func setupObservers(for playerItem: AVPlayerItem) {
        guard let player = player else { return }
        
        let interval = CMTime(seconds: 0.1, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            self?.currentTime = CMTimeGetSeconds(time)
        }
        
        durationObserver = playerItem.observe(\.duration, options: [.new, .initial]) { [weak self] item, _ in
            DispatchQueue.main.async {
                let duration = CMTimeGetSeconds(item.duration)
                if duration.isFinite && duration > 0 {
                    self?.duration = duration
                }
            }
        }
        
        statusObserver = playerItem.observe(\.status, options: [.new]) { [weak self] item, _ in
            DispatchQueue.main.async {
                switch item.status {
                case .failed:
                    if let error = item.error {
                        self?.errorMessage = "播放失败: \(error.localizedDescription)"
                        print("AVPlayerItem error: \(error)")
                    }
                case .readyToPlay:
                    print("AVPlayerItem ready to play")
                case .unknown:
                    break
                @unknown default:
                    break
                }
            }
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
        if let timeObserver = timeObserver {
            player?.removeTimeObserver(timeObserver)
            self.timeObserver = nil
        }
        statusObserver?.invalidate()
        statusObserver = nil
        durationObserver?.invalidate()
        durationObserver = nil
        
        player?.pause()
        player = nil
        isPlaying = false
        currentTime = 0
        duration = 0
        currentMusic = nil
        errorMessage = nil
    }
    
    func seek(to time: TimeInterval) {
        guard let player = player else { return }
        let cmTime = CMTime(seconds: time, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        player.seek(to: cmTime, toleranceBefore: .zero, toleranceAfter: .zero)
    }
    
    deinit {
        stop()
    }
}
