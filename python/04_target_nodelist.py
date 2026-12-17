#!/usr/bin/env python3
"""
04_target_nodelist.py — Attributi dei 14 tipi di entità collettive

Output: nodelist_targets_filtered.xlsx (letto da R/02_assign_attributes.R)
"""
import pandas as pd

TARGETS = [
    # codice,                       sfera (field_target),    variabile ISTAT (etichetta)
    ("rel_publicentities",         "pubadminservices",      "Ministeri, enti, agenzie dello Stato"),
    ("rel_reglocadm",              "pubadminservices",      "Regioni e enti pubblici locali"),
    ("rel_localhealthauth",        "pubadminservices",      "Aziende sanitarie locali, ospedaliere o di servizi pubblici alla persona"),
    ("rel_eduresinst",             "eduresearch",           "Scuole, università, enti di ricerca"),
    ("rel_civilfund",              "ecofinancialcomm",      "Fondazioni di diritto civile"),
    ("rel_bankingfund",            "ecofinancialcomm",      "Fondazioni ex bancarie"),
    ("rel_IIlevorg",               "thirdsector",           "Organizzazioni di secondo livello"),
    ("rel_politicalpartiesunions", "organizedcivilsociety", "Partiti politici, sindacati, associazioni di categoria"),
    ("rel_religiousentities",      "religion",              "Enti religiosi"),
    ("rel_socialnetmovements",     "organizedcivilsociety", "Reti, movimenti sociali, gruppi di interesse generale"),
    ("rel_media",                  "media",                 "Organi di stampa, emittenti radiotelevisive"),
    ("rel_creditinst",             "ecofinancialcomm",      "Istituti di credito"),
    ("rel_npos",                   "thirdsector",           "Altre istituzioni non profit"),
    ("rel_privatesec",             "ecofinancialcomm",      "Altre imprese private"),
]

df = pd.DataFrame(TARGETS, columns=["Source", "field_target", "istat_label"])
df["kind_target"] = "collective_entities"
df.to_excel("nodelist_targets_filtered.xlsx", index=False)
print(f"Salvato: nodelist_targets_filtered.xlsx ({len(df)} tipi di entità)")
