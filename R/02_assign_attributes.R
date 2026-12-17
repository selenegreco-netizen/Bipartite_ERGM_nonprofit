# =============================================================================
# 02_assign_attributes.R — Attributi dei nodi
# Input : DERIVED_DIR/network.rds
#         DATA_DIR/matrix_attr_5_with_dummy.xlsx    (attributi delle organizzazioni)
#         DATA_DIR/nodelist_targets_filtered.xlsx   (attributi dei tipi di entità)
# Output: DERIVED_DIR/net_attr.rds
# Le categorie di riferimento indicate nei commenti sono quelle dei modelli.
# =============================================================================

source("R/00_setup.R")
net <- readRDS(file.path(DERIVED_DIR, "network.rds"))
n1  <- get.network.attribute(net, "bipartite")
n   <- network.size(net)
sources_net <- network.vertex.names(net)[1:n1]
targets_net <- network.vertex.names(net)[(n1 + 1):n]

# --- Modo 1: organizzazioni --------------------------------------------------
attr_mode1 <- c(
  # Ripartizione geografica (rif. = nord_ovest) — solo Modello C
  "geogr_area_centro", "geogr_area_isole", "geogr_area_nord_est",
  "geogr_area_nord_ovest", "geogr_area_sud",
  # Orientamento dell'utenza: both (rif.) / general_collectivity_orientation /
  # social_service_orientation
  "activity_target_orientation_ric",
  # Forma giuridica (rif. = other) — solo Modello C
  "legal_form_association", "legal_form_cooperative", "legal_form_fundation",
  "legal_form_other",
  # Missione: cg = beni comuni, hr = diritti umani, sv = sostegno alle
  # vulnerabilità e loro combinazioni (rif. = none)
  "mission_cg", "mission_hr", "mission_hr_cg", "mission_hr_sv", "mission_hr_sv_cg",
  "mission_none", "mission_sv", "mission_sv_cg",
  # Area di attività ICNPO ricodificata (rif. = other)
  "activity_area_ric_art_culture_sport_recreation",
  "activity_area_ric_cooperation_and_international_solidarity",
  "activity_area_ric_education_and_research",
  "activity_area_ric_environment",
  "activity_area_ric_other",
  "activity_area_ric_philanthropy_and_volunteering_promotion",
  "activity_area_ric_politics_advocacy",
  "activity_area_ric_religion",
  "activity_area_ric_socio_economic_activity",
  # Dimensione (dipendenti): small (rif.) / medium / large
  "org_pw_size",
  # Volontari: low_vol_activation (rif.) / significant_vol_activation / high_vol_activation
  "vol_activation_size"
)

nodes1 <- read_excel(file.path(DATA_DIR, "matrix_attr_5_with_dummy.xlsx")) %>%
  filter(Source %in% sources_net)

missing_sources <- setdiff(sources_net, nodes1$Source)
if (length(missing_sources) > 0)
  stop("Organizzazioni presenti nella rete ma non nella lista degli attributi: ",
       length(missing_sources))

assign_mode1 <- function(net, varname) {
  vals <- setNames(as.character(nodes1[[varname]]), as.character(nodes1$Source))
  vec  <- unname(vals[as.character(sources_net)])
  if (any(is.na(vec))) stop("Valori mancanti per ", varname)
  full <- rep(NA_character_, n)
  full[1:n1] <- vec
  set.vertex.attribute(net, varname, full)
  net
}
for (v in attr_mode1) net <- assign_mode1(net, v)

# Variabili 0/1 dell'orientamento dell'utenza, usate nel Modello C.
# Derivate dal fattore activity_target_orientation_ric (codifica equivalente).
orient <- get.vertex.attribute(net, "activity_target_orientation_ric")
for (lv in c("both", "general_collectivity_orientation", "social_service_orientation")) {
  d <- ifelse(is.na(orient), NA_character_, ifelse(orient == lv, "1", "0"))
  set.vertex.attribute(net, paste0("activity_target_orientation_ric_", lv), d)
}

# --- Modo 2: tipi di entità --------------------------------------------------
# kind_target  : collective_entities
# field_target : sfera istituzionale (rif. = thirdsector) — livelli del b2factor
#                nei modelli .1
attr_mode2 <- c("kind_target", "field_target")

nodes2 <- read_excel(file.path(DATA_DIR, "nodelist_targets_filtered.xlsx")) %>%
  filter(Source %in% targets_net)

missing_targets <- setdiff(targets_net, nodes2$Source)
if (length(missing_targets) > 0)
  stop("Tipi di entità presenti nella rete ma non nella lista: ",
       paste(missing_targets, collapse = ", "))

for (v in attr_mode2) {
  vals <- setNames(as.character(nodes2[[v]]), as.character(nodes2$Source))
  full <- rep(NA_character_, n)
  full[(n1 + 1):n] <- unname(vals[as.character(targets_net)])
  set.vertex.attribute(net, v, full)
}

# --- Controlli: distribuzioni da confrontare con le Tabelle A1.3-A1.7 ---------
for (v in c("org_pw_size", "vol_activation_size", "activity_target_orientation_ric")) {
  cat("\n---", v, "---\n"); print(table(get.vertex.attribute(net, v)[1:n1], useNA = "ifany"))
}
cat("\n--- field_target (modo 2) ---\n")
print(table(get.vertex.attribute(net, "field_target")[(n1 + 1):n], useNA = "ifany"))

saveRDS(net, file.path(DERIVED_DIR, "net_attr.rds"))
