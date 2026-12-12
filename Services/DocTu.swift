import AVFoundation
import Combine

/// Đọc tiếng Việt trước, sau đó đọc tiếng Anh
final class DocTu: ObservableObject {
    private let mayDoc = AVSpeechSynthesizer()

    init() {
        try? AVAudioSession.sharedInstance().setCategory(.playback)
    }

    func doc(_ tu: TuVung) {
        dung()

        let viet = AVSpeechUtterance(string: tu.viet)
        viet.voice = AVSpeechSynthesisVoice(language: "vi-VN")
        viet.rate = 0.42
        viet.postUtteranceDelay = 0.5

        let anh = AVSpeechUtterance(string: tu.anh)
        anh.voice = AVSpeechSynthesisVoice(language: "en-US")
        anh.rate = 0.38

        mayDoc.speak(viet)
        mayDoc.speak(anh)
    }

    func dung() {
        mayDoc.stopSpeaking(at: .immediate)
    }
}
