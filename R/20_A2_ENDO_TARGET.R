# =============================================================================
# Modello A.2 (tesi: Tab. A2.2) — solo termini strutturali
# b2factor sui 14 tipi di entità (rif. = rel_npos, altre istituzioni nonprofit)
# =============================================================================

source("R/00_setup.R")
source("R/functions.R")
net <- load_net()
levels_to_estimate <- levels_type_target(net)   # usato solo nei modelli .2

f_A2 <- net ~ edges +
    gwb1degree(0.5, fixed = TRUE) +
    b2factor("type_target", levels = levels_to_estimate) +
    gwb2dsp(decay = 5, fixed = TRUE)

fit_and_save("A2_ENDO_TARGET", f_A2)
