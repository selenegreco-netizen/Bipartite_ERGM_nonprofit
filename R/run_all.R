# =============================================================================
# run_all.R — Esegue l'intera procedura nell'ordine
# Ogni modello sulla rete completa richiede da decine di minuti ad alcune ore.
# =============================================================================
for (s in c("R/01_build_network.R", "R/02_assign_attributes.R",
            "R/10_A1_ENDO_FIELD.R", "R/11_B1_EXO_FIELD.R", "R/12_C1_CONTROL_FIELD.R",
            "R/20_A2_ENDO_TARGET.R", "R/22_C2_CONTROL_TARGET.R")) {
  message("\n>>> ", s)
  source(s, local = new.env())
}
