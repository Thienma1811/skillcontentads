#!/usr/bin/env python3
"""Đo bộ test: thời gian từng test, test chậm, test chập chờn (chạy lặp N lần).

Đọc JUnit XML nên dùng được cho pytest (mặc định), vitest, jest… — miễn lệnh ghi
JUnit XML ra đường dẫn thay cho chỗ giữ {junit}.

Ví dụ:
  python do_bo_test.py --thu-muc D:/repo --lap 3
  python do_bo_test.py --thu-muc D:/repo --dich "tests/test_a.py tests/test_b.py" --lap 5
  python do_bo_test.py --thu-muc D:/repo --lenh "npx vitest run --reporter=junit --outputFile={junit}"

Mã thoát: 0 = mọi lượt đều qua, không chập chờn; 1 = có test hỏng hoặc chập chờn;
2 = không chạy được / không đọc được kết quả.
"""
from __future__ import annotations

import argparse
import json
import statistics
import subprocess
import sys
import tempfile
import time
import xml.etree.ElementTree as ET
from pathlib import Path

LENH_PYTEST = '"{python}" -m pytest {dich} -q -p no:cacheprovider --junitxml="{junit}"'


def doc_junit(duong_dan: Path) -> dict[str, tuple[str, float]]:
    """Trả về {tên test: (kết quả, giây)} với kết quả ∈ pass/fail/skip."""
    goc = ET.parse(duong_dan).getroot()
    kq: dict[str, tuple[str, float]] = {}
    for tc in goc.iter("testcase"):
        ten = f'{tc.get("classname", "")}::{tc.get("name", "")}'
        giay = float(tc.get("time") or 0.0)
        if tc.find("skipped") is not None:
            trang_thai = "skip"
        elif tc.find("failure") is not None or tc.find("error") is not None:
            trang_thai = "fail"
        else:
            trang_thai = "pass"
        kq[ten] = (trang_thai, giay)
    return kq


def chay_mot_luot(lenh_mau: str, thu_muc: Path, dich: str, python: str, tam: Path, so: int):
    junit = tam / f"luot-{so}.xml"
    lenh = lenh_mau.format(python=python, dich=dich, junit=junit)
    bd = time.perf_counter()
    p = subprocess.run(lenh, shell=True, cwd=thu_muc, capture_output=True, text=True,
                       encoding="utf-8", errors="replace")
    giay = time.perf_counter() - bd
    if not junit.exists():
        duoi = (p.stdout + p.stderr)[-2000:]
        raise RuntimeError(f"Lượt {so}: không có JUnit XML (mã thoát {p.returncode}).\n{duoi}")
    return doc_junit(junit), giay, p.returncode


def tong_hop(cac_luot: list[dict[str, tuple[str, float]]], nguong: float):
    ten_tat_ca = sorted(set().union(*[l.keys() for l in cac_luot]))
    chap_chon, hong, cham = [], [], []
    tong_thoi_gian = 0.0
    trung_vi: dict[str, float] = {}
    for ten in ten_tat_ca:
        kqs = [l[ten][0] for l in cac_luot if ten in l]
        tgs = [l[ten][1] for l in cac_luot if ten in l]
        tv = statistics.median(tgs)
        trung_vi[ten] = tv
        tong_thoi_gian += tv
        co = set(kqs) - {"skip"}
        if "pass" in co and "fail" in co:
            chap_chon.append({"test": ten, "ket_qua": kqs})
        elif co == {"fail"}:
            hong.append(ten)
    for ten, tv in sorted(trung_vi.items(), key=lambda x: -x[1]):
        if tv >= nguong:
            cham.append({"test": ten, "giay": round(tv, 2),
                         "ti_trong": tv / tong_thoi_gian if tong_thoi_gian else 0.0})
    dem = {"pass": 0, "fail": 0, "skip": 0}
    for l in cac_luot[-1:]:
        for kq, _ in l.values():
            dem[kq] += 1
    top10 = sorted(trung_vi.items(), key=lambda x: -x[1])[:10]
    return {
        "so_test": len(ten_tat_ca),
        "luot_cuoi": dem,
        "tong_thoi_gian_test_giay": round(tong_thoi_gian, 1),
        "chap_chon": chap_chon,
        "hong_co_dinh": hong,
        "cham": cham,
        "top10": [{"test": t, "giay": round(g, 2)} for t, g in top10],
    }


def in_bao_cao(th: dict, cac_luot_giay: list[float], nguong: float) -> str:
    d = []
    d.append("# Đo bộ test")
    d.append("")
    d.append(f"- Số test: {th['so_test']} | lượt cuối: qua {th['luot_cuoi']['pass']}, "
             f"hỏng {th['luot_cuoi']['fail']}, bỏ qua {th['luot_cuoi']['skip']}")
    d.append("- Thời gian thực mỗi lượt: " + ", ".join(f"{g:.0f} s" for g in cac_luot_giay))
    d.append(f"- Tổng thời gian các test (trung vị): {th['tong_thoi_gian_test_giay']} s")
    d.append(f"- Chập chờn: {len(th['chap_chon'])} | hỏng cố định: {len(th['hong_co_dinh'])} | "
             f"chậm (≥ {nguong:g} s): {len(th['cham'])}")
    if th["chap_chon"]:
        d += ["", "## Chập chờn (lúc qua lúc hỏng)"]
        d += [f"- `{x['test']}` — {', '.join(x['ket_qua'])}" for x in th["chap_chon"]]
    if th["hong_co_dinh"]:
        d += ["", "## Hỏng ở mọi lượt"]
        d += [f"- `{t}`" for t in th["hong_co_dinh"]]
    if th["cham"]:
        tong_cham = sum(x["giay"] for x in th["cham"])
        ti_trong = min(1.0, sum(x["ti_trong"] for x in th["cham"]))
        d += ["", f"## Chậm (≥ {nguong:g} s) — cộng {tong_cham:.0f} s, {ti_trong:.0%} tổng"]
        d += [f"- {x['giay']:>7.2f} s  `{x['test']}`" for x in th["cham"]]
    d += ["", "## 10 test lâu nhất"]
    d += [f"- {x['giay']:>7.2f} s  `{x['test']}`" for x in th["top10"]]
    return "\n".join(d)


def main() -> int:
    for luong in (sys.stdout, sys.stderr):
        try:
            luong.reconfigure(encoding="utf-8")
        except Exception:
            pass
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--thu-muc", default=".", help="thư mục gốc repo (chạy lệnh tại đây)")
    ap.add_argument("--dich", default="tests", help="đường dẫn test cho pytest (cách nhau bởi dấu cách)")
    ap.add_argument("--lenh", default=LENH_PYTEST,
                    help="mẫu lệnh, có {junit}; pytest mặc định dùng thêm {python} và {dich}")
    ap.add_argument("--python", default=None,
                    help="python dùng chạy pytest (mặc định: .venv của repo nếu có, không thì python hiện tại)")
    ap.add_argument("--lap", type=int, default=1, help="số lượt chạy (≥2 để tìm chập chờn)")
    ap.add_argument("--nguong-cham", type=float, default=5.0, help="giây; trung vị ≥ ngưỡng là chậm")
    ap.add_argument("--ra", default=None, help="thư mục ghi do-bo-test.json và do-bo-test.md")
    a = ap.parse_args()

    thu_muc = Path(a.thu_muc).resolve()
    python = a.python
    if python is None:
        for ung_vien in (thu_muc / ".venv" / "Scripts" / "python.exe", thu_muc / ".venv" / "bin" / "python"):
            if ung_vien.exists():
                python = str(ung_vien)
                break
        else:
            python = sys.executable

    cac_luot, cac_giay = [], []
    with tempfile.TemporaryDirectory() as t:
        for i in range(1, max(1, a.lap) + 1):
            try:
                kq, giay, _ = chay_mot_luot(a.lenh, thu_muc, a.dich, python, Path(t), i)
            except Exception as e:  # không chạy được thì báo rõ, không giả kết quả
                print(f"LỖI: {e}", file=sys.stderr)
                return 2
            cac_luot.append(kq)
            cac_giay.append(giay)
            print(f"lượt {i}/{a.lap}: {len(kq)} test, {giay:.0f} s", file=sys.stderr)

    th = tong_hop(cac_luot, a.nguong_cham)
    bao_cao = in_bao_cao(th, cac_giay, a.nguong_cham)
    print(bao_cao)
    if a.ra:
        ra = Path(a.ra)
        ra.mkdir(parents=True, exist_ok=True)
        th["thoi_gian_luot_giay"] = [round(g, 1) for g in cac_giay]
        (ra / "do-bo-test.json").write_text(json.dumps(th, ensure_ascii=False, indent=2), encoding="utf-8")
        (ra / "do-bo-test.md").write_text(bao_cao + "\n", encoding="utf-8")
    return 1 if (th["chap_chon"] or th["hong_co_dinh"]) else 0


if __name__ == "__main__":
    sys.exit(main())
