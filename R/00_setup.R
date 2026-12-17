# =============================================================================
# 00_setup.R — Pacchetti, percorsi, seme e impostazioni di stima comuni
# Da eseguire con la cartella del progetto come directory di lavoro
# (aprendo il file .Rproj in RStudio, la directory è già impostata).
# =============================================================================

suppressPackageStartupMessages({
  library(ergm)            # stima: versione usata nella tesi 4.10.1
  library(network)
  library(statnet.common)
  library(readxl)
  library(dplyr)
})

# --- Percorsi --------------------------------------------------------------
# Cartella con i tre file di input (non distribuiti: vedi data/README_data.md).
# Per provare il codice sui dati sintetici:  Sys.setenv(NPO_DATA_DIR = "synthetic/data")
DATA_DIR    <- Sys.getenv("NPO_DATA_DIR", unset = "data")
DERIVED_DIR <- file.path(DATA_DIR, "derived")   # rete costruita (contiene microdati)
OUT_DIR     <- Sys.getenv("NPO_OUT_DIR", unset = "output")
dir.create(DERIVED_DIR, showWarnings = FALSE, recursive = TRUE)
dir.create(OUT_DIR,     showWarnings = FALSE, recursive = TRUE)

# --- Seme ------------------------------------------------------------------
# Nella tesi il seme è stato fissato all'inizio della sessione con set.seed(123).
# La simulazione MCMC è eseguita in parallelo (cluster PSOCK): i processi paralleli
# non ereditano questo seme, e nelle stime della tesi control.ergm(seed = ...) non
# era impostato. Le stime sono quindi riproducibili a meno della variabilità Monte Carlo.
# Per repliche esattamente riproducibili, impostare SEED_ERGM su un intero.
set.seed(123)
SEED_ERGM <- NULL

# --- Impostazioni di stima (identiche a quelle della tesi) ------------------
# I valori di burnin, samplesize e interval sono valori di partenza: ergm 4
# li adatta durante la stima in funzione di una dimensione campionaria effettiva
# obiettivo (MCMLE.effectiveSize = 64, impostazione predefinita).
N_CORES <- as.integer(Sys.getenv("NPO_CORES", unset = "6"))

ctrl_tesi <- function() {
  control.ergm(
    parallel        = N_CORES,
    parallel.type   = "PSOCK",   # unica opzione disponibile su Windows
    MCMC.burnin     = 50000,
    MCMC.samplesize = 50000,
    MCMC.interval   = 1000,
    MCMLE.maxit     = 50,
    seed            = SEED_ERGM
  )
}

# Solo per verificare che il codice giri sui dati sintetici (NPO_TEST=1):
# impostazioni leggere, NON usate nella tesi.
if (Sys.getenv("NPO_TEST") == "1") {
  ctrl_tesi <- function() {
    control.ergm(parallel = 0, MCMC.burnin = 2000, MCMC.samplesize = 2000,
                 MCMC.interval = 100, MCMLE.maxit = 5, seed = 1)
  }
  message("NPO_TEST=1: impostazioni MCMC ridotte (solo test, non per la stima).")
}
