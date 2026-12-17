#!/usr/bin/env python3
"""
01_add_region_names.py — Aggiunge il nome della regione e il codice NUTS-2
a partire dal codice regione ISTAT.

Versione unificata degli script originali script_ric2021.py, script_ric2021.1.py
e script_ric2021.2.py, che applicavano la stessa operazione ai tre file
dati_2021*.xlsx. Correzioni rispetto all'originale: codici NUTS-2 delle province
autonome (ITH1, ITH2 anziché ITH10, ITH20).

Uso:
    python 01_add_region_names.py dati_2021.xlsx dati_2021_ric.xlsx
    python 01_add_region_names.py dati_2021.1.xlsx dati_2021.1_ric.xlsx
    python 01_add_region_names.py dati_2021.2.xlsx dati_2021.2_ric.xlsx
"""
import sys

import pandas as pd

REGIONE_INFO = {
    "01": ("Piemonte", "ITC1"),
    "02": ("Valle d'Aosta", "ITC2"),
    "03": ("Lombardia", "ITC4"),
    "05": ("Veneto", "ITH3"),
    "06": ("Friuli-Venezia Giulia", "ITH4"),
    "07": ("Liguria", "ITC3"),
    "08": ("Emilia-Romagna", "ITH5"),
    "09": ("Toscana", "ITI1"),
    "10": ("Umbria", "ITI2"),
    "11": ("Marche", "ITI3"),
    "12": ("Lazio", "ITI4"),
    "13": ("Abruzzo", "ITF1"),
    "14": ("Molise", "ITF2"),
    "15": ("Campania", "ITF3"),
    "16": ("Puglia", "ITF4"),
    "17": ("Basilicata", "ITF5"),
    "18": ("Calabria", "ITF6"),
    "19": ("Sicilia", "ITG1"),
    "20": ("Sardegna", "ITG2"),
    "21": ("Provincia Autonoma di Bolzano", "ITH1"),
    "22": ("Provincia Autonoma di Trento", "ITH2"),
}


def main(input_file: str, output_file: str) -> None:
    df = pd.read_excel(input_file)
    if "Codice regione" not in df.columns:
        sys.exit("ERRORE: manca la colonna 'Codice regione'")
    codes = df["Codice regione"].apply(lambda x: str(x).split(".")[0].zfill(2))
    unknown = sorted(set(codes) - set(REGIONE_INFO))
    if unknown:
        sys.exit(f"ERRORE: codici regione non previsti: {unknown}")
    df["Codice regione"] = codes
    df["Region name"] = codes.map(lambda x: REGIONE_INFO[x][0])
    df["NUTS2"] = codes.map(lambda x: REGIONE_INFO[x][1])
    df.to_excel(output_file, index=False)
    print(f"Salvato: {output_file} ({len(df)} righe)")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
