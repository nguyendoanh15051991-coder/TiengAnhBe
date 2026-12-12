import AVFoundation
import Combine

/// Kiểu giọng = giọng đọc của máy với độ cao khác nhau
enum KieuGiong: String, CaseIterable, Identifiable {
    case coGiao = "Cô giáo"
    case emBe = "Em bé"
    case hoatHinh = "Hoạt hình"
    case thayGiao = "Thầy giáo"

    var id: String { rawValue }

    var caoDo: Float {
        switch self {
        case .coGiao: return 1.1
        case .emBe: return 1.4
        case .hoatHinh: return 1.75
        case .thayGiao: return 0.8
        }
    }
}

enum KhoaCaiDat {
    static let kieuGiong = "kieuGiong"
    static let tocDo = "tocDo"
    static let giongViet = "giongViet"
    static let giongAnh = "giongAnh"
    static let amLuongViet = "amLuongViet"
    static let amLuongAnh = "amLuongAnh"
}

/// iPhone chỉ cho tối đa 100%, nên tiếng Việt đặt nhỏ hơn để tiếng Anh nghe rõ
enum AmLuongMacDinh {
    static let viet = 0.6
    static let anh = 1.0
}

/// Đọc tiếng Việt, nghỉ 1,5 giây, đọc tiếng Anh, chờ 3 giây rồi báo xong
final class DocTu: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    private let mayDoc = AVSpeechSynthesizer()
    private var cauDangDoc: AVSpeechUtterance?
    private var sauKhiDoc: (() -> Void)?
    private var viecDangHen: DispatchWorkItem?

    override init() {
        super.init()
        mayDoc.delegate = self
        try? AVAudioSession.sharedInstance().setCategory(.playback)
    }

    func doc(_ tu: TuVung, khiXong: (() -> Void)? = nil) {
        dung()
        let viet = taoCau(tu.viet, ngonNgu: "vi-VN", khoaGiong: KhoaCaiDat.giongViet, tocDoGoc: 0.42,
                          khoaAmLuong: KhoaCaiDat.amLuongViet, amLuongMacDinh: AmLuongMacDinh.viet)
        let anh = taoCau(tu.anh, ngonNgu: "en-US", khoaGiong: KhoaCaiDat.giongAnh, tocDoGoc: 0.38,
                         khoaAmLuong: KhoaCaiDat.amLuongAnh, amLuongMacDinh: AmLuongMacDinh.anh)

        noi(viet) { [weak self] in
            self?.hen(sau: 1.5) {
                self?.noi(anh) {
                    self?.hen(sau: 3) { khiXong?() }
                }
            }
        }
    }

    func dung() {
        viecDangHen?.cancel()
        viecDangHen = nil
        cauDangDoc = nil
        sauKhiDoc = nil
        mayDoc.stopSpeaking(at: .immediate)
    }

    private func taoCau(_ chu: String, ngonNgu: String, khoaGiong: String, tocDoGoc: Float,
                        khoaAmLuong: String, amLuongMacDinh: Double) -> AVSpeechUtterance {
        let caiDat = UserDefaults.standard
        let kieu = KieuGiong(rawValue: caiDat.string(forKey: KhoaCaiDat.kieuGiong) ?? "") ?? .coGiao
        let tocDo = caiDat.object(forKey: KhoaCaiDat.tocDo) as? Double ?? 1.0
        let maGiong = caiDat.string(forKey: khoaGiong) ?? ""

        let cau = AVSpeechUtterance(string: chu)
        cau.voice = AVSpeechSynthesisVoice(identifier: maGiong) ?? AVSpeechSynthesisVoice(language: ngonNgu)
        cau.rate = tocDoGoc * Float(tocDo)
        cau.pitchMultiplier = kieu.caoDo
        cau.volume = Float(caiDat.object(forKey: khoaAmLuong) as? Double ?? amLuongMacDinh)
        return cau
    }

    private func noi(_ cau: AVSpeechUtterance, xong: @escaping () -> Void) {
        cauDangDoc = cau
        sauKhiDoc = xong
        mayDoc.speak(cau)
    }

    private func hen(sau giay: Double, _ viec: @escaping () -> Void) {
        let muc = DispatchWorkItem(block: viec)
        viecDangHen = muc
        DispatchQueue.main.asyncAfter(deadline: .now() + giay, execute: muc)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            guard utterance === self.cauDangDoc else { return }
            let tiep = self.sauKhiDoc
            self.sauKhiDoc = nil
            tiep?()
        }
    }
}
