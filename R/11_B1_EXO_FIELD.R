# =============================================================================
# Modello B (tesi: Modello B, Tab. 5) — termini strutturali + attributi
# b2factor sulle 7 sfere istituzionali (rif. = thirdsector, nonprofit)
# =============================================================================

source("R/00_setup.R")
source("R/functions.R")
net <- load_net()
levels_to_estimate <- levels_type_target(net)   # usato solo nei modelli .2

f_B1 <- net ~ edges +
    gwb1degree(0.5, fixed = TRUE) +
    b2factor("field_target",
             levels = c("pubadminservices", "ecofinancialcomm", "eduresearch",
                        "religion", "organizedcivilsociety", "media")) +
    gwb2dsp(decay = 5, fixed = TRUE) +
    b1factor("org_pw_size", levels = c("medium", "large")) +
    b1factor("vol_activation_size",
             levels = c("significant_vol_activation", "high_vol_activation")) +
    b1factor("activity_target_orientation_ric",
             levels = c("social_service_orientation", "general_collectivity_orientation")) +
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

fit_and_save("B1_EXO_FIELD", f_B1)
