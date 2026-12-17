# =============================================================================
# make_synthetic_data.R — Dati SINTETICI con la stessa struttura dei file di input
# Servono solo a verificare che il codice giri. Non contengono alcun dato ISTAT:
# valori e legami sono generati casualmente e i risultati non hanno alcun significato.
# Uso (dalla cartella del progetto):
#   source("synthetic/make_synthetic_data.R")
#   Sys.setenv(NPO_DATA_DIR = "synthetic/data", NPO_OUT_DIR = "synthetic/output", NPO_TEST = "1")
#   source("R/run_all.R")
# Richiede il pacchetto writexl.
# =============================================================================

set.seed(2026)
out <- "synthetic/data"
dir.create(out, showWarnings = FALSE, recursive = TRUE)
N <- 600

# Tipi di entità e sfere (come nella tesi, Tabella 4)
targets <- data.frame(
  Source = c("rel_localhealthauth", "rel_reglocadm", "rel_publicentities",
             "rel_creditinst", "rel_bankingfund", "rel_civilfund", "rel_privatesec",
             "rel_eduresinst", "rel_religiousentities", "rel_media",
             "rel_politicalpartiesunions", "rel_socialnetmovements",
             "rel_npos", "rel_IIlevorg"),
  field_target = c(rep("pubadminservices", 3), rep("ecofinancialcomm", 4),
                   "eduresearch", "religion", "media",
                   rep("organizedcivilsociety", 2), rep("thirdsector", 2)),
  kind_target = "collective_entities",
  stringsAsFactors = FALSE
)

ids  <- sprintf("NPO%05d", 1:N)
pick <- function(levels, prob) sample(levels, N, replace = TRUE, prob = prob)
dummies <- function(x, levels, prefix) {
  as.data.frame(setNames(lapply(levels, function(l) as.character(as.integer(x == l))),
                         paste0(prefix, levels)), stringsAsFactors = FALSE)
}

geo     <- pick(c("centro", "isole", "nord_est", "nord_ovest", "sud"), c(.23, .08, .25, .29, .15))
legal   <- pick(c("association", "cooperative", "fundation", "other"), c(.63, .11, .09, .17))
mission <- pick(c("cg", "hr", "hr_cg", "hr_sv", "hr_sv_cg", "none", "sv", "sv_cg"),
                c(.07, .06, .02, .16, .14, .27, .24, .04))
area    <- pick(c("art_culture_sport_recreation", "cooperation_and_international_solidarity",
                  "education_and_research", "environment", "other",
                  "philanthropy_and_volunteering_promotion", "politics_advocacy",
                  "religion", "socio_economic_activity"),
                c(.31, .02, .10, .03, .02, .03, .12, .10, .27))

attrs <- data.frame(
  Source = ids,
  dummies(geo, c("centro", "isole", "nord_est", "nord_ovest", "sud"), "geogr_area_"),
  activity_target_orientation_ric = pick(c("both", "general_collectivity_orientation",
                                           "social_service_orientation"), c(.13, .75, .12)),
  dummies(legal, c("association", "cooperative", "fundation", "other"), "legal_form_"),
  dummies(mission, c("cg", "hr", "hr_cg", "hr_sv", "hr_sv_cg", "none", "sv", "sv_cg"), "mission_"),
  dummies(area, c("art_culture_sport_recreation", "cooperation_and_international_solidarity",
                  "education_and_research", "environment", "other",
                  "philanthropy_and_volunteering_promotion", "politics_advocacy",
                  "religion", "socio_economic_activity"), "activity_area_ric_"),
  org_pw_size = pick(c("small", "medium", "large"), c(.82, .11, .07)),
  vol_activation_size = pick(c("low_vol_activation", "significant_vol_activation",
                               "high_vol_activation"), c(.66, .26, .08)),
  stringsAsFactors = FALSE
)

# Legami casuali: ogni organizzazione ha almeno un legame
edges <- do.call(rbind, lapply(ids, function(i) {
  k <- sample(1:6, 1, prob = c(.35, .25, .15, .1, .1, .05))
  data.frame(Source = i, Target = sample(targets$Source, k), stringsAsFactors = FALSE)
}))

writexl::write_xlsx(edges,   file.path(out, "edge_overall_filtered.xlsx"))
writexl::write_xlsx(attrs,   file.path(out, "matrix_attr_5_with_dummy.xlsx"))
writexl::write_xlsx(targets, file.path(out, "nodelist_targets_filtered.xlsx"))
cat("Dati sintetici scritti in", out, "\n")
