import SwiftUI

enum ChuDe: String, CaseIterable, Identifiable {
    case dongVat = "dong_vat"
    case soDem = "so_dem"
    case mauSac = "mau_sac"
    case ngheNghiep = "nghe_nghiep"
    case giaoThong = "giao_thong"
    case doVat = "do_vat"

    var id: String { rawValue }

    var ten: String {
        switch self {
        case .dongVat: return "Động vật"
        case .soDem: return "Số đếm"
        case .mauSac: return "Màu sắc"
        case .ngheNghiep: return "Nghề nghiệp"
        case .giaoThong: return "Giao thông"
        case .doVat: return "Đồ vật"
        }
    }

    var tenAnh: String {
        switch self {
        case .dongVat: return "Animals"
        case .soDem: return "Numbers"
        case .mauSac: return "Colors"
        case .ngheNghiep: return "Jobs"
        case .giaoThong: return "Vehicles"
        case .doVat: return "Things"
        }
    }

    var bieuTuong: String {
        switch self {
        case .dongVat: return "pawprint.fill"
        case .soDem: return "textformat.123"
        case .mauSac: return "paintpalette.fill"
        case .ngheNghiep: return "person.fill"
        case .giaoThong: return "car.fill"
        case .doVat: return "house.fill"
        }
    }

    var mau: Color {
        switch self {
        case .dongVat: return .orange
        case .soDem: return .blue
        case .mauSac: return .pink
        case .ngheNghiep: return .green
        case .giaoThong: return .purple
        case .doVat: return .teal
        }
    }
}

struct TuVung {
    let anh: String
    let viet: String
    let nguon: String
    let maMau: String?

    /// Trùng cách đặt tên file trong tai_hinh.py
    var tenFile: String {
        anh.lowercased()
            .replacingOccurrences(of: " ", with: "_")
            .filter { $0.isLetter || $0.isNumber || $0 == "_" || $0 == "-" }
    }
}

struct BaiHoc: Identifiable {
    let id: Int
    let ten: String
    var tu: [TuVung]
}
