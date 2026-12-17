# =============================================================================
# functions.R — Stima di un modello e salvataggio degli output
# =============================================================================

load_net <- function() {
  net <- readRDS(file.path(DERIVED_DIR, "net_attr.rds"))
  net
}

# Livelli del b2factor per i modelli .2 (tipi di entità): tutti tranne il riferimento
levels_type_target <- function(net, baseline = "rel_npos") {
  lv <- sort(unique(na.omit(get.vertex.attribute(net, "type_target"))))
  setdiff(lv, baseline)
}

fit_and_save <- function(name, formula, control = ctrl_tesi()) {
  t0  <- Sys.time()
  fit <- ergm(formula, control = control)
  cat(sprintf("%s completato in %.1f minuti\n", name,
              as.numeric(Sys.time() - t0, units = "mins")))

  # ATTENZIONE: l'oggetto stimato contiene la rete completa con gli attributi
  # (microdati). Il file resta nella cartella output/, esclusa dal repository.
  saveRDS(fit, file.path(OUT_DIR, paste0(name, ".rds")))

  pdf(file.path(OUT_DIR, paste0("mcmc_diagnostics_", name, ".pdf")), width = 14, height = 10)
  mcmc.diagnostics(fit)
  dev.off()

  sink(file.path(OUT_DIR, paste0("summary_", name, ".txt")))
  cat("===", name, "— Summary ===\n\n")
  print(summary(fit))     # include gli errori standard comprensivi dell'errore MC
  cat("\nVersione ergm:", format(fit$ergm_version), "\n")
  cat("Iterazioni MCMLE:", fit$iterations, "\n")
  sink()

  gof_fit <- gof(fit, GOF = ~ model, control = control.gof.ergm(nsim = 1000))
  sink(file.path(OUT_DIR, paste0("gof_", name, ".txt")))
  cat("=== GOF —", name, "===\n\n")
  print(gof_fit)
  sink()

  png(file.path(OUT_DIR, paste0("gof_", name, ".png")), width = 1200, height = 900)
  par(mar = c(4, 4, 2, 1)); plot(gof_fit)
  dev.off()

  invisible(fit)
}
