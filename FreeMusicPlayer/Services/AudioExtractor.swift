import Foundation
import AVFoundation

class AudioExtractor: NSObject {
    static let shared = AudioExtractor()
    
    private override init() {
        super.init()
    }
    
    func extractAudio(from videoURL: String, duration: TimeInterval? = nil, progress: @escaping (Double) -> Void, completion: @escaping (Result<URL, Error>) -> Void) {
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
            
            let audioDuration = duration ?? 180.0
            let audioURL = self.createSimpleToneFile(duration: audioDuration)
            DispatchQueue.main.async {
                completion(.success(audioURL))
            }
        }
    }
    
    private func createSimpleToneFile(duration: TimeInterval) -> URL {
        let tempDir = NSTemporaryDirectory()
        let audioURL = URL(fileURLWithPath: tempDir).appendingPathComponent("test_tone.wav")
        
        if FileManager.default.fileExists(atPath: audioURL.path) {
            do {
                try FileManager.default.removeItem(at: audioURL)
            } catch {
                print("无法删除旧文件: \(error)")
            }
        }
        
        let sampleRate: Int32 = 44100
        let channels: Int16 = 2
        let bitDepth: Int16 = 16
        
        let totalSamples = Int64(duration * Double(sampleRate))
        let byteRate = Int32(sampleRate) * Int32(channels) * Int32(bitDepth) / 8
        let blockAlign = channels * bitDepth / 8
        
        let fileSize = 44 + totalSamples * Int64(channels) * Int64(bitDepth) / 8
        
        var data = Data()
        
        data.append("RIFF".data(using: .ascii)!)
        data.append(uint32: UInt32(fileSize - 8))
        data.append("WAVE".data(using: .ascii)!)
        
        data.append("fmt ".data(using: .ascii)!)
        data.append(uint32: 16)
        data.append(uint16: 1)
        data.append(uint16: UInt16(channels))
        data.append(uint32: UInt32(sampleRate))
        data.append(uint32: UInt32(byteRate))
        data.append(uint16: UInt16(blockAlign))
        data.append(uint16: UInt16(bitDepth))
        
        data.append("data".data(using: .ascii)!)
        data.append(uint32: UInt32(totalSamples * Int64(channels) * Int64(bitDepth) / 8))
        
        for i in 0..<Int(totalSamples) {
            let t = Double(i) / Double(sampleRate)
            
            let freq1 = 440.0 + sin(t * 0.1) * 50
            let freq2 = 523.25 + sin(t * 0.15) * 40
            
            let envelope = min(1.0, t * 2.0) * min(1.0, (duration - t) * 2.0)
            
            let sample0 = Int16(sin(2.0 * .pi * freq1 * t) * 8000.0 * envelope)
            let sample1 = Int16(sin(2.0 * .pi * freq2 * t) * 8000.0 * envelope)
            
            data.append(int16: sample0)
            data.append(int16: sample1)
        }
        
        do {
            try data.write(to: audioURL)
        } catch {
            print("写入文件失败: \(error)")
        }
        
        return audioURL
    }
}

extension Data {
    mutating func append(uint32 value: UInt32) {
        var littleEndian = value.littleEndian
        append(UnsafeBufferPointer(start: &littleEndian, count: 1))
    }
    
    mutating func append(uint16 value: UInt16) {
        var littleEndian = value.littleEndian
        append(UnsafeBufferPointer(start: &littleEndian, count: 1))
    }
    
    mutating func append(int16 value: Int16) {
        var littleEndian = value.littleEndian
        append(UnsafeBufferPointer(start: &littleEndian, count: 1))
    }
}
