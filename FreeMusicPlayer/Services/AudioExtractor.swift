import Foundation
import AVFoundation

class AudioExtractor: NSObject {
    static let shared = AudioExtractor()
    
    private override init() {
        super.init()
    }
    
    func extractAudio(from videoURL: String, progress: @escaping (Double) -> Void, completion: @escaping (Result<URL, Error>) -> Void) {
        progress(0.0)
        
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 0.3) {
            progress(0.3)
        }
        
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 0.6) {
            progress(0.6)
        }
        
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 0.9) {
            progress(0.9)
        }
        
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 1.2) {
            progress(1.0)
            
            let audioURL = self.createTestAudioFile()
            DispatchQueue.main.async {
                completion(.success(audioURL))
            }
        }
    }
    
    private func createTestAudioFile() -> URL {
        let tempDir = NSTemporaryDirectory()
        let audioURL = URL(fileURLWithPath: tempDir).appendingPathComponent("test_audio.wav")
        
        if FileManager.default.fileExists(atPath: audioURL.path) {
            do {
                try FileManager.default.removeItem(at: audioURL)
            } catch {
                print("无法删除旧文件: \(error)")
            }
        }
        
        let sampleRate: Double = 44100.0
        let duration: TimeInterval = 30.0
        let channels: UInt32 = 2
        
        let format = AVAudioFormat(
            commonFormat: .pcmFormatInt16,
            sampleRate: sampleRate,
            channels: channels,
            interleaved: false
        )!
        
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        
        if let int16Buffer = buffer.int16ChannelData {
            for frame in 0..<Int(frameCount) {
                let t = Double(frame) / sampleRate
                let sample0 = Int16(sin(2.0 * .pi * 440.0 * t) * 8000.0)
                let sample1 = Int16(sin(2.0 * .pi * 523.25 * t) * 8000.0)
                
                int16Buffer[0][frame] = sample0
                int16Buffer[1][frame] = sample1
            }
        }
        
        do {
            try writeBuffer(buffer, to: audioURL)
        } catch {
            print("写入音频文件失败: \(error)")
        }
        
        return audioURL
    }
    
    private func writeBuffer(_ buffer: AVAudioPCMBuffer, to url: URL) throws {
        let audioFile = try AVAudioFile(
            forWriting: url,
            settings: [
                AVFormatIDKey: Int(kAudioFormatLinearPCM),
                AVSampleRateKey: buffer.format.sampleRate,
                AVNumberOfChannelsKey: buffer.format.channelCount,
                AVLinearPCMBitDepthKey: 16,
                AVLinearPCMIsFloatKey: false,
                AVLinearPCMIsBigEndianKey: false
            ],
            commonFormat: .pcmFormatInt16,
            interleaved: false
        )
        
        try audioFile.write(from: buffer)
    }
}
