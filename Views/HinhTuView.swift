import SwiftUI

struct HinhTuView: View {
    let tu: TuVung
    let chuDe: ChuDe

    var body: some View {
        if let hinh = KhoTuVung.hinh(tu, chuDe) {
            Image(uiImage: hinh)
                .resizable()
                .scaledToFit()
                .cornerRadius(16)
        } else if chuDe == .soDem {
            soDem
        } else if tu.nguon == "-tim" {
            Image(systemName: "heart.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(mauKhoi)
                .shadow(color: .black.opacity(0.35), radius: 10, y: 8)
                .padding(24)
        } else if tu.maMau != nil {
            Circle()
                .fill(mauKhoi)
                .overlay(Circle().stroke(Color.gray.opacity(0.35), lineWidth: 1))
                .shadow(color: .black.opacity(0.35), radius: 10, y: 8)
                .padding(16)
        } else {
            VStack(spacing: 12) {
                Image(systemName: chuDe.bieuTuong)
                    .font(.system(size: 80))
                Text("Chưa có ảnh")
            }
            .foregroundColor(.gray)
        }
    }

    /// Quả cầu bóng 3D theo đúng mã màu
    private var mauKhoi: RadialGradient {
        let goc = UIColor(hex: tu.maMau ?? "9E9E9E")
        return RadialGradient(
            colors: [Color(goc.pha(.white, 0.45)), Color(goc), Color(goc.pha(.black, 0.3))],
            center: UnitPoint(x: 0.35, y: 0.3),
            startRadius: 4,
            endRadius: 220)
    }

    private var soDem: some View {
        VStack(spacing: 14) {
            Text(tu.nguon)
                .font(.system(size: 110, weight: .black, design: .rounded))
                .minimumScaleFactor(0.4)
                .lineLimit(1)
                .foregroundStyle(LinearGradient(colors: [.cyan, .blue], startPoint: .top, endPoint: .bottom))
                .shadow(color: .black.opacity(0.3), radius: 1, x: 4, y: 5)

            // Từ 1 đến 20: hiện đúng số quả táo để bé đếm
            if let n = Int(tu.nguon), (1...20).contains(n) {
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(50)), count: 5), spacing: 6) {
                    ForEach(0..<n, id: \.self) { _ in
                        if let tao = KhoTuVung.quaTao {
                            Image(uiImage: tao).resizable().scaledToFit().frame(height: 42)
                        } else {
                            Circle().fill(Color.red).frame(width: 32, height: 32)
                        }
                    }
                }
            }
        }
    }
}

extension UIColor {
    convenience init(hex: String) {
        let v = UInt32(hex, radix: 16) ?? 0
        self.init(red: CGFloat((v >> 16) & 255) / 255,
                  green: CGFloat((v >> 8) & 255) / 255,
                  blue: CGFloat(v & 255) / 255,
                  alpha: 1)
    }

    func pha(_ khac: UIColor, _ tiLe: CGFloat) -> UIColor {
        var (r1, g1, b1, a1) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        var (r2, g2, b2, a2) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        khac.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        return UIColor(red: r1 + (r2 - r1) * tiLe,
                       green: g1 + (g2 - g1) * tiLe,
                       blue: b1 + (b2 - b1) * tiLe,
                       alpha: 1)
    }
}
