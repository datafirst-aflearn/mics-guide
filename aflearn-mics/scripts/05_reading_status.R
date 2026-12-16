#-------------------------------------------------------------------
# 05_reading_status.R
# Adds the reading status cascade: for every child, the furthest step
# of the reading test they reached (reading_status, 0-15).
#
# What it reads and writes: data/final/afr-mics-harmonised-fls-v1.rds
# (and the .dta copy), adding the status variables.
#-------------------------------------------------------------------

source("scripts/00_setup.R")

fls = readRDS(file.path(final_dir, "afr-mics-harmonised-fls-v1.rds"))

# Number of items answered correctly (== 1); missing if the first item is missing.
count_correct = function(...) {
  items = list(...)
      n = items |>
             map(\(x) as.integer(x %in% 1)) |>
             reduce(`+`)
  if_else(is.na(items[[1]]), NA_integer_, n)
}

story_result = function(words_correct, accuracy, lit_score, comp_score) {
  case_when(
    accuracy >= 90 & comp_score == 5 ~ 5L,
    accuracy >= 90 & lit_score == 3  ~ 4L,
    accuracy >= 90                   ~ 3L,
    words_correct > 0                ~ 2L,
    words_correct == 0               ~ 1L
  )
}

practice_result = function(correct, question_a, question_b) {
  case_when(
    correct == 1 & question_a %in% 1 & question_b %in% 1 ~ 3L,
    correct == 1                                         ~ 2L,
    !is.na(correct)                                      ~ 1L
  )
}

fls = fls |>
  mutate(
    story1_lit_score  = count_correct(story1_lit1, story1_lit2, story1_lit3),
    story1_inf_score  = count_correct(story1_inf1, story1_inf2),
    story1_comp_score = story1_lit_score + story1_inf_score,
    
    story2_lit_score  = count_correct(story2_lit1, story2_lit2, story2_lit3),
    story2_inf_score  = count_correct(story2_inf1, story2_inf2),
    story2_comp_score = story2_lit_score + story2_inf_score,
    
    story1_result = story_result(story1_words_correct, story1_reading_accuracy,
                                 story1_lit_score, story1_comp_score),
    story2_result = story_result(story2_words_correct, story2_reading_accuracy,
                                 story2_lit_score, story2_comp_score),
    best_story_result = pmax(story1_result, story2_result, na.rm = TRUE),
    
    practice1_result = practice_result(practice1_correct, practice1_questionA, practice1_questionB),
    practice2_result = practice_result(practice2_correct, practice2_questionA, practice2_questionB),
    best_practice_result = pmax(practice1_result, practice2_result, na.rm = TRUE),
    
    best_reading_result = coalesce(best_story_result + 3L, best_practice_result),
    
    # Story 2 only replaces Story 1 when Story 1 is non-missing.
    best_comp_score = if_else(
      !is.na(story1_comp_score) & story2_comp_score > story1_comp_score,
      story2_comp_score, story1_comp_score, missing = story1_comp_score
    ),
    best_comp_score = if_else(is.na(best_comp_score) & !is.na(best_reading_result),
                              0L, best_comp_score),
    
    child_refused = case_when(
      likestory2 %in% c(1, 2, 3, 11, 12, 13, 14) ~ 0L,
      !is.na(likestory1)                         ~ as.integer(likestory1 != 1)
    )
  )

status_labels = c(
  "Caregiver not interviewed" = 0, "Age <7 or >14" = 1, "Caregiver refused FLS module" = 2,
  "Child refused FLS module" = 3, "Language mismatch" = 4, "Child did not want to read" = 5,
  "Did not read practice sentence correctly" = 6,
  "All words in practice sentence correct but questions incorrect" = 7,
  "Passed practice but missing passage" = 8, "Read zero words correctly" = 9,
  "Accuracy less than 90%" = 10, "Accuracy 90%+" = 11,
  "All 3 literal questions correct" = 12, "All 5 questions correct" = 13,
  "FLS not completed" = 14,
  "Consented, no reading result and no language mismatch (check)" = 15
)

fls = fls |>
  select(-any_of(c("status", "reading_status"))) |>
  mutate(
    reading_status = case_when(
      !is.na(best_reading_result)          ~ best_reading_result + 5L,
      child_refused == 1                   ~ 5L,
      child_consent == 2                   ~ 3L,
      fl_consent == 2                      ~ 2L,
      is.na(age) | age < 7 | age > 14      ~ 1L,
      is.na(interview_result) | interview_result != 1 ~ 0L
    ),
    reading_status = if_else(
      !is.na(fl_child_result) & fl_child_result != 1 & (is.na(reading_status) | reading_status > 3),
      14L, reading_status, missing = reading_status
    ),
    # Language mismatch only when 04_compute_fls.R found one; every other
    # child left over gets 15, so they are not counted as a mismatch.
    reading_status = case_when(
      !is.na(reading_status) ~ reading_status,
      lang_mismatch %in% 1   ~ 4L,
      TRUE                   ~ 15L
    ),
    reading_status = labelled(as.double(reading_status), labels = status_labels,
                              label = "Furthest step of the reading assessment the child reached")
  ) |>
  # best_story_result is kept (agreed 25 Nov: keep the best reading).
  select(-story1_result, -story2_result, -practice1_result,
         -practice2_result, -best_practice_result, -best_reading_result)

print(count(fls, reading_status = as_factor(reading_status)))

saveRDS(fls, file.path(final_dir, "afr-mics-harmonised-fls-v1.rds"))
write_dta(fls, file.path(final_dir, "afr-mics-harmonised-fls-v1.dta"))
message("Added the reading status to data/final/afr-mics-harmonised-fls-v1.rds and .dta")