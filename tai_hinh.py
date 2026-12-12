#!/usr/bin/env python3
"""Tải ảnh chụp thật từ Wikipedia / Wikimedia Commons trước khi build.

Cột thứ 3 trong DuLieu/*.txt quyết định ảnh:
  (trống)        ảnh đại diện bài Wikipedia tiếng Anh trùng với từ
  Tên bài        ảnh đại diện của bài Wikipedia đó
  s:từ khóa      tìm ảnh trên Wikimedia Commons
  f:Tên file     lấy đúng file đó trên Wikimedia Commons
  - hoặc -tim    không tải, app tự vẽ
"""
import glob, html, json, os, re, sys, time, urllib.parse, urllib.request

UA = "BeHocTiengAnh/1.0 (ung dung hoc tap cho tre em; %s)" % os.environ.get(
    "GITHUB_REPOSITORY", "github.com")
THU_MUC = "HinhTai"
MANIFEST = os.path.join(THU_MUC, "nguon.json")
# App cho trẻ em: bỏ qua ảnh có tên hoặc danh mục chứa các từ này
CAM = re.compile(r"\b(nude|nudity|naked|erotic|sex|sexual|porn|breasts?|genital|penis|vulva|"
                 r"corpse|dead|death|blood|wound|injur\w*|execution|slaughter\w*|nazi)\b", re.I)


def tai(url):
    for lan in range(5):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=40) as r:
                return r.read()
        except urllib.error.HTTPError as e:
            if e.code not in (429, 500, 502, 503) or lan == 4:
                raise
            cho = e.headers.get("Retry-After", "")
            time.sleep(int(cho) if cho.isdigit() else 5 * (lan + 1))
        except OSError:
            if lan == 4:
                raise
            time.sleep(3 * (lan + 1))


def api(may_chu, **q):
    q.update(action="query", format="json", formatversion="2")
    return json.loads(tai("https://%s/w/api.php?%s" % (may_chu, urllib.parse.urlencode(q))))


def sach(s):
    return html.unescape(re.sub("<[^>]+>", "", s or "")).strip()


def chon(trang):
    """Trả về ảnh đầu tiên dùng được trong danh sách trang File: của Commons."""
    for p in trang:
        if not p.get("imageinfo"):
            continue
        ii = p["imageinfo"][0]
        meta = ii.get("extmetadata", {})
        chu = " ".join([p.get("title", ""), meta.get("Categories", {}).get("value", "")])
        if ii.get("mime") not in ("image/jpeg", "image/png") or CAM.search(chu.replace("_", " ")):
            continue
        return {"url": ii.get("thumburl") or ii["url"],
                "trang": ii.get("descriptionurl", ""),
                "tacGia": sach(meta.get("Artist", {}).get("value"))[:120],
                "giayPhep": sach(meta.get("LicenseShortName", {}).get("value"))}
    return None


INFO = dict(prop="imageinfo", iiprop="url|mime|extmetadata", iiurlwidth="500")


def tim_commons(tu_khoa):
    d = api("commons.wikimedia.org", generator="search", gsrnamespace="6", gsrlimit="12",
            gsrsearch="filetype:bitmap " + tu_khoa, **INFO)
    return chon(sorted(d.get("query", {}).get("pages", []), key=lambda p: p.get("index", 0)))


def tu_wikipedia(ten_bai):
    d = api("en.wikipedia.org", titles=ten_bai, redirects="1", prop="pageimages",
            piprop="name", pilicense="free")
    for p in d.get("query", {}).get("pages", []):
        if p.get("pageimage"):
            f = api("commons.wikimedia.org", titles="File:" + p["pageimage"], **INFO)
            return chon(f.get("query", {}).get("pages", []))
    return None


def tim_anh(tu, nguon):
    if nguon.startswith("f:"):
        d = api("commons.wikimedia.org", titles="File:" + nguon[2:], **INFO)
        return chon(d.get("query", {}).get("pages", []))
    if nguon.startswith("s:"):
        return tim_commons(nguon[2:])
    ten_bai = nguon or tu[0].upper() + tu[1:]
    return tu_wikipedia(ten_bai) or tim_commons(tu)


def ten_file(chu_de, tu):
    return chu_de + "__" + re.sub(r"[^a-z0-9_-]", "", tu.lower().replace(" ", "_"))


def danh_sach():
    for f in sorted(glob.glob("DuLieu/*.txt")):
        chu_de = os.path.basename(f)[:-4]
        for dong in open(f, encoding="utf-8").read().splitlines():
            if not dong or dong.startswith("#"):
                continue
            p = dong.split("|")
            if chu_de == "so_dem" or p[2].startswith("-"):
                continue
            yield chu_de, p[0], p[1], p[2]
    # Quả táo dùng để đếm trong chủ đề số đếm
    yield "dem", "apple", "quả táo", "Apple"


def trang_kiem_tra(muc, nguon):
    os.makedirs("KiemTra", exist_ok=True)
    o = []
    for chu_de, anh, viet, _ in muc:
        khoa = ten_file(chu_de, anh)
        n = nguon.get(khoa)
        hinh = ('<img loading="lazy" src="../%s/%s">' % (THU_MUC, n["file"])) if n else "<b>CHƯA CÓ ẢNH</b>"
        o.append("<figure>%s<figcaption>%s<br>%s<br><small>%s</small></figcaption></figure>"
                 % (hinh, html.escape(anh), html.escape(viet), khoa))
    with open("KiemTra/xem_hinh.html", "w", encoding="utf-8") as f:
        f.write('<!doctype html><meta charset="utf-8"><style>body{display:flex;flex-wrap:wrap;gap:8px;'
                'font-family:sans-serif}figure{width:180px;margin:0;text-align:center}'
                'img{width:180px;height:140px;object-fit:contain}</style>' + "".join(o))


def main():
    os.makedirs(THU_MUC, exist_ok=True)
    nguon = json.load(open(MANIFEST, encoding="utf-8")) if os.path.exists(MANIFEST) else {}
    muc = list(danh_sach())
    loi = []
    for i, (chu_de, anh, viet, spec) in enumerate(muc, 1):
        khoa = ten_file(chu_de, anh)
        cu = nguon.get(khoa)
        if cu and cu["spec"] == spec and os.path.exists(os.path.join(THU_MUC, cu["file"])):
            continue
        if cu:
            nguon.pop(khoa)
            if os.path.exists(os.path.join(THU_MUC, cu["file"])):
                os.remove(os.path.join(THU_MUC, cu["file"]))
        try:
            a = tim_anh(anh, spec)
            if not a:
                raise ValueError("không tìm thấy ảnh")
            du_lieu = tai(a.pop("url"))
            ten = khoa + (".png" if du_lieu[:4] == b"\x89PNG" else ".jpg")
            with open(os.path.join(THU_MUC, ten), "wb") as f:
                f.write(du_lieu)
            a.update(file=ten, spec=spec, tu=anh)
            nguon[khoa] = a
        except Exception as e:
            loi.append("%s: %s" % (khoa, e))
        time.sleep(0.2)
        if i % 50 == 0:
            print("%d/%d, lỗi %d" % (i, len(muc), len(loi)), flush=True)
    with open(MANIFEST, "w", encoding="utf-8") as f:
        json.dump(nguon, f, ensure_ascii=False, indent=1)
    trang_kiem_tra(muc, nguon)
    print("Có ảnh %d/%d" % (len(nguon), len(muc)))
    print("\n".join(loi))
    if len(nguon) < len(muc) // 2:
        sys.exit("Tải được quá ít ảnh, hãy chạy lại build")


if __name__ == "__main__":
    main()
