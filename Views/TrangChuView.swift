import SwiftUI

struct TrangChuView: View {
    private let cot = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    @State private var moCaiDat = false

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: cot, spacing: 14) {
                    ForEach(ChuDe.allCases) { chuDe in
                        NavigationLink {
                            DanhSachBaiView(chuDe: chuDe)
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: chuDe.bieuTuong)
                                    .font(.system(size: 46))
                                Text(chuDe.ten)
                                    .font(.title3.bold())
                                Text(chuDe.tenAnh)
                                    .font(.subheadline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 160)
                            .background(chuDe.mau.gradient)
                            .cornerRadius(22)
                        }
                    }
                }
                .padding()

                NavigationLink("Nguồn ảnh") { NguonAnhView() }
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Bé Học Tiếng Anh")
            .toolbar {
                Button { moCaiDat = true } label: {
                    Image(systemName: "gearshape.fill")
                }
            }
            .sheet(isPresented: $moCaiDat) { CaiDatView() }
        }
    }
}
