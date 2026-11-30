#-------------------------------------------------------------------
# tutorials/02_reading.R                          Day 2, 13:45-15:15
# Foundational reading in your country  (SOLUTIONS)
#
#   1. Compute the reading indicator yourself          about 30 min
#   2. By age, grade and wealth                         about 20 min
#   3. The parts of reading, by group                   about 35 min
#
# How to work: as this morning. Run one block at a time (Ctrl+Enter).
#   FILL IN   replace each ____
#   EXPLAIN   discuss with your neighbour, write a sentence as a comment
# Stuck? The answers are in tutorials/solutions/02_reading.R.
#-------------------------------------------------------------------

source("scripts/00_setup.R")
library(srvyr)
options(survey.lonely.psu = "adjust")

fls <- readRDS(file.path(final_dir, "afr-mics-harmonised-fls-v1.rds"))

# FILL IN: the same survey as this morning.
MY_SURVEY <- "GHA_2017"
my_fls <- fls %>% filter(survey == MY_SURVEY)


# ── 1. Compute it yourself (about 30 min) ───────────────────────────
# Who is counted: aged 7-14, own interview completed. Unlike numeracy,
# reading has no exception.
my_fls <- my_fls %>% mutate(in_reading = age %in% 7:14 & fl_child_result %in% 1)

# A child has foundational reading skills when, on the same story, they
#   - read at least 90% of the words correctly, and
#   - answered the 3 literal questions correctly (lit1 to lit3), and
#   - answered the 2 inferential questions correctly (inf1, inf2).
# Some children read two stories: either story counts.
# FILL IN the 90% rule for story 2, like story 1.
my_fls <- my_fls %>%
  mutate(
    story1_ok = story1_words_correct >= 0.9 * story1_length &
      story1_lit1 %in% 1 & story1_lit2 %in% 1 & story1_lit3 %in% 1 & story1_inf1 %in% 1 & story1_inf2 %in% 1,
    story2_ok = story2_words_correct >= 0.9 * story2_length &
      story2_lit1 %in% 1 & story2_lit2 %in% 1 & story2_lit3 %in% 1 & story2_inf1 %in% 1 & story2_inf2 %in% 1,
    # A child who never read a story counts as 0: %in% TRUE turns NA into FALSE.
    my_reading = if_else(in_reading, as.numeric(story1_ok %in% TRUE | story2_ok %in% TRUE), NA)
  )

# CHECK: your variable and the workflow's reading_skill agree for every child.
my_fls %>% count(my_reading, reading_skill)

design <- my_fls %>%
  as_survey_design(ids = psu, strata = stratum, weights = fsweight, nest = TRUE)

design %>%
  filter(in_reading) %>%
  summarise(reading = 100 * survey_mean(my_reading, vartype = "ci", proportion = TRUE),
            children = unweighted(n()))

# CHECK: the survey's report (Table LN.4.1).
read_csv("tutorials/published_figures.csv", show_col_types = FALSE) %>% filter(survey == MY_SURVEY)

# EXPLAIN: a child is only given a story in their language of instruction
# (or home language if never in school), if there is a book in it. Children
# who get no story count as 0. Why does the indicator count them, and not
# leave them out?


# ── 2. By age, grade and wealth (about 20 min) ──────────────────────
# The same grade groups as this morning.
my_fls <- my_fls %>%
  mutate(grade = case_when(
    attended_current_year_fs %in% 2 | ever_attended %in% 2 ~ "Not in school",
    level_current_year_fs_h %in% 1 & grade_current_year_fs %in% 1:6 ~ paste("Primary", grade_current_year_fs),
    level_current_year_fs_h %in% 1:5 ~ "Higher grades",
    TRUE ~ "Pre-primary or unknown"),
    grade = factor(grade, levels = c("Not in school", "Pre-primary or unknown",
                                     paste("Primary", 1:6), "Higher grades")))

design <- my_fls %>% as_survey_design(ids = psu, strata = stratum, weights = fsweight, nest = TRUE)

# Run this by age, then FILL IN grade, wealth_quintile and mother_edu_h.
design %>%
  filter(in_reading) %>%
  group_by(group = as_factor(mother_edu_h)) %>%
  summarise(reading = 100 * survey_mean(my_reading, vartype = "ci", proportion = TRUE),
            children = unweighted(n())) %>%
  filter(children >= 25)

# EXPLAIN: compare with numeracy this morning. Is the gap between the
# poorest and richest children, or by the mother's education, larger for
# reading or for numeracy?


# ── 3. The parts of reading, by group (about 35 min) ────────────────
# The survey's report shows the parts of reading (Table LN.4.1):
#   read_a_story              was given a story and read it
#   read_correct_90           read at least 90% of the words of a story
#   read_literal_correct      ... and answered the 3 literal questions
#   read_inferential_correct  ... and answered the 2 inferential questions
#   my_reading                ... and both: foundational reading skills
my_fls <- my_fls %>%
  mutate(read_a_story = as.numeric(!is.na(story1_words_correct) | !is.na(story2_words_correct)))

# One row per group, one column per part. FILL IN the group: start with
# grade, then try as_factor(wealth_quintile), as_factor(mother_edu_h),
# as_factor(urban) and as_factor(sex).
parts <- my_fls %>%
  filter(in_reading) %>%
  group_by(group = grade) %>%
  summarise(across(c(read_a_story, read_correct_90, read_literal_correct, read_inferential_correct, my_reading),
                   ~ 100 * weighted.mean(.x, fsweight)),
            children = n()) %>%
  filter(children >= 25)
parts

# For the chart: one row per group and part.
parts_long <- parts %>%
  select(-children) %>%
  pivot_longer(-group, names_to = "part", values_to = "percent") %>%
  mutate(part = factor(part,
                       levels = c("read_a_story", "read_correct_90", "read_literal_correct",
                                  "read_inferential_correct", "my_reading"),
                       labels = c("Read a story", "90% of the words", "+ literal questions",
                                  "+ inferential questions", "Foundational reading")))

figure_parts <- ggplot(parts_long, aes(x = part, y = percent, fill = part)) +
  geom_col() +
  facet_wrap(~ group) +
  scale_fill_manual(values = c("grey70", "#cfe8f3", "#73bfe2", "#1696d2", "#0a4c6a"), guide = "none") +
  labs(title = "The parts of reading", subtitle = "Children aged 7-14", x = NULL, y = "%") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
figure_parts
ggsave(file.path(tutorial_output_dir, paste0(MY_SURVEY, "_reading_parts.png")), figure_parts,
       width = 10, height = 7, bg = "white")

# EXPLAIN: where do most children drop out: reading a story at all,
# reading the words, or understanding the story? Is that the same in every
# group? What does it suggest for teaching?


# ── If you finish early ─────────────────────────────────────────────
# a) The denominator: the share with foundational reading skills among the
#    children who read a story, next to the share among all children. Both
#    are right but answer different questions. Write each as a sentence.
# b) Where did each child stop? status is the furthest step reached:
#      my_fls %>% filter(in_reading) %>% count(as_factor(status), wt = fsweight)
# c) Language: lang_home_h and lang_school_h hold the home language and the
#    language of the school (9000 = other, unspecified). Break the parts
#    down by same / different language.
