#-------------------------------------------------------------------
# tutorials/03_comparing_countries.R              Day 3, 09:30-10:30
# Comparing countries  (SOLUTIONS)
#
#   1. Reading and numeracy side by side               about 20 min
#   2. Check each comparison                           about 30 min
#   3. Caveats on the chart                            about 10 min
#
# How to work: as on Day 2. Run one block at a time (Ctrl+Enter).
#   FILL IN   replace each ____
#   EXPLAIN   discuss with your neighbour, write a sentence as a comment
# Stuck? The answers are in tutorials/solutions/03_comparing_countries.R.
#-------------------------------------------------------------------

source("scripts/00_setup.R")
library(srvyr)
options(survey.lonely.psu = "adjust")

fls <- readRDS(file.path(final_dir, "afr-mics-harmonised-fls-v1.rds"))
count(fls, survey)

# FILL IN: the countries you want to compare: your own and four or five
# others, e.g. your neighbours.
MY_COUNTRIES <- c("GHA_2017", "GMB_2018", "GNB_2018", "NGA_2021", "SLE_2017", "TGO_2017")

country_names <- read_csv("tutorials/published_figures.csv", show_col_types = FALSE) %>%
  select(survey, country)

my_fls <- fls %>%
  filter(survey %in% MY_COUNTRIES) %>%
  left_join(country_names, by = "survey") %>%
  mutate(survey_name = paste(country, year),
         in_fls = age %in% 7:14 & fl_child_result %in% 1)


# ── 1. Side by side (about 20 min) ──────────────────────────────────
# Clusters are numbered within each survey: cluster 1 of Ghana is not
# cluster 1 of Togo. FILL IN: paste the survey and the psu together to
# make each cluster unique. (Strata are already unique.)
my_fls <- my_fls %>% mutate(psu_id = paste(survey, psu))

design <- my_fls %>% as_survey_design(ids = psu_id, strata = stratum, weights = fsweight, nest = TRUE)

# FILL IN: one row per survey.
headline <- design %>%
  filter(in_fls) %>%
  group_by(survey_name) %>%
  summarise(reading  = 100 * survey_mean(reading_skill, vartype = "ci", proportion = TRUE),
            numeracy = 100 * survey_mean(numeracy_skill, vartype = "ci", proportion = TRUE, na.rm = TRUE))
headline

# For the chart: reading and numeracy one under the other.
both <- bind_rows(
  headline %>% select(survey_name, percent = reading, low = reading_low, upp = reading_upp) %>% mutate(skill = "Reading"),
  headline %>% select(survey_name, percent = numeracy, low = numeracy_low, upp = numeracy_upp) %>% mutate(skill = "Numeracy")
)

chart <- ggplot(both, aes(x = percent, y = survey_name, colour = skill)) +
  geom_pointrange(aes(xmin = low, xmax = upp), position = position_dodge(width = 0.5)) +
  scale_colour_manual(values = c(Reading = "#0077a3", Numeracy = "#f9a01b"), breaks = c("Reading", "Numeracy")) +
  expand_limits(x = 0) +
  labs(title = "Foundational reading and numeracy skills, children aged 7-14",
       x = "%", y = NULL, colour = NULL, caption = "MICS6. Lines: 95% confidence intervals.") +
  theme_minimal()
chart

# EXPLAIN: which countries can you tell apart, given the intervals? Does a
# country that does well in reading also do well in numeracy?


# ── 2. Check each comparison (about 30 min) ─────────────────────────
# Four things can make two countries' numbers differ for reasons other than
# what children can do:
#   a. Timing: the surveys are years apart (look at the years in the chart).
#   b. Completing: the share of children whose assessment was completed.
#   c. Language: a child only gets a story if there is a book in their
#      language. Children without a story count as 0 in reading.
#   d. Grade and age: children of the same age sit in different grades.

# b and c in one table. FILL IN: the share of children who read a story.
checks <- my_fls %>%
  filter(age %in% 7:14, fsweight > 0) %>%
  mutate(read_a_story = !is.na(story1_words_correct) | !is.na(story2_words_correct)) %>%
  group_by(survey_name) %>%
  summarise(completed         = 100 * weighted.mean(fl_child_result %in% 1, fsweight),
            read_a_story      = 100 * weighted.mean(read_a_story[in_fls], fsweight[in_fls]),
            language_mismatch = 100 * weighted.mean(lang_mismatch[in_fls] %in% 1, fsweight[in_fls]))
checks

# d. For each country and age, the share of children in each grade.
my_fls <- my_fls %>%
  mutate(grade = case_when(
    attended_current_year_fs %in% 2 | ever_attended %in% 2 ~ "Not in school",
    level_current_year_fs_h %in% 0 ~ "Pre-primary",
    level_current_year_fs_h %in% 1 & grade_current_year_fs %in% 1:2 ~ "Primary 1-2",
    level_current_year_fs_h %in% 1 & grade_current_year_fs %in% 3:4 ~ "Primary 3-4",
    level_current_year_fs_h %in% 1:5 ~ "Primary 5 or higher",
    TRUE ~ NA),
    grade = factor(grade, levels = c("Not in school", "Pre-primary", "Primary 1-2",
                                     "Primary 3-4", "Primary 5 or higher")))

grade_by_age <- my_fls %>%
  filter(in_fls, !is.na(grade)) %>%
  count(survey_name, age, grade, wt = fsweight) %>%
  group_by(survey_name, age) %>%
  mutate(percent = 100 * n / sum(n)) %>%
  ungroup()

# FILL IN: age along the bottom, the share up the side, filled by grade.
chart_grades <- ggplot(grade_by_age, aes(x = age, y = percent, fill = grade)) +
  geom_col(width = 1) +
  facet_wrap(~ survey_name) +
  scale_x_continuous(breaks = 7:14) +
  scale_fill_manual(values = c("grey70", "#cfe8f3", "#73bfe2", "#1696d2", "#0a4c6a")) +
  labs(title = "Which grade are children in at each age?", x = "Age", y = "%", fill = NULL) +
  theme_minimal() +
  theme(legend.position = "bottom")
chart_grades
ggsave(file.path(tutorial_output_dir, "countries_grade_by_age.png"), chart_grades,
       width = 10, height = 7, bg = "white")

# EXPLAIN: take each pair of countries you told apart in part 1. Does the
# difference hold up after a to d? Or could part of it come from the years,
# from fewer children completing, from children without a book in their
# language, or from children being in lower grades at the same age?


# ── 3. Caveats on the chart (about 10 min) ──────────────────────────
# A reader sees the chart, not your tables. FILL IN: write the caveats that
# matter for your countries in the caption.
chart_final <- chart +
  labs(caption = paste(
    "MICS6. Lines: 95% confidence intervals. Surveys from 2017 to 2021.",
    "Reading: in Guinea-Bissau, Sierra Leone and Gambia a third or more of children had no book in their language and count as 0.",
    sep = "\n"))
chart_final
ggsave(file.path(tutorial_output_dir, "countries_side_by_side.png"), chart_final,
       width = 9, height = 5, bg = "white")


# ── If you finish early ─────────────────────────────────────────────
# a) Compare children of the same age: run part 1 for 10-year-olds only
#    (filter(in_fls, age == 10)). Does the order of the countries change?
# b) Compare girls and boys: add sex to group_by() in part 1.
