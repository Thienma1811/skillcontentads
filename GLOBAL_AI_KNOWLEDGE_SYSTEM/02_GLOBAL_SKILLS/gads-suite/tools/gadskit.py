#!/usr/bin/env python3
"""gadskit — nghiên cứu từ khoá & lên camp Google Ads (CSV cho Ads Editor + Google Ads Script).

Dùng:  python tools/gadskit.py <lệnh> products/<slug> [...]
  research  <dir> <file|thư mục>... [--sum]  Keyword Planner export -> out/keywords.json + out/research.md
  conflicts <dir> [--negatives file.txt]     Từ phủ định nào chặn nhầm từ khoá chạy (exit 1 nếu có)
  build     <dir>                            RSA + out/editor_import.csv + out/ads_preview.md
  guardian  <dir>                            out/guardian.js (Google Ads Script, GAQL)
  terms     <dir> <search_terms_report>      Báo cáo Search terms -> đề xuất phủ định / từ khoá mới
Chỉ dùng thư viện chuẩn (Python 3.10+). Hồ sơ sản phẩm: <dir>/product.json.
"""

from __future__ import annotations

import argparse
import csv
import json
import math
import re
import sys
from pathlib import Path

# ---------------------------------------------------------------- đọc file


def load_profile(d: Path) -> dict:
    return json.loads((d / "product.json").read_text(encoding="utf-8"))


def out_dir(d: Path) -> Path:
    o = d / "out"
    o.mkdir(exist_ok=True)
    return o


def _has(cell: str, needles: list[str]) -> bool:
    c = cell.strip().lower()
    return any(n in c for n in needles)


def read_table(path: Path, key_needles: list[str]) -> tuple[list[str], list[list[str]]]:
    """Đọc CSV/TSV export từ Google Ads (UTF-16 hoặc UTF-8), bỏ các dòng tiêu đề phụ phía trên."""
    raw = path.read_bytes()
    if raw[:2] in (b"\xff\xfe", b"\xfe\xff"):
        text = raw.decode("utf-16")
    else:
        try:
            text = raw.decode("utf-8-sig")
        except UnicodeDecodeError:
            text = raw.decode("cp1252")
    lines = text.splitlines()
    for i, line in enumerate(lines):
        delim = "\t" if "\t" in line else ","
        cells = next(csv.reader([line], delimiter=delim), [])
        if len(cells) >= 3 and any(_has(c, key_needles) for c in cells):
            rows = list(csv.reader(lines[i + 1 :], delimiter=delim))
            return [c.strip() for c in cells], [
                r for r in rows if any(x.strip() for x in r)
            ]
    sys.exit(
        f"Không tìm thấy dòng tiêu đề trong {path} (cần cột chứa một trong: {key_needles})"
    )


def col(
    headers: list[str], needles: list[str], exclude: tuple = (), required: bool = True
) -> int | None:
    for n in needles:
        for i, h in enumerate(headers):
            hl = h.lower()
            if n in hl and not any(x in hl for x in exclude):
                return i
    if required:
        sys.exit(f"Thiếu cột {needles[0]!r}. Các cột đang có: {headers}")
    return None


def cell(row: list[str], i: int | None) -> str | None:
    return row[i] if i is not None and i < len(row) else None


def num(s: str | None) -> float | None:
    """'8,100' '1.300' '0,71' 'SGD 0.71' '+514%' '1K – 10K' -> số. '∞', '--' -> None."""
    if s is None:
        return None
    t = s.strip().lower().replace("\u00a0", "").replace(" ", "")
    if not t or t in {"--", "-", "∞", "+∞"}:
        return None
    mult = 1.0
    m = re.match(r"^([\d.,]+)([km])", t)  # khoảng '1k–10k' -> lấy cận dưới
    if m:
        t, mult = m.group(1), (1e3 if m.group(2) == "k" else 1e6)
    t = re.sub(r"[^\d.,\-]", "", t)
    if not re.search(r"\d", t):
        return None
    if "," in t and "." in t:
        t = (
            t.replace(".", "").replace(",", ".")
            if t.rfind(",") > t.rfind(".")
            else t.replace(",", "")
        )
    elif "," in t:
        t = (
            t.replace(",", "")
            if re.fullmatch(r"-?\d{1,3}(,\d{3})+", t)
            else t.replace(",", ".")
        )
    elif re.fullmatch(r"-?[1-9]\d{0,2}(\.\d{3})+", t):
        t = t.replace(".", "")
    try:
        return float(t) * mult
    except ValueError:
        return None


# ---------------------------------------------------------------- so khớp từ


def toks(s: str) -> list[str]:
    return re.findall(r"[a-z0-9]+(?:[.'][a-z0-9]+)*", s.lower().replace("’", "'"))


def has_phrase(t: list[str], p: list[str]) -> bool:
    n = len(p)
    return n > 0 and any(t[i : i + n] == p for i in range(len(t) - n + 1))


def has_any(t: list[str], phrases: list[str]) -> bool:
    return any(has_phrase(t, toks(p)) for p in phrases)


STOP = {"the", "a", "an", "of"}


def group_key(kw: str) -> str:
    out = []
    for w in toks(kw):
        w = w.replace("'s", "").replace("'", "")
        if w in STOP:
            continue
        if len(w) > 3 and w.endswith("s") and not w.endswith("ss"):
            w = w[:-1]
        out.append(w)
    return " ".join(sorted(out))


def blocks(match: str, neg: str, kw: str) -> bool:
    """Từ phủ định có chặn từ khoá không (phủ định không mở rộng biến thể gần đúng)."""
    n, k = toks(neg), toks(kw)
    if match == "exact":
        return n == k
    if match == "phrase":
        return has_phrase(k, n)
    return set(n) <= set(k)


def profile_negs(p: dict) -> list[tuple[str, str]]:
    return [
        (m, k)
        for m in ("phrase", "exact", "broad")
        for k in p.get("negatives", {}).get(m, [])
    ]


def parse_neg_file(path: Path) -> list[tuple[str, str]]:
    out = []
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        s = line.strip()
        if not s or s.startswith("#"):
            continue
        if s.startswith("[") and s.endswith("]"):
            out.append(("exact", s[1:-1]))
        elif s.startswith('"') and s.endswith('"'):
            out.append(("phrase", s[1:-1]))
        else:
            out.append(("broad", s))
    return out


def find_conflicts(
    negs: list[tuple[str, str]], kws: list[str]
) -> list[tuple[str, str, str]]:
    return [(m, n, kw) for m, n in negs for kw in kws if blocks(m, n, kw)]


def conflicts_md(conf: list[tuple[str, str, str]]) -> str:
    if not conf:
        return "✅ Không có từ phủ định nào chặn nhầm từ khoá chạy.\n"
    fmt = {"phrase": '"{}"', "exact": "[{}]", "broad": "{}"}
    lines = ["| Từ phủ định | Chặn mất từ khoá |", "|---|---|"]
    lines += [f"| `{fmt[m].format(n)}` | {kw} |" for m, n, kw in conf]
    return "🚨 **Xung đột — sửa trước khi lên camp:**\n\n" + "\n".join(lines) + "\n"


# ---------------------------------------------------------------- research

TIER_ORDER = {"tier1": 0, "tier2": 1, "competitor": 2, "review": 3, "negative": 4}
GKP_COLS = {
    "keyword": (["keyword", "từ khóa", "từ khoá"], (), True),
    "volume": (
        [
            "avg. monthly searches",
            "monthly searches",
            "trung bình hàng tháng",
            "hàng tháng",
        ],
        (),
        True,
    ),
    "chg3m": (["three month", "3 month", "ba tháng", "3 tháng"], (), False),
    "yoy": (["yoy", "year over year", "cùng kỳ", "so với năm"], (), False),
    "competition": (["competition", "cạnh tranh"], ("index", "chỉ số"), False),
    "bid_low": (["low range", "phạm vi thấp"], (), False),
    "bid_high": (["high range", "phạm vi cao"], (), False),
}


def classify(kw: str, p: dict) -> str:
    t, r = toks(kw), p["research"]
    if has_any(t, r["toxic_tokens"]):
        return "negative"
    if has_any(t, r.get("competitor_terms", [])):
        return "competitor"
    if has_any(t, r.get("exclusive_terms", [])) or (
        has_any(t, r["brand_terms"]) and has_any(t, r["product_terms"])
    ):
        return "tier1"
    if has_any(t, r.get("niche_terms", [])) and has_any(t, r.get("format_terms", [])):
        return "tier2"
    return "review"


def score(rec: dict, tier: str, p: dict) -> int:
    base = {"tier1": 60, "tier2": 35, "review": 10}.get(tier)
    if base is None:
        return 0
    s = base + min(25, 6 * math.log10((rec["volume"] or 0) + 1))
    if has_any(toks(rec["keyword"]), p["research"].get("buy_terms", [])):
        s += 10
    if (rec["yoy"] or 0) > 100 or (rec["chg3m"] or 0) > 100:
        s += 5
    return round(min(100, s))


def assign(kw: str, tier: str, p: dict) -> dict | None:
    t = toks(kw)
    cands = [g for g in p["ad_groups"] if g["tier"] == tier]
    for g in cands:
        if has_any(t, g.get("match_any", [])):
            return g
    return next(
        (g for g in cands if not g.get("match_any")), cands[0] if cands else None
    )


def fmt(v: float | None, nd: int = 0) -> str:
    return "—" if v is None else f"{v:,.{nd}f}"


def economics_md(p: dict) -> str:
    e, acc = p.get("economics"), p["account"]
    if not e:
        return ""
    ccy, rate = acc["currency"], acc.get("usd_per_unit", 1.0)
    lines = [
        "## Kinh tế đơn vị — trần CPA hoà vốn",
        "",
        f"| Gói | Khách trả (USD) | Giá vốn+ship | Phí cổng | CPA hoà vốn (USD) | CPA hoà vốn ({ccy}) |",
        "|---|---:|---:|---:|---:|---:|",
    ]
    for o in e["offers"]:
        fee = o["revenue"] * e["payment_fee_pct"] / 100 + e["payment_fee_fixed"]
        be = o["revenue"] - o["cogs"] - fee
        lines.append(
            f"| {o['name']} | {o['revenue']:.2f} | {o['cogs']:.2f} | {fee:.2f} | **{be:.2f}** | {be / rate:.2f} |"
        )
    tc = e["target_cpa"]
    lines += ["", f"Target CPA trong hồ sơ: **{tc} {ccy}** (~{tc * rate:.2f} USD).", ""]
    return "\n".join(lines)


def expand_files(items: list[str]) -> list[Path]:
    out: list[Path] = []
    for it in items:
        pth = Path(it)
        out += (
            sorted(q for q in pth.iterdir() if q.suffix.lower() in {".csv", ".tsv"})
            if pth.is_dir()
            else [pth]
        )
    return out


def cmd_research(a: argparse.Namespace) -> None:
    d = Path(a.dir)
    p, o = load_profile(d), out_dir(d)
    r = p["research"]
    files = expand_files(a.files)
    merged: dict[str, dict] = {}
    for f in files:
        h, data = read_table(f, GKP_COLS["keyword"][0])
        idx = {k: col(h, *spec) for k, spec in GKP_COLS.items()}
        for row in data:
            kw = (cell(row, idx["keyword"]) or "").strip().lower()
            if not kw:
                continue
            rec = {
                "keyword": kw,
                "volume": num(cell(row, idx["volume"])) or 0,
                "chg3m": num(cell(row, idx["chg3m"])),
                "yoy": num(cell(row, idx["yoy"])),
                "competition": (cell(row, idx["competition"]) or "").strip(),
                "bid_low": num(cell(row, idx["bid_low"])),
                "bid_high": num(cell(row, idx["bid_high"])),
            }
            old = merged.get(kw)
            if old is None:
                merged[kw] = rec
            elif a.sum:
                old["volume"] += rec["volume"]
            elif rec["volume"] > old["volume"]:
                merged[kw] = rec
    for kw in r.get("must_keep", []):
        merged.setdefault(
            kw.lower(),
            {
                "keyword": kw.lower(),
                "volume": 0,
                "chg3m": None,
                "yoy": None,
                "competition": "",
                "bid_low": None,
                "bid_high": None,
            },
        )

    overrides = {k.lower(): v for k, v in r.get("overrides", {}).items()}
    thresholds = r.get("phrase_min_volume", {})
    seen: dict[tuple, str] = {}
    out = []
    for rec in sorted(merged.values(), key=lambda x: (-x["volume"], len(x["keyword"]))):
        tier = overrides.get(rec["keyword"]) or classify(rec["keyword"], p)
        g = assign(rec["keyword"], tier, p) if tier in ("tier1", "tier2") else None
        bucket = None
        if rec["volume"] >= 100:
            sig = (
                rec["volume"],
                rec["bid_low"],
                rec["bid_high"],
                rec["chg3m"],
                rec["yoy"],
            )
            bucket = seen.setdefault(sig, rec["keyword"])
            bucket = None if bucket == rec["keyword"] else bucket
        phrase = g and rec["volume"] >= thresholds.get(tier, math.inf)
        rec.update(
            tier=tier,
            group_key=group_key(rec["keyword"]),
            score=score(rec, tier, p),
            ad_group=g["name"] if g else None,
            campaign=g["campaign"] if g else None,
            match_types=(["Exact", "Phrase"] if phrase else ["Exact"]) if g else [],
            same_bucket_as=bucket,
        )
        out.append(rec)
    # Phrase thừa: đã có phrase ngắn hơn cùng camp khớp cụm này.
    ph = [x for x in out if "Phrase" in x["match_types"]]
    for x in ph:
        kx = toks(x["keyword"])
        if any(
            y["campaign"] == x["campaign"]
            and len(toks(y["keyword"])) < len(kx)
            and has_phrase(kx, toks(y["keyword"]))
            for y in ph
        ):
            x["match_types"] = ["Exact"]
    out.sort(key=lambda x: (TIER_ORDER[x["tier"]], -x["score"], -x["volume"]))
    (o / "keywords.json").write_text(
        json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8"
    )

    conf = find_conflicts(
        profile_negs(p), [x["keyword"] for x in out if x["tier"] in ("tier1", "tier2")]
    )
    md = [
        f"# Nghiên cứu từ khoá — {p['name']}",
        "",
        f"Nguồn: {', '.join(f.name for f in files)}",
        "",
    ]
    md.append(economics_md(p))
    labels = {
        "tier1": "Tầng 1 — tên sản phẩm (đánh Top 1)",
        "tier2": "Tầng 2 — ngách + từ quy cách",
        "competitor": "Tên thương hiệu đối thủ (không tự đưa vào camp)",
        "review": "Cần người xem — không tự xếp được",
        "negative": "Đề xuất phủ định (chứa từ rác)",
    }
    for tier, label in labels.items():
        rows = [x for x in out if x["tier"] == tier]
        if not rows:
            continue
        uniq = sum(x["volume"] for x in rows if not x["same_bucket_as"])
        md += [
            f"## {label} — {len(rows)} từ, ~{uniq:,.0f} lượt/tháng (đã khử trùng bucket GKP)",
            "",
        ]
        md += [
            "| Từ khoá | Vol | Bid cao | 3T | YoY | Điểm | Match | Ad group | Ghi chú |",
            "|---|---:|---:|---:|---:|---:|---|---|---|",
        ]
        for x in rows:
            note = (
                f"cùng bucket với *{x['same_bucket_as']}*"
                if x["same_bucket_as"]
                else ""
            )
            md.append(
                f"| {x['keyword']} | {fmt(x['volume'])} | {fmt(x['bid_high'], 2)} | {fmt(x['chg3m'])}% | {fmt(x['yoy'])}% "
                f"| {x['score']} | {'+'.join(x['match_types'])} | {x['ad_group'] or ''} | {note} |"
            )
        md.append("")
    md += [
        (
            "> **Bucket GKP:** Keyword Planner gộp các biến thể gần nhau và hiển thị CÙNG một số volume. "
            "Các dòng ghi 'cùng bucket' KHÔNG được cộng thêm vào tổng nhu cầu."
        ),
        "",
        "## Kiểm tra xung đột từ phủ định (hồ sơ)",
        "",
        conflicts_md(conf),
    ]
    (o / "research.md").write_text("\n".join(md), encoding="utf-8")
    counts = {t: sum(1 for x in out if x["tier"] == t) for t in TIER_ORDER}
    print(f"OK {len(out)} từ khoá -> {o / 'keywords.json'}, {o / 'research.md'}")
    print("  " + ", ".join(f"{t}: {n}" for t, n in counts.items()))
    print(f"  xung đột phủ định: {len(conf)}")


def cmd_conflicts(a: argparse.Namespace) -> None:
    d = Path(a.dir)
    p = load_profile(d)
    kw_path = d / "out" / "keywords.json"
    kws = (
        [
            x["keyword"]
            for x in json.loads(kw_path.read_text("utf-8"))
            if x["tier"] in ("tier1", "tier2")
        ]
        if kw_path.exists()
        else []
    )
    kws += [
        k.lower() for k in p["research"].get("must_keep", []) if k.lower() not in kws
    ]
    negs = parse_neg_file(Path(a.negatives)) if a.negatives else profile_negs(p)
    conf = find_conflicts(negs, kws)
    print(conflicts_md(conf))
    sys.exit(1 if conf else 0)


# ---------------------------------------------------------------- build

HEAD = (
    [
        "Campaign",
        "Campaign Type",
        "Campaign Daily Budget",
        "Bid Strategy Type",
        "Maximum CPC bid limit",
        "Networks",
    ]
    + [
        "Languages",
        "Location",
        "Ad Group",
        "Max CPC",
        "Keyword",
        "Criterion Type",
        "Ad type",
    ]
    + [c for i in range(1, 16) for c in (f"Headline {i}", f"Headline {i} position")]
    + [f"Description {i}" for i in range(1, 5)]
    + [
        "Path 1",
        "Path 2",
        "Final URL",
        "Campaign Status",
        "Ad Group Status",
        "Status",
        "Ad Status",
    ]
)


def assemble_ad(g: dict, p: dict, errs: list[str], warns: list[str]) -> dict:
    ads = p["ads"]
    own, sh = ads.get(g["name"], {}), ads.get("shared", {})
    heads, seen = [], set()
    for h in own.get("headlines", []) + sh.get("headlines", []):
        h = h if isinstance(h, dict) else {"text": h}
        if h["text"].lower() not in seen:
            seen.add(h["text"].lower())
            heads.append(h)
    descs = list(
        dict.fromkeys(own.get("descriptions", []) + sh.get("descriptions", []))
    )
    if len(heads) > 15:
        warns.append(f"{g['name']}: {len(heads)} headline, chỉ lấy 15 cái đầu")
    if len(descs) > 4:
        warns.append(f"{g['name']}: {len(descs)} description, chỉ lấy 4 cái đầu")
    ad = {
        "headlines": heads[:15],
        "descriptions": descs[:4],
        "path1": own.get("path1", sh.get("path1", "")),
        "path2": own.get("path2", sh.get("path2", "")),
        "final_url": own.get("final_url", p["final_url"]),
    }
    name, pol = g["name"], p.get("policy", {})
    if not 3 <= len(ad["headlines"]) <= 15:
        errs.append(f"{name}: cần 3–15 headline (đang có {len(ad['headlines'])})")
    if not 2 <= len(ad["descriptions"]) <= 4:
        errs.append(f"{name}: cần 2–4 description (đang có {len(ad['descriptions'])})")
    for h in ad["headlines"]:
        if len(h["text"]) > 30:
            errs.append(f"{name}: headline {len(h['text'])}/30 ký tự: {h['text']!r}")
        if "!" in h["text"]:
            errs.append(f"{name}: headline không được chứa '!': {h['text']!r}")
    for t in ad["descriptions"]:
        if len(t) > 90:
            errs.append(f"{name}: description {len(t)}/90 ký tự: {t!r}")
        if t.count("!") > 1:
            errs.append(f"{name}: description tối đa 1 dấu '!': {t!r}")
    for k in ("path1", "path2"):
        if len(ad[k]) > 15:
            errs.append(f"{name}: {k} {len(ad[k])}/15 ký tự: {ad[k]!r}")
    for t in [h["text"] for h in ad["headlines"]] + ad["descriptions"]:
        for w in pol.get("block_words", []):
            if re.search(rf"(?<!\w){re.escape(w.lower())}(?!\w)", t.lower()):
                errs.append(f"{name}: '{w}' dễ bị Google coi là gây hiểu lầm — {t!r}")
        for w in re.findall(r"\b[A-Z]{4,}\b", t):
            if w not in pol.get("caps_ok", []):
                warns.append(f"{name}: chữ IN HOA '{w}' có thể bị từ chối — {t!r}")
    return ad


def check_assets(p: dict, errs: list[str], warns: list[str]) -> None:
    a = p.get("assets", {})
    links = a.get("sitelinks", [])
    for s in links:
        if len(s["text"]) > 25:
            errs.append(f"Sitelink {len(s['text'])}/25 ký tự: {s['text']!r}")
        for k in ("desc1", "desc2"):
            if len(s.get(k, "")) > 35:
                errs.append(f"Sitelink {k} {len(s[k])}/35 ký tự: {s[k]!r}")
    urls = [s.get("url", p["final_url"]) for s in links]
    if len(set(urls)) < len(urls):
        warns.append(
            "Nhiều sitelink trỏ CÙNG một URL — Google có thể từ chối; nên trỏ tới trang/biến thể khác nhau"
        )
    for c in a.get("callouts", []):
        if len(c) > 25:
            errs.append(f"Callout {len(c)}/25 ký tự: {c!r}")


def cmd_build(a: argparse.Namespace) -> None:
    d = Path(a.dir)
    p, o = load_profile(d), out_dir(d)
    kws = [
        k for k in json.loads((o / "keywords.json").read_text("utf-8")) if k["ad_group"]
    ]
    negs = profile_negs(p)
    conf = find_conflicts(negs, [k["keyword"] for k in kws])
    if conf:
        print(conflicts_md(conf))
        sys.exit(1)
    errs: list[str] = []
    warns: list[str] = []
    ads = {g["name"]: assemble_ad(g, p, errs, warns) for g in p["ad_groups"]}
    check_assets(p, errs, warns)
    if errs:
        print("LỖI — sửa product.json rồi chạy lại:\n  " + "\n  ".join(errs))
        sys.exit(1)

    rows: list[dict] = []
    md = [f"# Xem trước camp — {p['name']}", ""]
    ccy = p["account"]["currency"]
    for c in p["campaigns"]:
        ckws = [k for k in kws if k["campaign"] == c["name"]]
        if not ckws:
            warns.append(f"{c['name']}: không có từ khoá nào -> bỏ qua")
            continue
        limit = c.get("max_cpc_limit")
        rows.append(
            {
                "Campaign": c["name"],
                "Campaign Type": "Search",
                "Campaign Daily Budget": f"{c['budget']:.2f}",
                "Bid Strategy Type": c["bid_strategy"],
                "Maximum CPC bid limit": f"{limit:.2f}" if limit else "",
                "Networks": "Google Search",
                "Languages": c.get("language", "en"),
                "Campaign Status": c.get("status", "Paused"),
            }
        )
        rows += [
            {"Campaign": c["name"], "Location": loc, "Status": "Enabled"}
            for loc in c["locations"]
        ]
        rows += [
            {
                "Campaign": c["name"],
                "Keyword": n,
                "Criterion Type": f"Negative {m.capitalize()}",
                "Status": "Enabled",
            }
            for m, n in negs
        ]
        md += [
            f"## {c['name']} — {c.get('status', 'Paused')}",
            (
                f"Ngân sách {c['budget']} {ccy}/ngày · {c['bid_strategy']} · trần CPC {limit or '—'} {ccy} · "
                f"{', '.join(c['locations'])} · {len(negs)} từ phủ định"
            ),
            "",
        ]
        for g in [g for g in p["ad_groups"] if g["campaign"] == c["name"]]:
            gk = [k for k in ckws if k["ad_group"] == g["name"]]
            if not gk:
                warns.append(f"{g['name']}: không có từ khoá -> bỏ qua")
                continue
            cpc = c.get("ad_group_cpc", limit or 1.0)
            rows.append(
                {
                    "Campaign": c["name"],
                    "Ad Group": g["name"],
                    "Max CPC": f"{cpc:.2f}",
                    "Ad Group Status": "Enabled",
                }
            )
            for k in gk:
                rows += [
                    {
                        "Campaign": c["name"],
                        "Ad Group": g["name"],
                        "Keyword": k["keyword"],
                        "Criterion Type": mt,
                        "Status": "Enabled",
                    }
                    for mt in k["match_types"]
                ]
            ad = ads[g["name"]]
            r = {
                "Campaign": c["name"],
                "Ad Group": g["name"],
                "Ad type": "Responsive search ad",
                "Path 1": ad["path1"],
                "Path 2": ad["path2"],
                "Final URL": ad["final_url"],
                "Ad Status": "Enabled",
            }
            for i, h in enumerate(ad["headlines"], 1):
                r[f"Headline {i}"] = h["text"]
                if h.get("pin"):
                    r[f"Headline {i} position"] = h["pin"]
            for i, t in enumerate(ad["descriptions"], 1):
                r[f"Description {i}"] = t
            rows.append(r)
            fmt_kw = {"Exact": "[{}]", "Phrase": '"{}"'}
            kw_list = " ".join(
                f"`{fmt_kw[mt].format(k['keyword'])}`"
                for k in gk
                for mt in k["match_types"]
            )
            md += [
                f"### {g['name']} ({len(gk)} từ khoá)",
                "",
                kw_list,
                "",
                "| # | Headline | Ký tự | Pin |",
                "|---|---|---:|---|",
            ]
            md += [
                f"| {i} | {h['text']} | {len(h['text'])} | {h.get('pin', '')} |"
                for i, h in enumerate(ad["headlines"], 1)
            ]
            md += ["", "| # | Description | Ký tự |", "|---|---|---:|"]
            md += [
                f"| {i} | {t} | {len(t)} |" for i, t in enumerate(ad["descriptions"], 1)
            ]
            md += [
                "",
                f"URL: {ad['final_url']} · Path: /{ad['path1']}/{ad['path2']}",
                "",
            ]

    with (o / "editor_import.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=HEAD, restval="")
        w.writeheader()
        w.writerows(rows)

    assets = p.get("assets", {})
    if assets:
        md += [
            "## Tài sản cần thêm tay (Editor hoặc giao diện web)",
            "",
            "**Sitelinks**",
            "",
        ]
        md += [
            f"- {s['text']} ({len(s['text'])}) → {s.get('url', p['final_url'])}"
            for s in assets.get("sitelinks", [])
        ]
        md += [
            "",
            "**Callouts:** "
            + " · ".join(f"{c} ({len(c)})" for c in assets.get("callouts", [])),
            "",
        ]
    all_text = (
        json.dumps(p.get("ads", {}), ensure_ascii=False).lower()
        + json.dumps(assets, ensure_ascii=False).lower()
    )
    claims = [
        c for c in p.get("policy", {}).get("verify_claims", []) if c.lower() in all_text
    ]
    if claims:
        md += (
            ["## ⚠️ Phải khớp với trang đích trước khi chạy", ""]
            + [f"- [ ] {c}" for c in claims]
            + [""]
        )
    if warns:
        md += ["## Cảnh báo", ""] + [f"- {x}" for x in warns] + [""]
    (o / "ads_preview.md").write_text("\n".join(md), encoding="utf-8")
    print(f"OK {len(rows)} dòng -> {o / 'editor_import.csv'}, {o / 'ads_preview.md'}")
    for x in warns:
        print("  CẢNH BÁO:", x)


# ---------------------------------------------------------------- guardian

GUARDIAN_JS = r"""/**
 * GUARDIAN — Google Ads Script (GAQL) · sinh bởi: python tools/gadskit.py guardian
 * Sản phẩm: __NAME__ · Tài khoản: __ACCOUNT__ · Tiền tệ: __CCY__
 *
 * Cài: Công cụ (Tools) > Hành động hàng loạt (Bulk actions) > Tập lệnh (Scripts) > (+)
 *   1. Dán cả file, bấm Uỷ quyền (Authorize), chạy XEM TRƯỚC (Preview), đọc nhật ký.
 *   2. Ổn rồi mới sửa DRY_RUN = false và đặt lịch Hằng giờ (Hourly).
 *
 * A. Cảnh báo khi nhiều click mà 0 conversion (thẻ Purchase hỏng).
 * B. Phủ định [exact] cụm tìm kiếm chứa từ rác (so khớp NGUYÊN TỪ, "lds" không dính "worlds")
 *    hoặc tiêu >= WASTE_COST mà 0 conversion (trừ PROTECTED_PHRASES). Không thêm trùng.
 * C. Giữ Top 1: chỉ chỉnh bid ở camp MANUAL_CPC. Maximize Clicks/Conversions bỏ qua bid từ khoá.
 */
var CONFIG = __CONFIG__;

function main() {
  var log = [];
  checkConversionHealth(log);
  shieldSearchTerms(log);
  guardTopBids(log);
  Logger.log(log.join('\n'));
  var important = log.filter(function (l) { return /^\[(!|NEG|BID|ERR)\]/.test(l); });
  if (CONFIG.ALERT_EMAIL && important.length) {
    MailApp.sendEmail(CONFIG.ALERT_EMAIL,
      '[Guardian] ' + AdsApp.currentAccount().getName() + (CONFIG.DRY_RUN ? ' (DRY RUN)' : ''),
      log.join('\n'));
  }
}

function escapeRe(s) { return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'); }

function phraseRe(list) {
  if (!list || !list.length) return null;
  return new RegExp('(^|\\s)(' + list.map(escapeRe).join('|') + ')(?=\\s|$)');
}

var TOXIC_RE = phraseRe(CONFIG.TOXIC_TOKENS);
var PROTECTED_RE = phraseRe(CONFIG.PROTECTED_PHRASES);

function checkConversionHealth(log) {
  var it = AdsApp.search('SELECT metrics.clicks, metrics.conversions FROM customer ' +
    'WHERE segments.date DURING ' + CONFIG.TAG_LOOKBACK);
  var clicks = 0, conv = 0;
  while (it.hasNext()) {
    var r = it.next();
    clicks += Number(r.metrics.clicks || 0);
    conv += Number(r.metrics.conversions || 0);
  }
  if (clicks >= CONFIG.TAG_ALERT_CLICKS && conv === 0) {
    log.push('[!] ' + clicks + ' clicks nhưng 0 conversion (' + CONFIG.TAG_LOOKBACK +
      ') — kiểm tra thẻ Purchase / Shopify Customer events.');
  } else {
    log.push('[OK] ' + conv + ' conversions / ' + clicks + ' clicks (' + CONFIG.TAG_LOOKBACK + ').');
  }
}

function shieldSearchTerms(log) {
  var it = AdsApp.search(
    'SELECT campaign.id, campaign.name, search_term_view.search_term, metrics.cost_micros, metrics.conversions ' +
    'FROM search_term_view WHERE segments.date DURING ' + CONFIG.TERMS_LOOKBACK +
    " AND campaign.status = 'ENABLED' AND campaign.advertising_channel_type = 'SEARCH'");
  var agg = {};
  while (it.hasNext()) {
    var r = it.next();
    var term = String(r.searchTermView.searchTerm || '').toLowerCase().trim();
    if (!term) continue;
    var key = r.campaign.id + '|' + term;
    var a = agg[key] || (agg[key] = { cid: r.campaign.id, cname: r.campaign.name, term: term, cost: 0, conv: 0 });
    a.cost += Number(r.metrics.costMicros || 0) / 1e6;
    a.conv += Number(r.metrics.conversions || 0);
  }

  var todo = {};
  Object.keys(agg).forEach(function (k) {
    var a = agg[k], reason = null;
    if (TOXIC_RE && TOXIC_RE.test(a.term)) reason = 'từ rác';
    else if (a.conv === 0 && a.cost >= CONFIG.WASTE_COST && !(PROTECTED_RE && PROTECTED_RE.test(a.term)))
      reason = 'tiêu ' + a.cost.toFixed(2) + ', 0 conv';
    if (reason) (todo[a.cid] = todo[a.cid] || []).push({ term: a.term, reason: reason, cname: a.cname });
  });

  var added = 0;
  Object.keys(todo).forEach(function (cid) {
    var cit = AdsApp.campaigns().withIds([Number(cid)]).get();
    if (!cit.hasNext()) return;
    var camp = cit.next();
    var existing = {};
    var nit = camp.negativeKeywords().get();
    while (nit.hasNext()) existing[nit.next().getText().toLowerCase().replace(/^[\["]+|[\]"]+$/g, '')] = true;
    todo[cid].forEach(function (t) {
      if (existing[t.term] || t.term.split(' ').length > 10) return;
      log.push('[NEG] [' + t.term + '] -> ' + t.cname + ' (' + t.reason + ')');
      added++;
      if (!CONFIG.DRY_RUN) {
        try { camp.createNegativeKeyword('[' + t.term + ']'); existing[t.term] = true; }
        catch (e) { log.push('[ERR] ' + t.term + ': ' + e); }
      }
    });
  });
  log.push('[i] Phủ định ' + (CONFIG.DRY_RUN ? 'đề xuất' : 'đã thêm') + ': ' + added);
}

function guardTopBids(log) {
  var b = CONFIG.BID_GUARD;
  if (!b.ENABLED) { log.push('[i] Bid guard tắt.'); return; }
  var it = AdsApp.search(
    'SELECT ad_group.id, ad_group_criterion.criterion_id, ad_group_criterion.keyword.text, ' +
    'ad_group_criterion.effective_cpc_bid_micros, metrics.search_absolute_top_impression_share ' +
    'FROM keyword_view WHERE segments.date DURING ' + b.LOOKBACK +
    " AND campaign.status = 'ENABLED' AND ad_group.status = 'ENABLED' AND ad_group_criterion.status = 'ENABLED'" +
    " AND campaign.bidding_strategy_type = 'MANUAL_CPC' AND metrics.impressions >= " + b.MIN_IMPRESSIONS);
  var n = 0;
  while (it.hasNext()) {
    var r = it.next();
    var share = Number(r.metrics.searchAbsoluteTopImpressionShare);
    var bid = Number(r.adGroupCriterion.effectiveCpcBidMicros || 0) / 1e6;
    if (!(share >= 0) || !(bid > 0)) continue;
    var nb = null;
    if (share < b.LOW_IS && bid < b.MAX_CPC) nb = Math.min(b.MAX_CPC, bid * b.UP);
    else if (share > b.HIGH_IS && bid > b.MIN_CPC) nb = Math.max(b.MIN_CPC, bid * b.DOWN);
    if (nb === null) continue;
    nb = Math.round(nb * 100) / 100;
    if (nb === bid) continue;
    log.push('[BID] ' + r.adGroupCriterion.keyword.text + ' | AbsTop ' + (share * 100).toFixed(0) + '% | ' +
      bid.toFixed(2) + ' -> ' + nb.toFixed(2));
    n++;
    if (!CONFIG.DRY_RUN) {
      var kit = AdsApp.keywords().withIds([[Number(r.adGroup.id), Number(r.adGroupCriterion.criterionId)]]).get();
      if (kit.hasNext()) kit.next().bidding().setCpc(nb);
    }
  }
  log.push('[i] Bid guard (chỉ camp Manual CPC): ' + n + ' từ khoá ' + (CONFIG.DRY_RUN ? 'đề xuất chỉnh' : 'đã chỉnh') + '.');
}
"""


def cmd_guardian(a: argparse.Namespace) -> None:
    d = Path(a.dir)
    p, o = load_profile(d), out_dir(d)
    g, bg = p.get("guardian", {}), p.get("guardian", {}).get("bid_guard", {})
    cfg = {
        "DRY_RUN": g.get("dry_run", True),
        "ALERT_EMAIL": g.get("alert_email", ""),
        "TAG_LOOKBACK": g.get("tag_lookback", "LAST_7_DAYS"),
        "TAG_ALERT_CLICKS": g.get("tag_alert_clicks", 80),
        "TERMS_LOOKBACK": g.get("terms_lookback", "LAST_30_DAYS"),
        "WASTE_COST": g.get("waste_cost", 1.5 * p["economics"]["target_cpa"]),
        "TOXIC_TOKENS": [t.lower() for t in p["research"]["toxic_tokens"]],
        "PROTECTED_PHRASES": [t.lower() for t in g.get("protected_phrases", [])],
        "BID_GUARD": {
            "ENABLED": bg.get("enabled", True),
            "LOOKBACK": bg.get("lookback", "LAST_7_DAYS"),
            "MIN_IMPRESSIONS": bg.get("min_impressions", 50),
            "LOW_IS": bg.get("low_is", 0.72),
            "HIGH_IS": bg.get("high_is", 0.88),
            "UP": bg.get("up", 1.10),
            "DOWN": bg.get("down", 0.92),
            "MAX_CPC": bg.get("max_cpc", 2.0),
            "MIN_CPC": bg.get("min_cpc", 0.3),
        },
    }
    js = (
        GUARDIAN_JS.replace("__CONFIG__", json.dumps(cfg, ensure_ascii=False, indent=2))
        .replace("__NAME__", p["name"])
        .replace("__ACCOUNT__", p["account"].get("id", ""))
        .replace("__CCY__", p["account"]["currency"])
    )
    (o / "guardian.js").write_text(js, encoding="utf-8")
    print(f"OK -> {o / 'guardian.js'} (DRY_RUN={cfg['DRY_RUN']})")


# ---------------------------------------------------------------- search terms

TERMS_COLS = {
    "term": (["search term", "cụm từ tìm kiếm", "truy vấn tìm kiếm"], (), True),
    "campaign": (["campaign", "chiến dịch"], ("type", "loại", "id"), False),
    "clicks": (["clicks", "lượt nhấp", "số lần nhấp"], (), False),
    "cost": (["cost", "chi phí"], ("/", "conv", "chuyển đổi"), True),
    "conv": (
        ["conversions", "lượt chuyển đổi", "chuyển đổi"],
        (
            "value",
            "giá trị",
            "rate",
            "tỷ lệ",
            "/",
            "cost",
            "chi phí",
            "all conv",
            "tất cả",
        ),
        True,
    ),
}


def cmd_terms(a: argparse.Namespace) -> None:
    d = Path(a.dir)
    p, o = load_profile(d), out_dir(d)
    r, g = p["research"], p.get("guardian", {})
    opt = p.get("optimizer", {})
    h, data = read_table(Path(a.file), TERMS_COLS["term"][0])
    idx = {k: col(h, *spec) for k, spec in TERMS_COLS.items()}
    waste = g.get("waste_cost", 1.5 * p["economics"]["target_cpa"])
    kw_path = o / "keywords.json"
    existing = (
        {k["keyword"] for k in json.loads(kw_path.read_text("utf-8"))}
        if kw_path.exists()
        else set()
    )

    agg: dict[tuple, dict] = {}
    for row in data:
        term = (cell(row, idx["term"]) or "").strip().lower()
        if not term or term.startswith(("total", "tổng")):
            continue
        camp = cell(row, idx["campaign"]) or ""
        x = agg.setdefault(
            (camp, term),
            {"campaign": camp, "term": term, "clicks": 0.0, "cost": 0.0, "conv": 0.0},
        )
        x["clicks"] += num(cell(row, idx["clicks"])) or 0
        x["cost"] += num(cell(row, idx["cost"])) or 0
        x["conv"] += num(cell(row, idx["conv"])) or 0

    negs, harvest = [], []
    for x in agg.values():
        t = toks(x["term"])
        if has_any(t, r["toxic_tokens"]):
            negs.append((x, "từ rác"))
        elif (
            x["conv"] == 0
            and x["cost"] >= waste
            and not has_any(t, g.get("protected_phrases", []))
        ):
            negs.append((x, f"tiêu {x['cost']:.2f}, 0 conv"))
        elif x["conv"] >= 1 and x["term"] not in existing:
            harvest.append(x)
    conf = find_conflicts([("exact", x["term"]) for x, _ in negs], sorted(existing))

    cost = sum(x["cost"] for x in agg.values())
    conv = sum(x["conv"] for x in agg.values())
    ccy, tcpa = p["account"]["currency"], p["economics"]["target_cpa"]
    cpa = cost / conv if conv else None
    a1, a2 = opt.get("maxconv_at", 15), opt.get("tcpa_at", 30)
    if conv < a1:
        phase = f"**Pha 1** ({conv:.0f} < {a1} conv): giữ Maximize Clicks + trần CPC; ưu tiên sửa tracking, dọn search terms."
    elif conv < a2 or cpa is None or cpa > tcpa * 1.15:
        phase = f"**Pha 2** ({conv:.0f} conv): chuyển/giữ Maximize Conversions, chưa đặt target; đợi CPA ổn định."
    else:
        step = opt.get("scale_step_pct", 20)
        phase = f"**Pha 3** ({conv:.0f} conv, CPA {cpa:.2f} ≤ target): đặt tCPA ≈ CPA thực tế ±10–15%, tăng ngân sách +{step}%/48h nếu CPA còn dưới hoà vốn."

    md = [
        f"# Search terms — {p['name']}",
        "",
        f"Tổng chi {cost:,.2f} {ccy} · {conv:.0f} conv · CPA {fmt(cpa, 2)} {ccy} (target {tcpa})",
        "",
        "## Pha tối ưu đề xuất",
        "",
        phase,
        "",
        f"## Đề xuất phủ định [exact] — {len(negs)}",
        "",
        "| Cụm tìm kiếm | Camp | Chi | Conv | Lý do |",
        "|---|---|---:|---:|---|",
    ]
    md += [
        f"| {x['term']} | {x['campaign']} | {x['cost']:.2f} | {x['conv']:.0f} | {why} |"
        for x, why in negs
    ]
    md += [
        "",
        "### Kiểm tra: phủ định đề xuất có chặn từ khoá đang chạy không",
        "",
        conflicts_md(conf),
    ]
    md += [
        f"## Ứng viên thêm làm từ khoá (có conv, chưa có trong keywords.json) — {len(harvest)}",
        "",
    ]
    md += [
        f"- `[{x['term']}]` — {x['conv']:.0f} conv, chi {x['cost']:.2f} ({x['campaign']})"
        for x in harvest
    ]
    (o / "terms_review.md").write_text("\n".join(md) + "\n", encoding="utf-8")
    (o / "negatives_to_add.txt").write_text(
        "\n".join(f"[{x['term']}]" for x, _ in negs) + "\n", encoding="utf-8"
    )
    print(
        f"OK {len(agg)} cụm -> {o / 'terms_review.md'}; phủ định {len(negs)}, từ khoá mới {len(harvest)}, xung đột {len(conf)}"
    )


# ---------------------------------------------------------------- main


def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("research")
    s.add_argument("dir")
    s.add_argument("files", nargs="+")
    s.add_argument(
        "--sum",
        action="store_true",
        help="cộng volume giữa các file (mỗi file là 1 quốc gia)",
    )
    s = sub.add_parser("conflicts")
    s.add_argument("dir")
    s.add_argument(
        "--negatives", help='file .txt: "phrase" / [exact] / broad, mỗi dòng 1 từ'
    )
    s = sub.add_parser("build")
    s.add_argument("dir")
    s = sub.add_parser("guardian")
    s.add_argument("dir")
    s = sub.add_parser("terms")
    s.add_argument("dir")
    s.add_argument("file")
    a = ap.parse_args()
    {
        "research": cmd_research,
        "conflicts": cmd_conflicts,
        "build": cmd_build,
        "guardian": cmd_guardian,
        "terms": cmd_terms,
    }[a.cmd](a)


if __name__ == "__main__":
    main()
