import UIKit

enum KhoTuVung {
    static func taiBai(_ chuDe: ChuDe) -> [BaiHoc] {
        guard let url = Bundle.main.url(forResource: chuDe.rawValue, withExtension: "txt"),
              let noiDung = try? String(contentsOf: url, encoding: .utf8) else { return [] }

        var ds: [BaiHoc] = []
        for dong in noiDung.components(separatedBy: .newlines) where !dong.isEmpty {
            if dong.hasPrefix("# ") {
                ds.append(BaiHoc(id: ds.count + 1, ten: String(dong.dropFirst(2)), tu: []))
                continue
            }
            let p = dong.components(separatedBy: "|")
            guard p.count >= 3, !ds.isEmpty else { continue }
            ds[ds.count - 1].tu.append(
                TuVung(anh: p[0], viet: p[1], nguon: p[2], maMau: p.count > 3 ? p[3] : nil))
        }
        return ds
    }

    private static func anh(ten: String) -> UIImage? {
        for duoi in ["jpg", "png", "jpeg"] {
            if let url = Bundle.main.url(forResource: ten, withExtension: duoi),
               let hinh = UIImage(contentsOfFile: url.path) {
                return hinh
            }
        }
        return nil
    }

    /// Ảnh bạn tự thêm trong HinhAnh được ưu tiên hơn ảnh tải về
    static func hinh(_ tu: TuVung, _ chuDe: ChuDe) -> UIImage? {
        anh(ten: tu.tenFile) ?? anh(ten: "\(chuDe.rawValue)__\(tu.tenFile)")
    }

    static var quaTao: UIImage? { anh(ten: "dem__apple") }
}
