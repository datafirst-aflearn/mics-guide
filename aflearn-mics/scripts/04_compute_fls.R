#-------------------------------------------------------------------
# 04_compute_fls.R
# Computes foundational reading and numeracy for every child, the way
# MICS publishes them, and saves the analysis file.
#
# Because 03_prepare_fls.R put every survey in the same shape, these
# lines are the same for every survey and every reading method:
#   story1_words_correct      the number of words the child read correctly
#   story1_lit1, story1_lit2, story1_lit3   the three literal questions (1 = right)
#   story1_inf1, story1_inf2             the two inferential questions
#   ... and the same with story2 / words2 for a second story.

# Two rules:
#   - A story is read correctly when at least 90% of its words are
#     read correctly (MICS: if (target >= 0.9 * 72) read_correct = 100).
#   - A child has foundational reading skills when they read one story
#     correctly AND answer that same story's five questions correctly.
#
# Who counts: children aged 7-14 whose own interview was completed
# (fl_child_result = 1; FL28, or FL29 in Sierra Leone 2017). A child who
# was never given a story counts as 0, as in the official indicator
# (SDG 4.1.1a). Everyone else gets NA.
#
# The indicators are 1 (yes) or 0 (no), so their weighted mean is a share:
# multiply it by 100 for a percentage (agreed 25 Nov 2026).
#
# What it writes: data/final/afr-mics-harmonised-fls-v1.rds (R) and .dta (Stata).
#-------------------------------------------------------------------

source("scripts/00_setup.R")

# Trim names so a trailing space in a crosswalk cell cannot rename a column.
background <- readRDS(file.path(intermediate_dir, "background.rds")) %>% rename_with(str_trim)
fls <- background %>%
  left_join(readRDS(file.path(intermediate_dir, "fls.rds")), by = c("survey", "HH1", "HH2", "LN"))

# ── Creating the language mismatch indicator ──────────────────────
# The questionnaire offers a story in the language of instruction if the
# child attends this year or has ever attended (FL9), and in the home
# language only if the child has never attended (FL7). If that language
# has no passage, FL10 (likestory1) is skipped and the interview goes
# to numeracy. A yes or no on likestory1 or likestory2 means a passage
# was offered. Consent has to be given first (FL1 and FL3); otherwise
# the language was never asked. The comparison uses the harmonised
# language codes (lang_school_h, lang_home_h) and stories$language_h.

passages = stories %>%
  distinct(survey, language_h) %>%
  filter(!is.na(language_h)) %>%
  mutate(passage_available = 1)

fls = fls %>%
  mutate(language_h_offered = case_when(
    attended_current_year_fs == 1 | ever_attended == 1 ~ lang_school_h,
    TRUE ~ lang_home_h
  )) %>%
  left_join(passages, by = c("survey", "language_h_offered" = "language_h")) %>%
  mutate(lang_mismatch = case_when(
    !(fl_consent %in% 1 & child_consent %in% 1) ~ NA_real_,
    !is.na(story1_words_correct) | !is.na(story2_words_correct) ~ 0,
    likestory1 %in% c(1, 2) | likestory2 %in% c(1, 2) ~ 0,
    passage_available %in% 1 ~ 0,
    !is.na(language_h_offered) ~ 1,
    TRUE ~ NA_real_
  )) %>%
  select(-language_h_offered, -passage_available)

# ── Practice story outcome ────────────────────────────────────────────────
# Passed only when the child read every practice word correctly (FL14)
# and answered both practice questions correctly (FL15 and FL17).
# A wrong reading skips the questions, so those children are 0.
# Children who never reached the practice stay missing.


fls = fls %>%
  mutate(practice1_outcome = case_when(
    is.na(practice1_correct) ~ NA_real_,
    practice1_correct == 1 & practice1_questionA == 1 & practice1_questionB == 1 ~ 1,
    TRUE ~ 0
  ), 
  practice2_outcome = case_when(
    is.na(practice2_correct) ~ NA_real_,
    practice2_correct == 1 & practice2_questionA == 1 & practice2_questionB == 1 ~ 1,
    TRUE ~ 0
  ))



# ---- Reading accuracy -------------------------------------------
# Reading accuracy is the number of words the child read correctly divided by the number of words in the story.

fls = fls |>
  
  mutate(
    story1_reading_accuracy = (story1_words_correct / story1_length) * 100,
    story2_reading_accuracy = (story2_words_correct / story2_length) * 100
  )



# ---- Foundational Reading Skills ---------------------------------
fls <- fls %>%
  mutate(
    # ── Foundational Reading Skills ───────────────────────────────────
    # 1) Correctly read at least 90% of the words of a story
    read_correct_90 = case_when(
      story1_words_correct >= 0.9 * story1_length | story2_words_correct >= 0.9 * story2_length ~ 1,
      TRUE ~ 0
    ),

    # 2) Correctly answer the three literal questions of a story read
    #    correctly (the answer is written in the story)
    read_literal_correct = case_when(
      (story1_words_correct >= 0.9 * story1_length & story1_lit1 == 1 & story1_lit2 == 1 & story1_lit3 == 1) |
      (story2_words_correct >= 0.9 * story2_length & story2_lit1 == 1 & story2_lit2 == 1 & story2_lit3 == 1) ~ 1,
      TRUE ~ 0
    ),

    # 3) Correctly answer the two inferential questions of a story read
    #    correctly (the answer has to be worked out)
    read_inferential_correct = case_when(
      (story1_words_correct >= 0.9 * story1_length & story1_inf1 == 1 & story1_inf2 == 1) |
      (story2_words_correct >= 0.9 * story2_length & story2_inf1 == 1 & story2_inf2 == 1) ~ 1,
      TRUE ~ 0
    ),

    # 4) Foundational reading skills: all three, on the same story
    reading_skill = case_when(
      (story1_words_correct >= 0.9 * story1_length &
         story1_lit1 == 1 & story1_lit2 == 1 & story1_lit3 == 1 & story1_inf1 == 1 & story1_inf2 == 1) |
      (story2_words_correct >= 0.9 * story2_length &
         story2_lit1 == 1 & story2_lit2 == 1 & story2_lit3 == 1 & story2_inf1 == 1 & story2_inf2 == 1) ~ 1,
      TRUE ~ 0
    )
  )
# ── Foundational Numeracy Skills ────────────────────────────────────
fls <- fls %>%
  mutate(
    # 1) Read all 6 numbers correctly
    number_id_correct = case_when(
      number_id_a == 1 & number_id_b == 1 & number_id_c == 1 & number_id_d == 1 & number_id_e == 1 & number_id_f == 1 ~ 1,
      TRUE ~ 0
    ),

    # 2) Correctly answer all 5 number discrimination questions
    number_disc_correct = case_when(
      number_disc_a == 1 & number_disc_b == 1 & number_disc_c == 1 & number_disc_d == 1 & number_disc_e == 1 ~ 1,
      TRUE ~ 0
    ),

    # 3) Correctly answer all 5 addition questions
    number_add_correct = case_when(
      number_add_a == 1 & number_add_b == 1 & number_add_c == 1 & number_add_d == 1 & number_add_e == 1 ~ 1,
      TRUE ~ 0
    ),

    # 4) Correctly answer all 5 pattern recognition questions.
    #    Sierra Leone 2017 scores the first 3 only, as in its report
    #    (pattern_items_scored on the surveys sheet).
    number_patt_correct = case_when(
      survey == "SLE_2017" & number_pattern_a == 1 & number_pattern_b == 1 & number_pattern_c == 1 ~ 1,
      number_pattern_a == 1 & number_pattern_b == 1 & number_pattern_c == 1 & number_pattern_d == 1 & number_pattern_e == 1 ~ 1,
      TRUE ~ 0
    ),

    # 5) Foundational numeracy skills: all four
    numeracy_skill = case_when(
      number_id_correct == 1 & number_disc_correct == 1 & number_add_correct == 1 & number_patt_correct == 1 ~ 1,
      TRUE ~ 0
    )
  )

# ── Who counts ──────────────────────────────────────────────────────
# Children outside the age range, or whose interview was not completed,
# get NA. Numeracy also leaves out children with shifted pattern answers.
in_fls <- fls$fl_child_result %in% 1 & fls$age %in% 7:14
for (v in c("read_correct_90", "read_literal_correct", "read_inferential_correct", "reading_skill")) {
  fls[[v]][!in_fls] <- NA
}
for (v in c("number_id_correct", "number_disc_correct", "number_add_correct", "number_patt_correct", "numeracy_skill")) {
  fls[[v]][!in_fls | fls$fl27_shift == 1] <- NA
}

# ── Labels ──────────────────────────────────────────────────────────
# Variable labels, and value labels for codes that mean the same thing
# in every survey, come from the variables sheet and the derived sheet.
# Harmonised variables take their value labels from the level_map sheet.
fls <- apply_spec_labels(fls, variables)
fls <- apply_spec_labels(fls, derived)
missing_label <- names(fls)[vapply(fls, function(x) is.null(attr(x, "label")), logical(1))]
if (length(missing_label)) message("No variable label: ", paste(missing_label, collapse = ", "))

# ── Save the analysis file ──────────────────────────────────────────

saveRDS(fls, file.path(final_dir, "afr-mics-harmonised-fls-v1.rds"))
write_dta(fls, file.path(final_dir, "afr-mics-harmonised-fls-v1.dta"))
message("Wrote ", nrow(fls), " children to data/final/afr-mics-harmonised-fls-v1.rds and .dta")
