#-------------------------------------------------------------------
# tutorials/01_numeracy.R          Day 2, 09:45-11:45 (with tea break)
# Foundational numeracy in your country  (SOLUTIONS)
#
#   1. Compute the numeracy indicator yourself        about 30 min
#   2. The score: average and distribution             about 20 min
#   3. By age, grade and wealth                        about 20 min
#   4. The four tasks                                  about 20 min
# The figures in 2 and 4 are the ones on UNICEF's site "Unpacking
# foundational numeracy": https://unicef-dapm.shinyapps.io/FLS-Unpacking-Numeracy/
#
# How to work: run one block at a time (Ctrl+Enter), not Source.
#   FILL IN   replace each ____
#   EXPLAIN   discuss with your neighbour, write a sentence as a comment
# Stuck? The answers are in tutorials/solutions/01_numeracy.R.
#-------------------------------------------------------------------

source("scripts/00_setup.R")
library(srvyr)   # estimates that know the survey design

fls <- readRDS(file.path(final_dir, "afr-mics-harmonised-fls-v1.rds"))
count(fls, survey)

# FILL IN: your survey, e.g. "GHA_2017".
MY_SURVEY <- "GHA_2017"
my_fls <- fls %>% filter(survey == MY_SURVEY)


# ── 1. Compute it yourself (about 30 min) ───────────────────────────
# Who is counted: children aged 7-14 whose own interview was completed
# (fl_child_result = 1). In Ghana, Gambia and Lesotho, children whose
# practice answer was typed into the pattern questions are left out
# (fl27_shift = 1).
# FILL IN the age range.
my_fls <- my_fls %>%
  mutate(in_numeracy = age %in% 7:14 & fl_child_result %in% 1 & fl27_shift %in% 0)

# A child has foundational numeracy skills when every question of the four
# tasks is correct (code 1). if_all() asks: is this true for all columns?
# Sierra Leone 2017 scores only the first three pattern questions.
# FILL IN the columns of the addition task.
my_fls <- my_fls %>%
  mutate(
    task_id   = if_all(number_id_a:number_id_f, ~ .x %in% 1),
    task_disc = if_all(number_disc_a:number_disc_e, ~ .x %in% 1),
    task_add  = if_all(number_add_a:number_add_e, ~ .x %in% 1),
    task_patt = if (MY_SURVEY == "SLE_2017") if_all(number_pattern_a:number_pattern_c, ~ .x %in% 1)
                else if_all(number_pattern_a:number_pattern_e, ~ .x %in% 1),
    my_numeracy = if_else(in_numeracy, as.numeric(task_id & task_disc & task_add & task_patt), NA)
  )

# CHECK: your variable and the workflow's numeracy_skill must agree for
# every child: 0 with 0, 1 with 1, NA with NA.
my_fls %>% count(my_numeracy, numeracy_skill)

# Now the share of children. The weight (fsweight) makes the sample
# represent the country. The survey design (clusters psu, strata) gives
# the right confidence interval. Declare it on all children, then filter.
options(survey.lonely.psu = "adjust")
design <- my_fls %>%
  as_survey_design(ids = psu, strata = stratum, weights = fsweight, nest = TRUE)

# FILL IN the indicator.
design %>%
  filter(in_numeracy) %>%
  summarise(numeracy = 100 * survey_mean(my_numeracy, vartype = "ci", proportion = TRUE),
            children = unweighted(n()))

# CHECK: the survey's report (Survey Findings Report, Table LN.4.2).
read_csv("tutorials/published_figures.csv", show_col_types = FALSE) %>% filter(survey == MY_SURVEY)

# EXPLAIN: write the result as a sentence for a report, naming who the
# children are. Why does a child who did not answer a task count as 0?


# ── 2. The score: average and distribution (about 20 min) ───────────
# The indicator only tells you who got everything right. Count each
# child's correct answers instead: 21 questions (19 in Sierra Leone 2017).
my_fls <- my_fls %>%
  mutate(score = rowSums(across(number_id_a:number_pattern_e) == 1, na.rm = TRUE))
if (MY_SURVEY == "SLE_2017") {
  my_fls <- my_fls %>% mutate(score = rowSums(across(number_id_a:number_pattern_c) == 1, na.rm = TRUE))
}
full_score <- if (MY_SURVEY == "SLE_2017") 19 else 21

# The average score, weighted.
my_fls %>% filter(in_numeracy) %>% summarise(average_score = weighted.mean(score, fsweight))

# FILL IN: count(..., wt = fsweight) adds up the weights: the weighted
# number of children at each score. Then turn it into a percentage.
scores <- my_fls %>%
  filter(in_numeracy) %>%
  count(score, wt = fsweight) %>%
  mutate(percent = 100 * n / sum(n))

figure1 <- ggplot(scores, aes(x = score, y = percent, fill = score == full_score)) +
  geom_col() +
  scale_fill_manual(values = c("#0077a3", "#2e8540"), guide = "none") +
  labs(title = "How close are children to a full score?",
       subtitle = "Green: all questions correct", x = "Questions answered correctly",
       y = "Share of children (%)") +
  theme_minimal()
figure1
ggsave(file.path(tutorial_output_dir, paste0(MY_SURVEY, "_numeracy_1_scores.png")), figure1,
       width = 7, height = 4.5, bg = "white")

# EXPLAIN: what share of children are one or two questions short of a
# full score? What would you miss if you only had the green bar?


# ── 3. By age, grade and wealth (about 20 min) ──────────────────────
# The grade the child attends this school year. level_current_year_fs_h is
# the level (1 = primary), grade_current_year_fs the grade within it.
my_fls <- my_fls %>%
  mutate(grade = case_when(
    attended_current_year_fs %in% 2 | ever_attended %in% 2 ~ "Not in school",
    level_current_year_fs_h %in% 1 & grade_current_year_fs %in% 1:6 ~ paste("Primary", grade_current_year_fs),
    level_current_year_fs_h %in% 1:5 ~ "Higher grades",
    TRUE ~ "Pre-primary or unknown"),
    grade = factor(grade, levels = c("Not in school", "Pre-primary or unknown",
                                     paste("Primary", 1:6), "Higher grades")))

design <- my_fls %>% as_survey_design(ids = psu, strata = stratum, weights = fsweight, nest = TRUE)

# Run this by age. Then FILL IN, one at a time:
#   grade             the grade the child attends
#   wealth_quintile   the household's wealth, poorest to richest fifth
#   mother_edu_h      the mother's education (9 = no response or other)
#   sex, urban        if there is time
# Groups of fewer than 25 children are left out, as MICS does.
by_group <- design %>%
  filter(in_numeracy) %>%
  group_by(group = as_factor(mother_edu_h)) %>%
  summarise(numeracy = 100 * survey_mean(my_numeracy, vartype = "ci", proportion = TRUE),
            average_score = survey_mean(score),
            children = unweighted(n())) %>%
  filter(children >= 25)
by_group

figure_groups <- ggplot(by_group, aes(x = numeracy, y = fct_rev(group))) +
  geom_pointrange(aes(xmin = numeracy_low, xmax = numeracy_upp), colour = "#0077a3") +
  expand_limits(x = 0) +
  labs(title = "Who has foundational numeracy skills?",
       subtitle = "Lines: 95% confidence intervals", x = "%", y = NULL) +
  theme_minimal()
figure_groups
ggsave(file.path(tutorial_output_dir, paste0(MY_SURVEY, "_numeracy_by_group.png")), figure_groups,
       width = 7, height = 4.5, bg = "white")

# EXPLAIN: the curriculum expects these skills by grade 2 or 3. What share
# of children in Primary 3 have them? How large is the gap between the
# poorest and the richest children, and between children of mothers with
# no schooling and with secondary schooling? Do the intervals overlap?


# ── 4. The four tasks (about 20 min) ────────────────────────────────
# The share of children with all questions of each task correct.
tasks <- my_fls %>%
  filter(in_numeracy) %>%
  summarise(across(c(task_id, task_disc, task_add, task_patt), ~ 100 * weighted.mean(.x, fsweight))) %>%
  pivot_longer(everything(), names_to = "task", values_to = "percent") %>%
  mutate(task = factor(task, levels = c("task_id", "task_disc", "task_add", "task_patt"),
                       labels = c("Reading numbers", "Comparing numbers", "Addition", "Patterns")))

figure2 <- ggplot(tasks, aes(x = task, y = percent)) +
  geom_col(fill = "#0077a3") +
  geom_text(aes(label = paste0(round(percent), "%")), vjust = -0.5) +
  ylim(0, 100) +
  labs(title = "Where are the gaps in children's skills?",
       subtitle = "All children: share with all questions of the task correct", x = NULL, y = "%") +
  theme_minimal()
figure2
ggsave(file.path(tutorial_output_dir, paste0(MY_SURVEY, "_numeracy_2_tasks.png")), figure2,
       width = 7, height = 4.5, bg = "white")

# The same, only for the children who fall short: those without
# foundational numeracy skills. FILL IN: keep the children with
# my_numeracy equal to 0.
tasks_fall_short <- my_fls %>%
  filter(in_numeracy, my_numeracy == 0) %>%
  summarise(across(c(task_id, task_disc, task_add, task_patt), ~ 100 * weighted.mean(.x, fsweight))) %>%
  pivot_longer(everything(), names_to = "task", values_to = "percent") %>%
  mutate(task = factor(task, levels = c("task_id", "task_disc", "task_add", "task_patt"),
                       labels = c("Reading numbers", "Comparing numbers", "Addition", "Patterns")))

figure3 <- ggplot(tasks_fall_short, aes(x = task, y = percent)) +
  geom_col(fill = "#f9a01b") +
  geom_text(aes(label = paste0(round(percent), "%")), vjust = -0.5) +
  ylim(0, 100) +
  labs(title = "What about the children who fall short?",
       subtitle = "Children without foundational numeracy skills", x = NULL, y = "%") +
  theme_minimal()
figure3
ggsave(file.path(tutorial_output_dir, paste0(MY_SURVEY, "_numeracy_3_fall_short.png")), figure3,
       width = 7, height = 4.5, bg = "white")

# EXPLAIN: which task holds children back most? Among the children who
# fall short, which task have most of them already mastered? Look at the
# questionnaire: what are children asked to do in that task?


# ── If you finish early ─────────────────────────────────────────────
# a) Put the three figures on one page, like the site's country page:
#      library(patchwork); figure1 | figure2 | figure3
# b) Girls and boys (sex: 1 male, 2 female): run part 3 by sex.
