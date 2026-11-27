#-------------------------------------------------------------------
# 02_prepare_background.R
# Data preparation, part 1: the background variables (age, sex,
# wealth, school, language, water, toilet, assets ...) for every
# survey, under one name.
#
# What it reads: the "variables" sheet of the crosswalk. Each row is
# one variable: its new name, the file it is in and its MICS name.
#   file = fs  the selected child's own questionnaire
#   file = hh  the household (joined on HH1 + HH2)
#   file = hl  the child's own line in the household list (joined on
#              HH1 + HH2 + LN, because LN in fs.sav is HL1 in hl.sav)
#
# value_labels = "survey" means the codes differ by country (region,
# language, education, ...). They are stored as
# survey_code * 10000 + the original code, with that survey's own
# value label. The level_map sheet then builds a harmonised copy
# named with "_h" (mother_edu_h, lang_home_h, water_h, ...) and this
# script places it in the next column.
#
# What it writes: data/final/background.rds, one row per child.
#
# To add a variable for every survey, add one row to the sheet. If a
# survey uses another name, write it in "exceptions", for example
# SLE_2017=FL29 or TCD_2019=FL9B>FL9A. "A|B" means yes if either is
# yes. "none" means the survey did not collect it.
#-------------------------------------------------------------------

source(here::here("scripts", "00_setup.R"))

if (!"survey_code" %in% names(surveys)) stop("The surveys sheet needs a survey_code column")

# The MICS name to use for one variable in one survey: the exception
# for that survey if there is one, otherwise the usual name.
name_in_survey <- function(mics_name, exceptions, survey) {
  if (!is.na(exceptions)) {
    for (exception in str_split(exceptions, ";\\s*")[[1]]) {
      parts <- str_split_fixed(exception, "=", 2)
      if (parts[1] == survey) return(parts[2])
    }
  }
  mics_name
}

# Value labels of every column named in "A>B" or "A|B".
spss_labels <- function(data, name) {
  if (is.na(name) || !nzchar(name) || identical(name, "none")) {
    return(tibble(code = numeric(), label = character()))
  }
  parts <- unlist(str_split(unlist(str_split(name, "\\|")), ">"))
  out <- map_dfr(parts, function(part) {
    column <- match(tolower(part), tolower(names(data)))
    if (is.na(column)) return(tibble())
    labs <- attr(data[[column]], "labels", exact = TRUE)
    if (is.null(labs)) return(tibble())
    tibble(code = unname(as.numeric(labs)), label = names(labs))
  })
  if (!nrow(out)) return(tibble(code = numeric(), label = character()))
  distinct(out, code, .keep_all = TRUE)
}

# Collapse translated labels ("OUI" and "YES") so a real code shift
# stands out from a change of language.
canon_label <- function(x) {
  x <- toupper(x)
  x <- chartr("\u00c0\u00c1\u00c2\u00c3\u00c4\u00c5\u00c8\u00c9\u00ca\u00cb\u00cc\u00cd\u00ce\u00cf\u00d2\u00d3\u00d4\u00d5\u00d6\u00d9\u00da\u00db\u00dc\u00dd\u00c7\u00d1",
              "AAAAAAEEEEIIIIOOOOOUUUUYCN", x)
  x <- trimws(gsub(" +", " ", gsub("[^A-Z0-9]+", " ", x)))
  case_when(
    is.na(x) ~ NA_character_,
    grepl("OFF GRID|HORS DU RESEAU|HORS DU SYSTEME|FORA DA REDE|FORA DO SISTEMA|ISOLATED|GENERATEUR|GERADOR", x) ~ "OFFGRID",
    grepl("RESEAU PUBLIC|SYSTEME GENERAL|REDE PUBLICA|SISTEMA GERAL|INTERCONNECTED|CONNECTE AU", x) ~ "ONGRID",
    grepl("INCOHERENT|INCONSIST", x) ~ "INCONSISTENT",
    grepl("CHILD REFUSED|ENFANT A REFUSE|CRIANCA RECUS", x) ~ "CHILDREFUSED",
    grepl("NOT AT HOME|PAS A LA MAISON|NINGUEM EM CASA|AUSENTE|NAO ESTA EM CASA", x) ~ "NOTHOME",
    grepl("PARTLY|PARTIEL|PARCIAL|PARCIAM", x) ~ "PARTIAL",
    grepl("INCAPAC|SEM CAPACIDADE", x) ~ "INCAPACITATED",
    grepl("ADULT CONSENT|CONSENTEMENT D|CONSENTIMENTO", x) ~ "NOCONSENT",
    grepl("APRES 5|AFTER 5|APOS 5|APOSDE 5", x) ~ "NOANSWER",
    grepl("NON REPONSE|NON RESPONSE|NO RESPONSE|NO REPONSE|SEM RESPOSTA|PAS DE REPONSE|NAO RESPONDE", x) ~ "NORESPONSE",
    grepl("AUTRES REPONSE|OTHER ANSWER|OUTRAS RESPOSTA", x) ~ "OTHERANSWER",
    grepl("PLUS PAUVRE|MAIS POBRE|POOREST", x) ~ "Q1",
    grepl("^PAUVRE$|^SECOND$|^SEGUNDO$", x) ~ "Q2",
    grepl("MOYEN|MIDDLE|MEDIO", x) ~ "Q3",
    grepl("PLUS RICHE|MAIS RICO|RICHEST", x) ~ "Q5",
    grepl("FOURTH|QUARTO|QUATRI|^RICHE$", x) ~ "Q4",
    grepl("CORRECT|KOSSI|SAMUEL|SAM IS|SAM A |SAM TEM|TAONA|THATO|MHPO|MUSA|CHUM TEM|KOFFI|MIMI|BUHLE|DIMY|VOLA|WANKULU|FATU|MANA E|BOBI|ABLA|FATIMA|AMINA|TINA|YASSE|LUSO", x) ~ "CORRECT",
    grepl("PERMISSION", x) & grepl("\\b(OUI|YES|SIM)\\b", x) ~ "YES",
    grepl("PERMISSION", x) ~ "NO",
    grepl("^(OUI|YES|SIM)\\b", x) ~ "YES",
    grepl("^(NON|NO|NAO)\\b", x) ~ "NO",
    grepl("MOTHER|MERE|MAE|CARETAKER|GARDIEN|TUTOR|ENCARREGADO", x) & grepl("REFUS|RECUS", x) ~ "REFUSED",
    grepl("COMPLET|PREENCHIDO", x) ~ "COMPLETED",
    grepl("REFUS|RECUSA", x) ~ "REFUSED",
    grepl("AUTRE|OTHER|OUTRO", x) ~ "OTHER",
    grepl("URBAIN|URBAN|URBANO", x) ~ "URBAN",
    grepl("^RURAL$", x) ~ "RURAL",
    grepl("GARCON|MASCUL|\\bMALE\\b|^MASC$", x) ~ "MALE",
    grepl("FILLE|FEMIN|\\bFEMALE\\b|^FEM$", x) ~ "FEMALE",
    grepl("^NSP$|^DK$|^NS$|DON T KNOW|DONT KNOW", x) ~ "DK",
    TRUE ~ x
  )
}

survey_labels <- tibble(variable = character(), code = numeric(), label = character())
label_check <- tibble(variable = character(), code = numeric(), canon = character(),
                      label = character(), survey = character())

prepare_one_survey <- function(survey) {
  folder <- file.path(unicef_dir, survey)
  files <- list(fs = read_sav(file.path(folder, "fs.sav")),
                hh = read_sav(file.path(folder, "hh.sav")),
                hl = read_sav(file.path(folder, "hl.sav")))
  sc <- surveys$survey_code[match(survey, surveys$survey)]

  # Start with the key of each file, so the hh and hl columns can be joined.
  child     <- tibble(HH1 = get_variable(files$fs, "HH1"), HH2 = get_variable(files$fs, "HH2"),
                      LN = get_variable(files$fs, "LN"))
  household <- tibble(HH1 = get_variable(files$hh, "HH1"), HH2 = get_variable(files$hh, "HH2"))
  member    <- tibble(HH1 = get_variable(files$hl, "HH1"), HH2 = get_variable(files$hl, "HH2"),
                      LN = get_variable(files$hl, "HL1"))

  for (i in seq_len(nrow(variables))) {
    v <- variables[i, ]
    name <- name_in_survey(v$mics_name, v$exceptions, survey)
    data <- files[[v$file]]
    if (identical(name, "none")) {
      message("  ", survey, ": ", v$new_name, " was not collected")
      values <- rep(NA_real_, nrow(data))
    } else {
      values <- get_variable(data, name)
      if (all(is.na(values))) message("  ", survey, ": ", v$new_name, " (", name, ") is not in this survey")
    }

    # Harmonised copy, from the original code, before that code is
    # rewritten to be unique to this survey.
    has_h <- v$new_name %in% level_map$variable
    h_values <- NULL
    if (has_h) {
      m <- level_map[level_map$survey == survey & level_map$variable == v$new_name, ]
      matched <- match(values, m$raw_code)
      h_values <- m$code_h[matched]
      bad <- unique(values[!is.na(values) & is.na(matched)])
      if (length(bad)) {
        message("  ", survey, ": ", v$new_name, " has codes with no level_map row: ",
                paste(bad, collapse = ", "))
      }
    }

    # Country-specific codes become survey_code * 10000 + the original
    # code, so a 1 in Ghana cannot be read as a 1 in Zimbabwe.
    # 10000 leaves room for stratum codes, which reach 4201.
    if (identical(v$value_labels, "survey")) {
      if (any(values >= 10000, na.rm = TRUE)) {
        stop(survey, ": ", v$new_name, " has a code of 10000 or more, so it cannot be made survey-specific")
      }
      src <- spss_labels(data, name)
      present <- unique(values[!is.na(values)])
      if (length(present)) {
        labs <- src$label[match(present, src$code)]
        keep <- !is.na(labs)
        if (any(keep)) {
          survey_labels <<- bind_rows(survey_labels, tibble(
            variable = v$new_name,
            code = sc * 10000 + present[keep],
            label = labs[keep]
          ))
        }
      }
      values <- ifelse(is.na(values), NA_real_, sc * 10000 + values)
    } else if (!is.na(v$value_labels) && grepl("=", v$value_labels, fixed = TRUE) &&
               !v$new_name %in% c("water", "toilet")) {
      # Water and toilet labels are whole sentences, written in the
      # language of the questionnaire, so a text comparison cannot
      # tell a translation from a real shift. Their codes are standard.
      src <- spss_labels(data, name)
      if (nrow(src)) {
        label_check <<- bind_rows(label_check, mutate(src,
          survey = survey, variable = v$new_name, canon = canon_label(label)))
      }
    }

    if (v$file == "fs") {
      child[[v$new_name]] <- values
      if (has_h) child[[paste0(v$new_name, "_h")]] <- h_values
    }
    if (v$file == "hh") {
      household[[v$new_name]] <- values
      if (has_h) household[[paste0(v$new_name, "_h")]] <- h_values
    }
    if (v$file == "hl") {
      member[[v$new_name]] <- values
      if (has_h) member[[paste0(v$new_name, "_h")]] <- h_values
    }
  }

  # relationship = ... makes R stop if a key is not unique, instead of
  # quietly copying rows or attaching another person's answers.
  child %>%
    left_join(household, by = c("HH1", "HH2"), relationship = "many-to-one") %>%
    left_join(member, by = c("HH1", "HH2", "LN"), relationship = "one-to-one") %>%
    mutate(survey = survey, iso3 = str_sub(survey, 1, 3), .before = 1)
}

# ── Run it for every survey that is unpacked ────────────────────────
available <- surveys$survey[file.exists(file.path(unicef_dir, surveys$survey, "fs.sav"))]
background <- map_dfr(available, function(s) { message("Background: ", s); prepare_one_survey(s) })

background <- background %>% left_join(select(surveys, survey, year), by = "survey")

# Value labels for the country-specific codes.
for (v in unique(survey_labels$variable)) {
  pairs <- survey_labels %>% filter(variable == v) %>% distinct(code, .keep_all = TRUE)
  background[[v]] <- labelled(background[[v]], labels = set_names(pairs$code, pairs$label))
}

# The harmonised column sits immediately after the original.
for (v in unique(level_map$variable)) {
  h <- paste0(v, "_h")
  if (h %in% names(background) && v %in% names(background)) {
    background <- background %>% relocate(all_of(h), .after = all_of(v))
  }
}

background <- apply_spec_labels(background, variables)
background <- apply_spec_labels(background, derived)

if (nrow(label_check)) {
  odd <- label_check %>%
    group_by(variable, code) %>%
    filter(n_distinct(canon) > 1) %>%
    ungroup()
  if (nrow(odd)) {
    message("Value labels that disagree across surveys (same code, different meaning):")
    report <- odd %>%
      group_by(variable, code, canon) %>%
      summarise(surveys = paste(sort(unique(survey)), collapse = ", "),
                example = first(label), .groups = "drop")
    print(as.data.frame(report), right = FALSE)
  }
}

saveRDS(background, file.path(final_dir, "background.rds"))
message("Background: ", nrow(background), " children from ", length(available), " surveys")
