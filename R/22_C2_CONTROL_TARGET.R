# =============================================================================
# Modello C.2 (tesi: Tab. A2.2 e A2.3) — come C.1, con b2factor sui 14 tipi di
# entità (rif. = rel_npos, altre istituzioni nonprofit)
# =============================================================================

source("R/00_setup.R")
source("R/functions.R")
net <- load_net()
levels_to_estimate <- levels_type_target(net)   # usato solo nei modelli .2

f_C2 <- net ~ edges +
    gwb1degree(0.5, fixed = TRUE) +
    b2factor("type_target", levels = levels_to_estimate) +
    gwb2dsp(decay = 5, fixed = TRUE) +
    b1factor("org_pw_size", levels = c("medium", "large")) +
    b1factor("vol_activation_size",
             levels = c("significant_vol_activation", "high_vol_activation")) +
    b1factor("geogr_area_centro",   levels = "1") +
    b1factor("geogr_area_isole",    levels = "1") +
    b1factor("geogr_area_nord_est", levels = "1") +
    b1factor("geogr_area_sud",      levels = "1") +
    b1factor("activity_target_orientation_ric_general_collectivity_orientation", levels = "1") +
    b1factor("activity_target_orientation_ric_social_service_orientation",       levels = "1") +
    b1factor("legal_form_association", levels = "1") +
    b1factor("legal_form_cooperative", levels = "1") +
    b1factor("legal_form_fundation",   levels = "1") +
    b1factor("mission_cg",       levels = "1") +
    b1factor("mission_hr",       levels = "1") +
    b1factor("mission_hr_cg",    levels = "1") +
    b1factor("mission_hr_sv",    levels = "1") +
    b1factor("mission_hr_sv_cg", levels = "1") +
    b1factor("mission_sv",       levels = "1") +
    b1factor("mission_sv_cg",    levels = "1") +
    b1factor("activity_area_ric_art_culture_sport_recreation",              levels = "1") +
    b1factor("activity_area_ric_cooperation_and_international_solidarity",  levels = "1") +
    b1factor("activity_area_ric_education_and_research",                    levels = "1") +
    b1factor("activity_area_ric_environment",                               levels = "1") +
    b1factor("activity_area_ric_philanthropy_and_volunteering_promotion",   levels = "1") +
    b1factor("activity_area_ric_politics_advocacy",                         levels = "1") +
    b1factor("activity_area_ric_religion",                                  levels = "1") +
    b1factor("activity_area_ric_socio_economic_activity",                   levels = "1")

fit_and_save("C2_CONTROL_TARGET", f_C2)
