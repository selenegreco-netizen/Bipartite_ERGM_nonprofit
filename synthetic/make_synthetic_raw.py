#!/usr/bin/env python3
"""
make_synthetic_raw.py — Matrici SINTETICHE con la stessa struttura dei file di
partenza della preparazione in Python (matr_rel_2021.xlsx, matrix_attributes_alfa.xlsx).
Non contengono dati ISTAT: valori generati casualmente, solo per provare il codice.

Uso (dalla cartella del progetto):
    python synthetic/make_synthetic_raw.py synthetic/raw
"""
import sys
from pathlib import Path

import numpy as np
import pandas as pd

out = Path(sys.argv[1] if len(sys.argv) > 1 else "synthetic/raw")
out.mkdir(parents=True, exist_ok=True)
rng = np.random.default_rng(2026)
N = 800
ids = [f"Q{i:06d}" for i in range(1, N + 1)]

rel = ["rel_beneficiaries", "rel_donors", "rel_associates", "rel_paidworkers",
       "rel_volunteers", "rel_publicentities", "rel_reglocadm", "rel_localhealthauth",
       "rel_eduresinst", "rel_civilfund", "rel_bankingfund", "rel_IIlevorg",
       "rel_politicalpartiesunions", "rel_religiousentities", "rel_socialnetmovements",
       "rel_media", "rel_creditinst", "rel_npos", "rel_privatesec"]
p = [.5, .3, .5, .2, .4] + [.05, .35, .15, .2, .02, .05, .05, .05, .15, .07, .1, .1, .2, .1]
m = pd.DataFrame((rng.random((N, len(rel))) < p).astype(int), columns=rel)
m.insert(0, "id", ids)
m.to_excel(out / "matr_rel_2021.xlsx", index=False)

regions = ["Piemonte", "Lombardia", "Veneto", "Province Autonome di Trento e Bolzano",
           "Emilia-Romagna", "Toscana", "Lazio", "Campania", "Puglia", "Sicilia", "Sardegna"]
a = pd.DataFrame({
    "id": ids,
    "region": rng.choice(regions, N),
    "legal_form": rng.choice([1, 2, 3, 4], N, p=[.63, .11, .09, .17]),
    "activity_area": rng.integers(1, 15, N),
    "activity_target_orientation": rng.choice([1, 2, 3, 4], N, p=[.05, .07, .13, .75]),
    "mission_right_promo_prot": rng.choice([1, 2], N),
    "mission_support_vulnerabilities": rng.choice([1, 2], N),
    "mission_common_goods": rng.choice([1, 2], N, p=[.3, .7]),
    "paid_workers": rng.choice([0, 0, 0, 2, 8, 15, 40, 120], N),
    "volunteers": rng.choice([0, 3, 9, 12, 30, 60, 200], N),
})
a.to_excel(out / "matrix_attributes_alfa.xlsx", index=False)
print(f"Matrici sintetiche scritte in {out}")
