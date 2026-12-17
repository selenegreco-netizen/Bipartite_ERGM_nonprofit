#!/usr/bin/env python3
"""
03_recode_attributes.py — Ricodifica degli attributi delle organizzazioni e
creazione delle variabili 0/1.

Input : matrix_attributes_alfa.xlsx — colonne id, region, legal_form,
        activity_area, activity_target_orientation, mission_right_promo_prot,
        mission_support_vulnerabilities, mission_common_goods, paid_workers,
        volunteers (codici ISTAT: vedi data/README_data.md)
Output: matrix_attr_5_with_dummy.xlsx (file letto da R/02_assign_attributes.R)

Uso:
    python 03_recode_attributes.py [-i matrix_attributes_alfa.xlsx] [-o matrix_attr_5_with_dummy.xlsx]
"""
import argparse
from typing import Any, Optional

import pandas as pd

from common import check_codes, die, norm_text, require_columns

# --- 1. Codici ISTAT ----------------------------------------------------------
LEGAL_FORM = {1: "association", 2: "cooperative", 3: "fundation", 4: "other"}

ACTIVITY_AREA = {   # codice ISTAT del settore di attività prevalente -> categoria dei modelli
    1: "art_culture_sport_recreation",        # attività culturali e artistiche
    2: "art_culture_sport_recreation",        # attività sportive
    3: "art_culture_sport_recreation",        # attività ricreative e di socializzazione
    4: "education_and_research",
    5: "socio_economic_activity",             # sanità
    6: "socio_economic_activity",             # assistenza sociale e protezione civile
    7: "environment",
    8: "socio_economic_activity",             # sviluppo economico e coesione sociale
    9: "politics_advocacy",                   # tutela dei diritti e attività politica
    10: "philanthropy_and_volunteering_promotion",
    11: "cooperation_and_international_solidarity",
    12: "religion",
    13: "politics_advocacy",                  # relazioni sindacali e rappresentanza di interessi
    14: "other",
}

TARGET_ORIENTATION = {   # Orientamento_INP
    1: "social_service_orientation",          # soltanto persone con specifici disagi
    2: "social_service_orientation",          # prevalentemente persone con specifici disagi
    3: "both",                                # sia persone con disagi sia altri (rif.)
    4: "general_collectivity_orientation",    # collettività in generale
}

MISSION_YN = {1: True, 2: False}             # 1 = sì, 2 = no
MISSION_MAP = {  # (diritti umani, sostegno vulnerabilità, beni comuni)
    (True, False, False): "hr",
    (False, True, False): "sv",
    (False, False, True): "cg",
    (True, True, False): "hr_sv",
    (True, False, True): "hr_cg",
    (False, True, True): "sv_cg",
    (True, True, True): "hr_sv_cg",
    (False, False, False): "none",
}

REGION_TO_AREA = {
    "Piemonte": "nord_ovest", "Valle d'Aosta": "nord_ovest", "Valle d’Aosta": "nord_ovest",
    "Lombardia": "nord_ovest", "Liguria": "nord_ovest",
    "Provincie Autonome di Trento e Bolzano": "nord_est",
    "Province Autonome di Trento e Bolzano": "nord_est",
    "Provincia Autonoma di Bolzano": "nord_est", "Provincia Autonoma di Trento": "nord_est",
    "Veneto": "nord_est", "Friuli-Venezia Giulia": "nord_est", "Emilia-Romagna": "nord_est",
    "Toscana": "centro", "Umbria": "centro", "Marche": "centro", "Lazio": "centro",
    "Abruzzo": "sud", "Molise": "sud", "Campania": "sud", "Puglia": "sud",
    "Basilicata": "sud", "Calabria": "sud",
    "Sicilia": "isole", "Sardegna": "isole",
}

# Categorie attese per le variabili 0/1 (nomi letti dagli script R)
DUMMY_LEVELS = {
    "geogr_area": ["centro", "isole", "nord_est", "nord_ovest", "sud"],
    "activity_target_orientation_ric": ["both", "general_collectivity_orientation",
                                        "social_service_orientation"],
    "legal_form": ["association", "cooperative", "fundation", "other"],
    "mission": ["cg", "hr", "hr_cg", "hr_sv", "hr_sv_cg", "none", "sv", "sv_cg"],
    "activity_area_ric": sorted(set(ACTIVITY_AREA.values())),
}


def size_class(x: Any, col: str, labels) -> Optional[str]:
    """Classi sui conteggi: fino a 10 (compreso 0), da 11 a 50, 51 e oltre."""
    if pd.isna(x):
        return None
    v = float(x)
    if v < 0:
        die(f"Valore negativo in '{col}': {v}")
    if v <= 10:
        return labels[0]
    if v <= 50:
        return labels[1]
    return labels[2]


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("-i", "--input", default="matrix_attributes_alfa.xlsx")
    ap.add_argument("-o", "--output", default="matrix_attr_5_with_dummy.xlsx")
    args = ap.parse_args()

    df = pd.read_excel(args.input)
    require_columns(df, ["id", "region", "legal_form", "activity_area",
                         "activity_target_orientation", "mission_right_promo_prot",
                         "mission_support_vulnerabilities", "mission_common_goods",
                         "paid_workers", "volunteers"])

    # Ripartizione geografica
    regions = df["region"].map(norm_text)
    unknown = sorted(set(regions.dropna()) - set(REGION_TO_AREA))
    if unknown:
        die(f"Regioni non previste: {unknown}")
    df["geogr_area"] = regions.map(REGION_TO_AREA)

    # Variabili codificate
    for col, mapping in [("legal_form", LEGAL_FORM), ("activity_area", ACTIVITY_AREA),
                         ("activity_target_orientation", TARGET_ORIENTATION)]:
        check_codes(df[col], mapping.keys(), col)
    df["legal_form"] = pd.to_numeric(df["legal_form"]).map(LEGAL_FORM)
    df["activity_area_ric"] = pd.to_numeric(df["activity_area"]).map(ACTIVITY_AREA)
    df["activity_target_orientation_ric"] = (
        pd.to_numeric(df["activity_target_orientation"]).map(TARGET_ORIENTATION))

    # Dimensione organizzativa e volontari
    for col in ["paid_workers", "volunteers"]:
        bad = df[col].notna() & pd.to_numeric(df[col], errors="coerce").isna()
        if bad.any():
            die(f"Valori non numerici in '{col}'")
    df["org_pw_size"] = pd.to_numeric(df["paid_workers"]).apply(
        size_class, args=("paid_workers", ("small", "medium", "large")))
    df["vol_activation_size"] = pd.to_numeric(df["volunteers"]).apply(
        size_class, args=("volunteers", ("low_vol_activation", "significant_vol_activation",
                                         "high_vol_activation")))

    # Missione (item a risposta multipla)
    mcols = ["mission_right_promo_prot", "mission_support_vulnerabilities", "mission_common_goods"]
    for c in mcols:
        check_codes(df[c], MISSION_YN.keys(), c)
    flags = df[mcols].apply(lambda s: pd.to_numeric(s).map(MISSION_YN))

    def mission_code(row) -> Optional[str]:
        vals = tuple(row)
        if all(pd.isna(v) for v in vals):
            return None
        if any(pd.isna(v) for v in vals):
            die(f"Valori di missione incompleti per id={df.loc[row.name, 'id']}")
        return MISSION_MAP[tuple(bool(v) for v in vals)]

    df["mission"] = flags.apply(mission_code, axis=1)

    # Variabili 0/1 (come ric_5_dummies.py), con tutte le categorie attese
    for col, levels in DUMMY_LEVELS.items():
        extra = sorted(set(df[col].dropna()) - set(levels))
        if extra:
            die(f"Categorie non previste in '{col}': {extra}")
        for lv in levels:
            df[f"{col}_{lv}"] = (df[col] == lv).astype(int)

    df = df.rename(columns={"id": "Source"})
    df.to_excel(args.output, index=False)
    print(f"Salvato: {args.output} ({len(df)} righe, {len(df.columns)} colonne)")


if __name__ == "__main__":
    main()
