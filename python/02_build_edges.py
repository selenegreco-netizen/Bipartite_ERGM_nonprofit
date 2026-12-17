#!/usr/bin/env python3
"""
02_build_edges.py — Liste dei legami a partire dalla matrice delle relazioni.

Input : matr_rel_2021.xlsx — una riga per organizzazione: colonna 'id' e 19 colonne
        rel_* (0/1), una per tipo di destinatario delle «relazioni significative»
        (corrispondenze con le variabili ISTAT in data/README_data.md).
Output: edge_overall.xlsx           legami verso tutti i 19 tipi di destinatario
        edge_overall_filtered.xlsx  legami verso i soli 14 tipi di entità collettive
                                    (file usato nella tesi)

Versione rivista di edge_builder.py. Differenze: costruzione vettoriale (stesso
risultato, stesso ordine delle righe); aggiunta del filtraggio sulle entità
collettive, che nella procedura originale era un passaggio separato.

Uso:
    python 02_build_edges.py matr_rel_2021.xlsx
"""
import argparse

import pandas as pd

INDIVIDUAL = ["rel_beneficiaries", "rel_donors", "rel_associates",
              "rel_paidworkers", "rel_volunteers"]
COLLECTIVE = ["rel_publicentities", "rel_reglocadm", "rel_localhealthauth",
              "rel_eduresinst", "rel_civilfund", "rel_bankingfund", "rel_IIlevorg",
              "rel_politicalpartiesunions", "rel_religiousentities",
              "rel_socialnetmovements", "rel_media", "rel_creditinst",
              "rel_npos", "rel_privatesec"]
RELATIONS_OVERALL = INDIVIDUAL + COLLECTIVE   # stesso ordine dell'originale


def edge_list(df: pd.DataFrame, cols) -> pd.DataFrame:
    """Una riga per ogni cella pari a 1: (Source = id, Target = nome della colonna)."""
    cols = [c for c in cols if c in df.columns]
    long = df[["id"] + cols].melt(id_vars="id", var_name="Target", value_name="v",
                                  ignore_index=False)
    long["_row"] = long.index
    long["_col"] = long["Target"].map({c: i for i, c in enumerate(cols)})
    long = long[pd.to_numeric(long["v"], errors="coerce") == 1]
    long = long.sort_values(["_row", "_col"])   # ordine identico al ciclo riga per riga
    return long[["id", "Target"]].rename(columns={"id": "Source"}).reset_index(drop=True)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("input", nargs="?", default="matr_rel_2021.xlsx")
    args = ap.parse_args()

    df = pd.read_excel(args.input)
    missing = [c for c in ["id"] + RELATIONS_OVERALL if c not in df.columns]
    if missing:
        raise SystemExit(f"ERRORE: mancano le colonne {missing}")

    overall = edge_list(df, RELATIONS_OVERALL)
    overall.to_excel("edge_overall.xlsx", index=False)
    print(f"edge_overall.xlsx: {len(overall)} legami, {overall['Source'].nunique()} organizzazioni")

    filtered = overall[overall["Target"].isin(COLLECTIVE)].reset_index(drop=True)
    filtered.to_excel("edge_overall_filtered.xlsx", index=False)
    print(f"edge_overall_filtered.xlsx: {len(filtered)} legami, "
          f"{filtered['Source'].nunique()} organizzazioni "
          f"(nella tesi: 108.098 legami, 37.982 organizzazioni)")



if __name__ == "__main__":
    main()
