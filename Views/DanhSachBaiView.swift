import SwiftUI

struct DanhSachBaiView: View {
    let chuDe: ChuDe
    @State private var danhSach: [BaiHoc] = []

    init(chuDe: ChuDe) {
        self.chuDe = chuDe
    }

    var body: some View {
        List(danhSach) { bai in
            NavigationLink {
                HocTuView(chuDe: chuDe, bai: bai)
            } label: {
                HStack(spacing: 14) {
                    Text("\(bai.id)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(chuDe.mau)
                        .clipShape(Circle())
                    VStack(alignment: .leading) {
                        Text("Bài \(bai.id): \(bai.ten)").font(.headline)
                        Text("\(bai.tu.count) từ")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle(chuDe.ten)
        .onAppear {
            if danhSach.isEmpty { danhSach = KhoTuVung.taiBai(chuDe) }
        }
    }
}
