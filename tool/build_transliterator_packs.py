#!/usr/bin/env python3
"""Build deterministic on-demand transliterator packs for PiliBabel.

Outputs (NOT bundled in pubspec.yaml assets/fonts):
  packs/transliterators/v1/uey_to_uly_pack.json.gz
  packs/transliterators/v1/mn_mong_pack.zip

Prints exact byte sizes and SHA-256 hex digests for pinning in
lib/services/ui_translate/transliterator_pack_manager.dart.
"""

from __future__ import annotations

import gzip
import hashlib
import io
import json
import pathlib
import subprocess
import tempfile
import zipfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "packs" / "transliterators" / "v1"
# shavian-transliteratar v1.0.0 source worktree (ReadLex + General American standards).
SHAVIAN_SRC = pathlib.Path(
    r"D:\项目上下文归档\2027-1-1萧伯纳字母输入法\repo"
)
SHAVIAN_SOURCE_COMMIT = "1fc500842f0f3ab3f741f251211ca1e6f9dbce65"

# Exact PRES_TO_BASE mapping from uyghur_uey_to_uly_embed_guide.md §1.3
PRES_TO_BASE: dict[str, str] = {
    "\uFE8B": "\u0626", "\uFE8C": "\u0626",
    "\uFE8D": "\u0627", "\uFE8E": "\u0627",
    "\uFEE9": "\u06D5", "\uFEEA": "\u06D5",
    "\uFE8F": "\u0628", "\uFE90": "\u0628", "\uFE91": "\u0628", "\uFE92": "\u0628",
    "\uFB56": "\u067E", "\uFB57": "\u067E", "\uFB58": "\u067E", "\uFB59": "\u067E",
    "\uFE95": "\u062A", "\uFE96": "\u062A", "\uFE97": "\u062A", "\uFE98": "\u062A",
    "\uFE9D": "\u062C", "\uFE9E": "\u062C", "\uFE9F": "\u062C", "\uFEA0": "\u062C",
    "\uFB7A": "\u0686", "\uFB7B": "\u0686", "\uFB7C": "\u0686", "\uFB7D": "\u0686",
    "\uFEA5": "\u062E", "\uFEA6": "\u062E", "\uFEA7": "\u062E", "\uFEA8": "\u062E",
    "\uFEA9": "\u062F", "\uFEAA": "\u062F",
    "\uFEAD": "\u0631", "\uFEAE": "\u0631",
    "\uFEAF": "\u0632", "\uFEB0": "\u0632",
    "\uFB8A": "\u0698", "\uFB8B": "\u0698",
    "\uFEB1": "\u0633", "\uFEB2": "\u0633", "\uFEB3": "\u0633", "\uFEB4": "\u0633",
    "\uFEB5": "\u0634", "\uFEB6": "\u0634", "\uFEB7": "\u0634", "\uFEB8": "\u0634",
    "\uFECD": "\u063A", "\uFECE": "\u063A", "\uFECF": "\u063A", "\uFED0": "\u063A",
    "\uFED1": "\u0641", "\uFED2": "\u0641", "\uFED3": "\u0641", "\uFED4": "\u0641",
    "\uFED5": "\u0642", "\uFED6": "\u0642", "\uFED7": "\u0642", "\uFED8": "\u0642",
    "\uFED9": "\u0643", "\uFEDA": "\u0643", "\uFEDB": "\u0643", "\uFEDC": "\u0643",
    "\uFB92": "\u06AF", "\uFB93": "\u06AF", "\uFB94": "\u06AF", "\uFB95": "\u06AF",
    "\uFBD3": "\u06AD", "\uFBD4": "\u06AD", "\uFBD5": "\u06AD", "\uFBD6": "\u06AD",
    "\uFEDD": "\u0644", "\uFEDE": "\u0644", "\uFEDF": "\u0644", "\uFEE0": "\u0644",
    "\uFEE1": "\u0645", "\uFEE2": "\u0645", "\uFEE3": "\u0645", "\uFEE4": "\u0645",
    "\uFEE5": "\u0646", "\uFEE6": "\u0646", "\uFEE7": "\u0646", "\uFEE8": "\u0646",
    "\uFBAA": "\u06BE", "\uFBAB": "\u06BE", "\uFBAC": "\u06BE", "\uFBAD": "\u06BE",
    "\uFEEB": "\u06BE", "\uFEEC": "\u06BE",
    "\uFEED": "\u0648", "\uFEEE": "\u0648",
    "\uFBD7": "\u06C7", "\uFBD8": "\u06C7",
    "\uFBD9": "\u06C6", "\uFBDA": "\u06C6",
    "\uFBDB": "\u06C8", "\uFBDC": "\u06C8",
    "\uFBDE": "\u06CB", "\uFBDF": "\u06CB",
    "\uFBE4": "\u06D0", "\uFBE5": "\u06D0", "\uFBE6": "\u06D0", "\uFBE7": "\u06D0",
    "\uFEEF": "\u0649", "\uFEF0": "\u0649", "\uFBE8": "\u0649", "\uFBE9": "\u0649",
    "\uFEF1": "\u064A", "\uFEF2": "\u064A", "\uFEF3": "\u064A", "\uFEF4": "\u064A",
    "\uFEFB": "\u0644\u0627", "\uFEFC": "\u0644\u0627",
    "\uFBEA": "\u0626\u0627", "\uFBEB": "\u0626\u0627",
    "\uFBEC": "\u0626\u06D5", "\uFBED": "\u0626\u06D5",
    "\uFBEE": "\u0626\u0648", "\uFBEF": "\u0626\u0648",
    "\uFBF0": "\u0626\u06C7", "\uFBF1": "\u0626\u06C7",
    "\uFBF2": "\u0626\u06C6", "\uFBF3": "\u0626\u06C6",
    "\uFBF4": "\u0626\u06C8", "\uFBF5": "\u0626\u06C8",
    "\uFBF6": "\u0626\u06D0", "\uFBF7": "\u0626\u06D0", "\uFBF8": "\u0626\u06D0",
    "\uFBF9": "\u0626\u0649", "\uFBFA": "\u0626\u0649", "\uFBFB": "\u0626\u0649",
    # Common Arabic/Persian homoglyphs & LLM variants
    "\u0647": "\u06D5", "\u06A9": "\u0643", "\u06CC": "\u064A",
    "\u0622": "\u0627", "\u0623": "\u0627", "\u0625": "\u0627",
    "\u0629": "\u06D5",
}

AR_TO_UL: dict[str, str] = {
    "\u0626": "'", "\u0627": "a", "\u06D5": "e", "\u0628": "b",
    "\u067E": "p", "\u062A": "t", "\u062C": "j", "\u0686": "ch",
    "\u062E": "x", "\u062F": "d", "\u0631": "r", "\u0632": "z",
    "\u0698": "zh", "\u0633": "s", "\u0634": "sh", "\u063A": "gh",
    "\u0641": "f", "\u0642": "q", "\u0643": "k", "\u06AF": "g",
    "\u06AD": "ng", "\u0644": "l", "\u0645": "m", "\u0646": "n",
    "\u06BE": "h", "\u0648": "o", "\u06C7": "u", "\u06C6": "ö",
    "\u06C8": "ü", "\u06CB": "w", "\u06D0": "é", "\u0649": "i",
    "\u064A": "y",
}

AR_PUNCT_BASE: dict[str, str] = {
    "؟": "?",
    "،": ",",
    "؛": ";",
    "۔": ".",
    "٭": "*",
    "，": ",",
    "、": ",",
    "。": ".",
    "：": ":",
    "；": ";",
    "？": "?",
    "！": "!",
    "（": "(",
    "）": ")",
    "【": "[",
    "】": "]",
    "～": "~",
    "\u3000": " ",
}

AR_QUOTE_TO_GUILL: dict[str, str] = {
    "“": "«",
    "„": "«",
    "”": "»",
    "‟": "»",
}

PROPER_NOUN_CASING: dict[str, str] = {
    "bilibili": "Bilibili",
    "pilibabel": "PiliBabel",
    "piliplus": "PiliPlus",
    "android": "Android",
    "windows": "Windows",
    "linux": "Linux",
    "macos": "macOS",
    "ios": "iOS",
    "ai": "AI",
    "vip": "VIP",
    "uid": "UID",
    "up": "UP",
    "hd": "HD",
    "4k": "4K",
    "url": "URL",
    "api": "API",
    "json": "JSON",
    "http": "HTTP",
    "https": "HTTPS",
    "cdn": "CDN",
    "oled": "OLED",
    "hdr": "HDR",
    "fps": "FPS",
    "id": "ID",
    "uyghur": "Uyghur",
    "uyghurche": "Uyghurche",
    "uly": "ULY",
    "uey": "UEY",
}

UI_GLOSSARY_ULY: dict[str, str] = {
    "推荐": "Tewsiye",
    "热门": "Qizziq",
    "直播": "Neq meydan",
    "首页": "Bash bet",
    "动态": "Yéngiliq",
    "我的": "Méning",
    "设置": "Tengshesh",
    "搜索": "Izdesh",
    "取消": "Bikar qilish",
    "确定": "Jezm",
    "历史记录": "Tarix",
    "收藏": "Saqlash",
    "关注": "Egishish",
    "粉丝": "Me'shuqlar",
    "评论": "Bahash",
    "弹幕": "Danmu",
    "字幕": "Tag yéziq",
    "投稿": "Eser",
    "保存": "Saqlash",
    "重置": "Eslige qaytush",
    "刷新": "Yéngilash",
    "分享": "Hembehirlesh",
    "登录": "Kirish",
    "退出": "Chiqish",
    "下载": "Chüshürüsh",
    "缓存": "Saqlighuch",
    "全屏": "Tolux ékran",
    "清晰度": "Éniqliq",
    "倍速": "Sür'et",
    "音量": "Awaz",
    "消息": "Uchur",
    "通知": "Uqturush",
    "主页": "Bash bet",
    "分区": "Bölüm",
    "番剧": "Kartun",
    "影视": "Kino-TV",
    "频道": "Qanal",
    "主题": "Uslub",
    "字体": "Xet nusxisi",
    "语言": "Til",
    "关于": "Heqqide",
    "播放": "Qoyush",
    "暂停": "Toxtimish",
    "回复": "Jawab",
    "点赞": "Yaqturush",
}


def sha256_hex(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def build_uyghur_pack() -> tuple[pathlib.Path, int, str]:
    payload = {
        "version": 1,
        "id": "uey_to_uly",
        "standard": "ULY-2008",
        "presToBase": PRES_TO_BASE,
        "arToUl": AR_TO_UL,
        "arPunctBase": AR_PUNCT_BASE,
        "arQuoteToGuill": AR_QUOTE_TO_GUILL,
        "properNounCasing": PROPER_NOUN_CASING,
        "uiGlossary": UI_GLOSSARY_ULY,
    }
    raw = json.dumps(payload, ensure_ascii=False, separators=(",", ":"), sort_keys=True).encode("utf-8")
    buf = io.BytesIO()
    with gzip.GzipFile(filename="", mode="wb", fileobj=buf, mtime=0, compresslevel=9) as gz:
        gz.write(raw)
    gz_bytes = buf.getvalue()
    out_path = OUT_DIR / "uey_to_uly_pack.json.gz"
    out_path.write_bytes(gz_bytes)
    return out_path, len(gz_bytes), sha256_hex(gz_bytes)


def build_mongolian_pack() -> tuple[pathlib.Path, int, str]:
    lexicon_path = ROOT / "assets" / "mongolian" / "cyrl_to_mong_lexicon.json.gz"
    font_path = ROOT / "assets" / "fonts" / "NotoSansMongolian-Regular.ttf"
    gege_lic = ROOT / "assets" / "mongolian" / "GEGE-LICENSE.txt"
    font_lic = ROOT / "assets" / "fonts" / "NotoSansMongolian-OFL.txt"

    # When re-run after pre-bundled assets are removed, extract existing files from current zip.
    existing_zip = OUT_DIR / "mn_mong_pack.zip"
    if lexicon_path.exists() and font_path.exists():
        entries = [
            ("cyrl_to_mong_lexicon.json.gz", lexicon_path.read_bytes()),
            ("NotoSansMongolian-Regular.ttf", font_path.read_bytes()),
            ("GEGE-LICENSE.txt", gege_lic.read_bytes()),
            ("NotoSansMongolian-OFL.txt", font_lic.read_bytes()),
        ]
    elif existing_zip.exists():
        with zipfile.ZipFile(existing_zip, "r") as zin:
            entries = [
                ("cyrl_to_mong_lexicon.json.gz", zin.read("cyrl_to_mong_lexicon.json.gz")),
                ("NotoSansMongolian-Regular.ttf", zin.read("NotoSansMongolian-Regular.ttf")),
                ("GEGE-LICENSE.txt", gege_lic.read_bytes()),
                ("NotoSansMongolian-OFL.txt", font_lic.read_bytes()),
            ]
    else:
        raise FileNotFoundError("Missing Mongolian lexicon/font sources and existing mn_mong_pack.zip")

    buf = io.BytesIO()
    with zipfile.ZipFile(buf, mode="w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for name, data in entries:
            info = zipfile.ZipInfo(filename=name, date_time=(2026, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED if name.endswith(".txt") or name.endswith(".ttf") else zipfile.ZIP_STORED
            zf.writestr(info, data)
    zip_bytes = buf.getvalue()
    out_path = OUT_DIR / "mn_mong_pack.zip"
    out_path.write_bytes(zip_bytes)
    return out_path, len(zip_bytes), sha256_hex(zip_bytes)


def build_shavian_pack() -> tuple[pathlib.Path, int, str]:
    out_path = OUT_DIR / "en_shaw_pack.zip"
    if not SHAVIAN_SRC.exists():
        if out_path.exists():
            data = out_path.read_bytes()
            return out_path, len(data), sha256_hex(data)
        raise FileNotFoundError(f"Missing Shavian source repo at {SHAVIAN_SRC}")

    js_extract = (
        "const fs=require('fs'),vm=require('vm'),path=require('path');"
        "const src=process.argv[1];"
        "global.window=global;"
        "for(const f of ['tables.js','lts.js','data.js','readlex.js']){"
        "  vm.runInThisContext(fs.readFileSync(path.join(src,'web',f),'utf8'),{filename:f});"
        "}"
        "const d=global.SHAVIAN_DATA;"
        "const payload={"
        "  version:2,"
        "  id:'en_to_shaw',"
        "  sourceCommit:'" + SHAVIAN_SOURCE_COMMIT + "',"
        "  tables:global.SHAVIAN_TABLES,"
        "  lts:global.SHAVIAN_LTS,"
        "  data:{phChars:d.phChars,words:d.words,variants:d.variants||'',common:d.common||'',counts:d.counts||{},readlex:global.SHAVIAN_READLEX||''}"
        "};"
        "process.stdout.write(JSON.stringify(payload));"
    )
    proc = subprocess.run(
        ["node", "-e", js_extract, str(SHAVIAN_SRC)],
        capture_output=True,
        check=True,
    )
    raw = proc.stdout
    gz_buf = io.BytesIO()
    with gzip.GzipFile(filename="", mode="wb", fileobj=gz_buf, mtime=0, compresslevel=9) as gz:
        gz.write(raw)
    gz_bytes = gz_buf.getvalue()

    # Convert Noto Sans Shavian WOFF2 -> TTF for Flutter FontLoader
    from fontTools.ttLib import TTFont

    woff2_path = SHAVIAN_SRC / "data" / "noto-sans-shavian.woff2"
    with tempfile.NamedTemporaryFile(suffix=".ttf", delete=False) as tf:
        ttf_tmp = pathlib.Path(tf.name)
    try:
        font = TTFont(str(woff2_path))
        font.flavor = None
        font.save(str(ttf_tmp))
        ttf_bytes = ttf_tmp.read_bytes()
    finally:
        if ttf_tmp.exists():
            ttf_tmp.unlink()

    entries = [
        ("shavian_pack.json.gz", gz_bytes),
        ("NotoSansShavian-Regular.ttf", ttf_bytes),
        ("LICENSE.txt", (SHAVIAN_SRC / "LICENSE").read_bytes()),
        ("THIRD_PARTY_NOTICES.md", (SHAVIAN_SRC / "THIRD_PARTY_NOTICES.md").read_bytes()),
        ("CMUdict-LICENSE.txt", (SHAVIAN_SRC / "licenses" / "CMUdict-LICENSE.txt").read_bytes()),
        ("CC-BY-SA-4.0.txt", (SHAVIAN_SRC / "licenses" / "CC-BY-SA-4.0.txt").read_bytes()),
        ("OFL-1.1.txt", (SHAVIAN_SRC / "licenses" / "OFL-1.1.txt").read_bytes()),
        ("ReadLex-LICENSE.txt", (SHAVIAN_SRC / "licenses" / "ReadLex-LICENSE.txt").read_bytes()),
    ]
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, mode="w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for name, data in entries:
            info = zipfile.ZipInfo(filename=name, date_time=(2026, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_STORED if name.endswith(".gz") else zipfile.ZIP_DEFLATED
            zf.writestr(info, data)
    zip_bytes = buf.getvalue()
    out_path.write_bytes(zip_bytes)
    print(f"  shavian_pack.json.gz={len(gz_bytes)} NotoSansShavian-Regular.ttf={len(ttf_bytes)}")
    return out_path, len(zip_bytes), sha256_hex(zip_bytes)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for path, size, digest in (build_uyghur_pack(), build_mongolian_pack(), build_shavian_pack()):
        print(f"{path.relative_to(ROOT)}: bytes={size} sha256={digest}")


if __name__ == "__main__":
    main()
