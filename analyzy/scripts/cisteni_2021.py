#!/usr/bin/env python3
"""Čištění dat vlny 2021: jak z 433 odpovědí vzniklo 346 odpovědí publikované analýzy.

Vstupy (jen čtení; nic se nepřepisuje):
  - data/raw/forms_2021_anonymized.csv  433 odpovědí (36 položek, 6 položek lži-škály, datum);
  - data/raw/justice_2021.csv           346 odpovědí publikované analýzy (26 položek, cp1250).

Postup:
  1. Každý řádek publikovaného souboru se dohledá v plném souboru podle shody všech
     26 položek (pořadí položek výchozího souboru viz POOL; položka 17 publikovaného
     číslování je v plném souboru reverzní, proto 8 − x).
  2. Odpovědi se rozdělí podle data: publikovaný soubor končí 3. 5. 2021.
  3. Mezi odpověďmi do 3. 5. 2021 se označí krajní odpovědi na lži-škále: nejvyšší stupeň (5)
     u všech tří kladně formulovaných položek, nebo nejnižší stupeň (1) u všech tří záporně
     formulovaných položek.
  4. Zbylé vyřazené odpovědi (bez krajního vzorce) se jen spočítají. Důvod jejich vyřazení
     je v poznámce respondenta k dotazníku; pole s poznámkou bylo při anonymizaci odstraněno,
     z těchto dat ho proto ověřit nelze.

Výstup: vystupy/tabulky/06_cisteni2021_cisla.csv (metric, value).
Užití:  python analyzy/scripts/cisteni_2021.py
"""
from __future__ import annotations

import csv
import sys
from collections import defaultdict
from pathlib import Path

import pandas as pd

H1 = Path(__file__).resolve().parents[2]
RAW = H1 / "data" / "raw"
OUT = H1 / "vystupy" / "tabulky" / "06_cisteni2021_cisla.csv"

# pořadí 26 publikovaných položek ve výchozím souboru 36 položek (1 = první položka formuláře)
POOL = [1, 2, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 28, 31, 36]
REVERZNI = 16          # index v POOL (publikovaná položka 17)
PRVNI_POLOZKA = 7      # sloupec první položky v forms_2021_anonymized.csv
LZI = slice(43, 49)    # šest položek lži-škály (stupnice 1–5): tři kladné, tři záporné
UZAVERKA = pd.Timestamp("2021-05-03")


def main() -> int:
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except AttributeError:
        pass
    f = pd.read_csv(RAW / "forms_2021_anonymized.csv")
    j = pd.read_csv(RAW / "justice_2021.csv", encoding="cp1250")

    plny = f.iloc[:, [PRVNI_POLOZKA - 1 + p for p in POOL]].to_numpy().copy()
    plny[:, REVERZNI] = 8 - plny[:, REVERZNI]
    index = defaultdict(list)
    for i, radek in enumerate(plny):
        index[tuple(radek)].append(i)
    ponechane = []
    for radek in j.iloc[:, 1:].to_numpy():
        kandidati = index.get(tuple(radek), [])
        if not kandidati:
            raise SystemExit("Publikovaný řádek nemá protějšek v plném souboru.")
        ponechane.append(kandidati.pop(0))

    f["ponechano"] = False
    f.loc[ponechane, "ponechano"] = True
    f["den"] = pd.to_datetime(f["datum"])
    lzi = f.iloc[:, LZI]
    kladne, zaporne = lzi.iloc[:, :3], lzi.iloc[:, 3:]
    f["krajni"] = (kladne == 5).all(axis=1) | (zaporne == 1).all(axis=1)

    vcas = f[f["den"] <= UZAVERKA]
    pozde = f[f["den"] > UZAVERKA]
    cisla = {
        "n_odpovedi_celkem": len(f),
        "n_publikovana_analyza": int(f["ponechano"].sum()),
        "n_do_3_5_2021": len(vcas),
        "n_po_3_5_2021": len(pozde),
        "n_po_3_5_2021_v_roce_2021": int((pozde["den"].dt.year == 2021).sum()),
        "n_po_3_5_2021_v_roce_2022": int((pozde["den"].dt.year == 2022).sum()),
        "n_po_3_5_2021_ponechano": int(pozde["ponechano"].sum()),
        "n_vyrazeno_do_3_5_2021": int((~vcas["ponechano"]).sum()),
        "n_krajni_lzi_skala": int(vcas["krajni"].sum()),
        "n_krajni_lzi_skala_ponechano": int((vcas["krajni"] & vcas["ponechano"]).sum()),
        "n_vyrazeno_bez_krajniho_vzorce": int((~vcas["krajni"] & ~vcas["ponechano"]).sum()),
        "posledni_den_publikovane_analyzy": str(f.loc[f["ponechano"], "den"].max().date()),
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    with OUT.open("w", encoding="utf-8", newline="") as fh:
        w = csv.writer(fh, quoting=csv.QUOTE_ALL)
        w.writerow(["metric", "value"])
        for k, v in cisla.items():
            w.writerow([k, v])
    for k, v in cisla.items():
        print(f"{k}: {v}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
