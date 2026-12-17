"""Funzioni di controllo comuni agli script di preparazione (dalla versione originale)."""
import sys
from typing import Any, Optional

import pandas as pd


def die(msg: str, code: int = 1) -> None:
    print(f"ERRORE: {msg}", file=sys.stderr)
    sys.exit(code)


def require_columns(df: pd.DataFrame, cols) -> None:
    missing = [c for c in cols if c not in df.columns]
    if missing:
        die(f"Mancano le colonne richieste: {missing}")


def norm_text(x: Any) -> Optional[str]:
    if pd.isna(x):
        return None
    s = str(x).strip()
    return s if s != "" else None


def check_codes(series: pd.Series, allowed, colname: str) -> None:
    """Interrompe se la colonna contiene codici non previsti (i valori mancanti sono ammessi)."""
    found = set(pd.to_numeric(series, errors="coerce").dropna().astype(int).unique())
    bad_text = series.notna() & pd.to_numeric(series, errors="coerce").isna()
    if bad_text.any():
        die(f"Valori non numerici in '{colname}': {series[bad_text].astype(str).unique().tolist()}")
    unexpected = sorted(found - set(allowed))
    if unexpected:
        die(f"Codici non previsti in '{colname}': {unexpected}. Attesi: {sorted(allowed)}")
