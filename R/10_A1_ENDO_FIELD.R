# =============================================================================
# Modello A.1 (tesi: Modello A, Tab. 5 e A2.1) — solo termini strutturali
# b2factor sulle 7 sfere istituzionali (rif. = thirdsector, nonprofit)
# =============================================================================

source("R/00_setup.R")
source("R/functions.R")
net <- load_net()
levels_to_estimate <- levels_type_target(net)   # usato solo nei modelli .2

f_A1 <- net ~ edges +
    gwb1degree(0.5, fixed = TRUE) +
    b2factor("field_target",
             levels = c("pubadminservices", "ecofinancialcomm", "eduresearch",
                        "religion", "organizedcivilsociety", "media")) +
    gwb2dsp(decay = 5, fixed = TRUE)

fit_and_save("A1_ENDO_FIELD", f_A1)
