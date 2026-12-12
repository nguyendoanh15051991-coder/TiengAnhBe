import AVFoundation
import SwiftUI

struct CaiDatView: View {
    @AppStorage(KhoaCaiDat.kieuGiong) private var kieuGiong = KieuGiong.coGiao.rawValue
    @AppStorage(KhoaCaiDat.tocDo) private var tocDo = 1.0
    @AppStorage(KhoaCaiDat.giongAnh) private var giongAnh = ""
    @AppStorage(KhoaCaiDat.giongViet) private var giongViet = ""
    @StateObject private var docThu = DocTu()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Kiểu giọng") {
                    Picker("Kiểu giọng", selection: $kieuGiong) {
                        ForEach(KieuGiong.allCases) { Text($0.rawValue).tag($0.rawValue) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Tốc độ đọc: \(Int((tocDo * 100).rounded()))%") {
                    Slider(value: $tocDo, in: 0.6...1.4, step: 0.1) {
                        Text("Tốc độ")
                    } minimumValueLabel: {
                        Text("🐢")
                    } maximumValueLabel: {
                        Text("🐇")
                    }
                }

                Section {
                    chonGiong("Tiếng Anh", maNgonNgu: ["en-US", "en-GB", "en-AU"], chon: $giongAnh)
                    chonGiong("Tiếng Việt", maNgonNgu: ["vi-VN"], chon: $giongViet)
                } header: {
                    Text("Giọng của máy")
                } footer: {
                    Text("Muốn thêm giọng: Cài đặt iPhone → Trợ năng → Nội dung được đọc → Giọng nói, rồi tải giọng tiếng Anh hoặc tiếng Việt.")
                }

                Button("Nghe thử") {
                    docThu.doc(TuVung(anh: "elephant", viet: "con voi", nguon: "", maMau: nil))
                }
            }
            .navigationTitle("Cài đặt giọng đọc")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("Xong") { dismiss() }
            }
            .onDisappear { docThu.dung() }
        }
    }

    private func chonGiong(_ ten: String, maNgonNgu: [String], chon: Binding<String>) -> some View {
        // Bỏ các giọng đùa nghịch và giọng máy cũ của Apple
        let ds = AVSpeechSynthesisVoice.speechVoices()
            .filter {
                maNgonNgu.contains($0.language)
                    && !$0.identifier.contains("speech.synthesis")
                    && !$0.identifier.contains("eloquence")
            }
            .sorted { $0.name < $1.name }

        return Picker(ten, selection: chon) {
            Text("Mặc định").tag("")
            ForEach(ds, id: \.identifier) { giong in
                Text("\(giong.name) (\(giong.language))\(giong.quality == .default ? "" : " ⭐")")
                    .tag(giong.identifier)
            }
        }
    }
}
