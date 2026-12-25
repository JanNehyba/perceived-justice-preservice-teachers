#!/usr/bin/env python3
"""Kolik respondentů se v nepovinném poli „poznámka“ vyjádřilo k položkám o spravedlnosti.

Texty poznámek zůstávají jen v původních formulářích, do zpracovaných dat ani do tohoto
repozitáře se neukládají. Tento skript proto pracuje s jejich počty podle ročníku.
Počítá se poznámka, která se týká položek dotazníku (jejich srozumitelnosti, stupnice,
situace, vlastní odpovědi nebo názoru na jejich obsah), ne poznámka o praxi, osobních
údajích nebo pozdrav. Zařazení vzniklo přečtením všech poznámek, bez druhého hodnotitele.

Počet odpovědí v ročníku se bere ze zpracovaných dat.
Předěl: položky se vybíraly podle dat z roku 2021, od roku 2022 se používá 26 položek.

Výstup: vystupy/tabulky/06_poznamky_cisla.csv (metric, value).
Užití:  python analyzy/scripts/poznamky_respondentu.py
"""
from __future__ import annotations

import csv
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "data" / "processed"
K_POLOZKAM = {2020: 10, 2021: 17, 2022: 0, 2023: 2, 2024: 4, 2026: 0}


def radky(soubor: str) -> list[dict]:
    with open(DATA / soubor, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def main() -> None:
    n = {r: len(radky(f)) for r, f in ((2020, "justice_2020_clean.csv"), (2021, "justice_2021_pool36.csv"), (2022, "justice_2022_clean.csv"))}
    n.update({int(k): v for k, v in Counter(r["wave"] for r in radky("justice_final.csv")).items()})
    assert set(n) == set(K_POLOZKAM), n
    out = [(f"n_{r}", n[r]) for r in sorted(n)] + [(f"poznamky_{r}", K_POLOZKAM[r]) for r in sorted(n)]
    for jm, roky in (("do_vyberu", (2020, 2021)), ("po_vyberu", (2022, 2023, 2024, 2026))):
        k, m = sum(K_POLOZKAM[r] for r in roky), sum(n[r] for r in roky)
        out += [(f"poznamky_{jm}", k), (f"n_{jm}", m), (f"podil_{jm}", round(k / m, 4))]
    with open(ROOT / "vystupy" / "tabulky" / "06_poznamky_cisla.csv", "w", encoding="utf-8", newline="\n") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["metric", "value"])
        w.writerows(out)
    for r in out:
        print(*r)


if __name__ == "__main__":
    main()
