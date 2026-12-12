import SwiftUI

struct NguonAnh: Decodable {
    let tu: String
    let trang: String
    let tacGia: String
    let giayPhep: String
}

/// Ghi công tác giả ảnh, theo yêu cầu giấy phép của Wikimedia Commons
struct NguonAnhView: View {
    @State private var danhSach: [NguonAnh] = []

    var body: some View {
        List(danhSach, id: \.trang) { n in
            VStack(alignment: .leading, spacing: 2) {
                Text(n.tu).font(.headline)
                Text("\(n.tacGia) · \(n.giayPhep)").font(.caption)
                if let url = URL(string: n.trang) {
                    Link("Xem trên Wikimedia Commons", destination: url).font(.caption)
                }
            }
        }
        .navigationTitle("Nguồn ảnh")
        .onAppear {
            guard let url = Bundle.main.url(forResource: "nguon", withExtension: "json"),
                  let data = try? Data(contentsOf: url),
                  let bang = try? JSONDecoder().decode([String: NguonAnh].self, from: data) else { return }
            var daCo = Set<String>()
            danhSach = bang.values
                .filter { daCo.insert($0.trang).inserted }
                .sorted { $0.tu < $1.tu }
        }
    }
}
