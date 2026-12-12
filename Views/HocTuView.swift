import SwiftUI

struct HocTuView: View {
    let chuDe: ChuDe
    let bai: BaiHoc

    @StateObject private var docTu = DocTu()
    @State private var viTri = 0
    @State private var tuDong = true
    @State private var moCaiDat = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    init(chuDe: ChuDe, bai: BaiHoc) {
        self.chuDe = chuDe
        self.bai = bai
    }

    private var tu: TuVung { bai.tu[viTri] }
    private var tuCuoi: Bool { viTri == bai.tu.count - 1 }

    var body: some View {
        VStack(spacing: 16) {
            Text("\(viTri + 1) / \(bai.tu.count)")
                .font(.headline)
                .foregroundColor(.secondary)

            HinhTuView(tu: tu, chuDe: chuDe)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(12)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(24)
                .onTapGesture { phat(viTri) }

            VStack(spacing: 4) {
                Text(tu.anh)
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(chuDe.mau)
                Text(tu.viet)
                    .font(.title2)
            }
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.6)

            HStack(spacing: 20) {
                nut("chevron.left") { chuyen(-1) }
                    .disabled(viTri == 0)
                    .opacity(viTri == 0 ? 0.3 : 1)
                nut(tuDong ? "pause.fill" : "play.fill") { batTatTuDong() }
                nut("speaker.wave.2.fill") { phat(viTri) }
                nut(tuCuoi ? "checkmark" : "chevron.right") {
                    if tuCuoi { dismiss() } else { chuyen(1) }
                }
            }
        }
        .padding()
        .background(Color(.systemGroupedBackground))
        .navigationTitle(bai.ten)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button {
                docTu.dung()
                moCaiDat = true
            } label: {
                Image(systemName: "gearshape.fill")
            }
        }
        .sheet(isPresented: $moCaiDat, onDismiss: { if tuDong { phat(viTri) } }) {
            CaiDatView()
        }
        .gesture(DragGesture(minimumDistance: 40).onEnded { keo in
            chuyen(keo.translation.width < 0 ? 1 : -1)
        })
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true  // không tắt màn hình khi đang học
            phat(viTri)
        }
        .onChange(of: viTri) { moi in phat(moi) }
        .onChange(of: scenePhase) { trangThai in
            if trangThai != .active {
                docTu.dung()
            } else if tuDong && !moCaiDat {
                phat(viTri)
            }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            docTu.dung()
        }
    }

    private func phat(_ i: Int) {
        docTu.doc(bai.tu[i]) {
            guard tuDong else { return }
            if i < bai.tu.count - 1 {
                viTri = i + 1
            } else {
                tuDong = false  // hết bài thì dừng
            }
        }
    }

    private func batTatTuDong() {
        if tuDong {
            tuDong = false
            docTu.dung()
        } else {
            tuDong = true
            if tuCuoi { viTri = 0 } else { phat(viTri) }
        }
    }

    private func chuyen(_ buoc: Int) {
        let moi = viTri + buoc
        if bai.tu.indices.contains(moi) { viTri = moi }
    }

    private func nut(_ bieuTuong: String, hanhDong: @escaping () -> Void) -> some View {
        Button(action: hanhDong) {
            Image(systemName: bieuTuong)
                .font(.title2.bold())
                .foregroundColor(.white)
                .frame(width: 64, height: 64)
                .background(chuDe.mau)
                .clipShape(Circle())
        }
    }
}
