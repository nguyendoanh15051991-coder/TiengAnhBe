import SwiftUI

struct HocTuView: View {
    let chuDe: ChuDe
    let bai: BaiHoc

    @StateObject private var docTu = DocTu()
    @State private var viTri = 0
    @Environment(\.dismiss) private var dismiss

    init(chuDe: ChuDe, bai: BaiHoc) {
        self.chuDe = chuDe
        self.bai = bai
    }

    private var tu: TuVung { bai.tu[viTri] }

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
                .onTapGesture { docTu.doc(tu) }

            VStack(spacing: 4) {
                Text(tu.anh)
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(chuDe.mau)
                Text(tu.viet)
                    .font(.title2)
            }
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.6)

            HStack(spacing: 28) {
                nut("chevron.left") { chuyen(-1) }
                    .disabled(viTri == 0)
                    .opacity(viTri == 0 ? 0.3 : 1)
                nut("speaker.wave.2.fill") { docTu.doc(tu) }
                nut(viTri == bai.tu.count - 1 ? "checkmark" : "chevron.right") {
                    if viTri == bai.tu.count - 1 { dismiss() } else { chuyen(1) }
                }
            }
        }
        .padding()
        .background(Color(.systemGroupedBackground))
        .navigationTitle(bai.ten)
        .navigationBarTitleDisplayMode(.inline)
        .gesture(DragGesture(minimumDistance: 40).onEnded { keo in
            chuyen(keo.translation.width < 0 ? 1 : -1)
        })
        .onAppear { docTu.doc(tu) }
        .onChange(of: viTri) { _ in docTu.doc(tu) }
        .onDisappear { docTu.dung() }
    }

    private func chuyen(_ buoc: Int) {
        let moi = viTri + buoc
        if bai.tu.indices.contains(moi) { viTri = moi }
    }

    private func nut(_ bieuTuong: String, hanhDong: @escaping () -> Void) -> some View {
        Button(action: hanhDong) {
            Image(systemName: bieuTuong)
                .font(.title.bold())
                .foregroundColor(.white)
                .frame(width: 72, height: 72)
                .background(chuDe.mau)
                .clipShape(Circle())
        }
    }
}
