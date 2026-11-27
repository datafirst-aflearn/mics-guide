#-------------------------------------------------------------------
# 03_prepare_fls.R
# Data preparation, part 2: the foundational learning module.
#
# Every survey stores the reading test in its own way: different
# variables for the second story, different languages, questions in
# a different order. This script writes every survey in ONE shape, so
# that 04_compute_fls.R can use the same lines for all of them.
#
# For each child it creates, for story 1 and (if there is one) story 2:
#   story1_id                 the passage number on the stories sheet
#   story1_lang               the language of the story
#   story1_length             the number of words in that story
#   story1_words_correct      the number of words the child read correctly
#   story1_lit1, story1_lit2, story1_lit3   the three literal questions (1 = right)
#   story1_inf1, story1_inf2             the two inferential questions
#   ... and the same with story2 / words2 for a second story.
# Plus readmthd (how the survey gave the test) and the numeracy answers:
#   number_id_a to number_id_f, number_disc_a to number_disc_e,
#   number_add_a to number_add_e, number_pattern_a to number_pattern_e.
#
# These are the variables of MICS7 and of the re-processed MICS6 files
# the MICS team is preparing. Until those files are public, we build
# them here from the "stories" and "questions" sheets of the crosswalk.
#
# What it writes: data/intermediate/fls.rds, one row per child.
#-------------------------------------------------------------------

source(here::here("scripts", "00_setup.R"))

# ── Which children read a story in a given language? ─────────────────
# Most surveys have one language per story, so every child with a word
# count read it. Surveys with several languages say in "language_variable"
# where the language is recorded. "FL10C>FL9>FL7" (Zimbabwe) means: the
# language the child chose when offered another story, otherwise the
# language of instruction, otherwise the home language.
story_language <- function(fs, language_variable, story_languages) {
  language <- rep(NA_real_, nrow(fs))
  for (name in str_split(language_variable, ">")[[1]]) {
    values <- get_variable(fs, name)
    use <- is.na(language) & values %in% story_languages
    language[use] <- values[use]
  }
  language
}

prepare_one_survey <- function(survey) {
  fs <- read_sav(file.path(unicef_dir, survey, "fs.sav"))
  info <- surveys[surveys$survey == survey, ]
  survey_stories <- stories[stories$survey == survey, ]
  survey_questions <- questions[questions$survey == survey, ]

  out <- tibble(HH1 = get_variable(fs, "HH1"), HH2 = get_variable(fs, "HH2"),
                LN = get_variable(fs, "LN"), readmthd = info$readmthd)
  for (n in 1:2) {
    out[[paste0("story", n, "_lang")]] <- NA_character_
    out[[paste0("story", n, "_id")]] <- NA_real_
    for (v in c(paste0("story", n, "_length"), paste0("story", n, "_words_correct"),
                paste0("story", n, c("_lit1", "_lit2", "_lit3", "_inf1", "_inf2")))) out[[v]] <- NA_real_
  }

  for (i in seq_len(nrow(survey_stories))) {
    s <- survey_stories[i, ]
    q <- survey_questions[survey_questions$story == s$story & survey_questions$language == s$language, ]

    # Words attempted and words wrong. 99 and above are missing-value
    # codes ("no response"), not numbers of words.
    attempted <- get_variable(fs, s$words_attempted)
    wrong     <- get_variable(fs, s$words_incorrect)
    attempted[attempted >= 99] <- NA
    wrong[wrong >= 99] <- NA
    
    # Nobody can read past the last word of the story. In Zimbabwe the
    # tablet recorded 72 (story 1) or 62 (story 2), the length of the English
    # story, for children who finished the shorter Shona or Ndebele story.
    # The word grid shows they read that story, so we count them as having
    # reached its last word (the MICS team's update does the same).
    attempted <- pmin(attempted, s$words)
    
    # Nobody can get more words wrong than they attempted. In Sierra Leone
    # 2017, 63 children have (often 0 attempted and 72 wrong): words
    # attempted was recorded too low, and about half of them are recorded
    # as reading no word correctly or not trying (FL21 = 2 or 3). Swapping
    # the two numbers would be wrong, so we raise words attempted to words
    # wrong: they read 0 words correctly and do not reach the 90% bar.
    attempted <- pmax(attempted, wrong)
    correct <- attempted - wrong
    

    # Which children read this story?
    read_it <- !is.na(attempted) & !is.na(wrong)
    # A few surveys record 0 words for children who never saw the story.
    # There, a story only counts as read from one word attempted.
    if (info$word_count_zero_if_not_read == "yes") read_it <- read_it & attempted > 0
    # In surveys with several languages, the child's story language must match.
    if (!is.na(s$language_variable)) {
      all_languages <- survey_stories$language_code[survey_stories$story == s$story]
      read_it <- read_it & story_language(fs, s$language_variable, all_languages) %in% s$language_code
    }

    # Story 1 or story 2? Usually as on the sheet. A child who already has a
    # story 1 (in Malawi some children read both the English and the
    # Chichewa story) gets this one as story 2.
    slot <- if_else(s$story == 1 & !is.na(out$story1_length), 2, s$story)

    for (n in 1:2) {
      fill <- read_it & slot == n & is.na(out[[paste0("story", n, "_length")]])
      out[[paste0("story", n, "_lang")]][fill]  <- s$language
      out[[paste0("story", n, "_id")]][fill] <- s$story
      out[[paste0("story", n, "_length")]][fill]  <- s$words
      out[[paste0("story", n, "_words_correct")]][fill] <- (attempted - wrong)[fill]
      out[[paste0("story", n, "_words_att")]][fill] = attempted[fill]
      
      out[[paste0("story", n, "_lit1")]][fill] <- get_variable(fs, q$literal_1)[fill]
      out[[paste0("story", n, "_lit2")]][fill] <- get_variable(fs, q$literal_2)[fill]
      out[[paste0("story", n, "_lit3")]][fill] <- get_variable(fs, q$literal_3)[fill]
      out[[paste0("story", n, "_inf1")]][fill] <- get_variable(fs, q$inferential_1)[fill]
      out[[paste0("story", n, "_inf2")]][fill] <- get_variable(fs, q$inferential_2)[fill]
    }
  }

  # ── Numeracy: the 21 answers ──────────────────────────────────────
  # FL23 is number identification, FL24 discrimination, FL25 addition,
  # FL27 pattern recognition. The letter is kept: FL23A is number_id_a.
  numeracy <- c(number_id = "FL23", number_disc = "FL24",
                number_add = "FL25", number_pattern = "FL27")
  for (new_name in names(numeracy)) {
    n_items <- if (new_name == "number_id") 6 else 5
    for (item in seq_len(n_items)) {
      out[[paste0(new_name, "_", letters[item])]] <-
        get_variable(fs, paste0(numeracy[[new_name]], LETTERS[item]))
    }
  }
  # In a few surveys the practice answer was typed into the pattern
  # questions for some children; MICS leaves those children out of
  # numeracy. fl27_shift = 1 marks them.
  out$fl27_shift <- if (is.na(info$numeracy_shift_variable)) 0 else
    as.numeric(get_variable(fs, info$numeracy_shift_variable) %in% 1)

  out %>% mutate(survey = survey, .before = 1)
}

# ── Run it for every survey that is unpacked ────────────────────────
available <- surveys$survey[file.exists(file.path(unicef_dir, surveys$survey, "fs.sav"))]
fls <- map_dfr(available, function(s) { message("Foundational learning module: ", s); prepare_one_survey(s) })

saveRDS(fls, file.path(final_dir, "fls.rds"))
message("Foundational learning module: ", nrow(fls), " children from ", length(available), " surveys")
