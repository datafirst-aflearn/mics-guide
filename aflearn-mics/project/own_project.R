#-------------------------------------------------------------------
# project/own_project.R                 Started Day 3, presented Day 5
# My project: ____
# Name: ____
#
#   Step 1. My question                        Day 3
#   Step 2. My data                            Day 3
#   Step 3. The headline, computed and checked Day 3
#   Step 4. Break it down                      Day 3
#   Step 5. My chart and its caveats           Day 3
#   Step 6. Add a MICS variable (if needed)    Day 4
#   Step 7. Before I present                   Day 5
#
# How to work: run one block at a time (Ctrl+Enter). Replace each ____,
# write your answers as comments, and change anything you like: this is
# your project. It reads data/final/ and saves to project/outputs/.
# Save a copy under your own name if you like (File > Save As).
#-------------------------------------------------------------------

source("scripts/00_setup.R")
library(srvyr)
options(survey.lonely.psu = "adjust")


# ── Step 1. My question (Day 3) ──────────────────────────────────────────
# 1.1 Write your question in one sentence. Name the children, the skill
#     and the comparison. For example: "In Malawi, how far behind are
#     children in rural areas in reading, and at which step of the test
#     do they fall behind?"
# My question:
#
# 1.2 Sketch on paper the chart that would answer it: what is along the
#     bottom, what is up the side, what are the colours or panels?
#
# 1.3 Who would use the answer, and for what?
# My answer:


# ── Step 2. My data (Day 3) ──────────────────────────────────────────────
# Look back at: Tutorials 1 and 2, Part 1.

# 2.1 FILL IN your survey or surveys. Your children are the FLS universe:
#     aged 7-14, module completed. To narrow it (one age, children in
#     school), add a condition, and say so on your chart. For numeracy,
#     also leave out fl27_shift = 1, as in Tutorial 1.
fls <- readRDS(file.path(final_dir, "afr-mics-harmonised-fls-v1.rds"))

MY_SURVEYS <- c("____")

my_fls <- fls %>%
  filter(survey %in% MY_SURVEYS) %>%
  mutate(in_universe = age %in% 7:14 & fl_child_result %in% 1)   # add e.g.  & age == 10

my_fls %>% count(survey, in_universe)

# 2.2 FILL IN your indicator: for example reading_skill, numeracy_skill,
#     or a component (read_correct_90, number_add_correct, ...).
my_fls <- my_fls %>% mutate(my_indicator = ____)

my_fls %>% filter(in_universe) %>% count(survey, my_indicator)

# 2.3 The weight and the design. FLS results use fsweight. Clusters are
#     made unique across surveys, as in Tutorial 3.
my_fls <- my_fls %>% mutate(psu_id = paste(survey, psu))
design <- my_fls %>%
  as_survey_design(ids = psu_id, strata = stratum, weights = fsweight, nest = TRUE)


# ── Step 3. The headline, computed and checked (Day 3) ───────────────────
headline <- design %>%
  filter(in_universe) %>%
  group_by(survey) %>%
  summarise(percent = 100 * survey_mean(my_indicator, vartype = "ci", proportion = TRUE, na.rm = TRUE),
            children = unweighted(n()))
headline

# CHECK: for the reading or numeracy headline, compare with the report.
# For something else, find another check: a table in the report, a UNICEF
# dashboard, or the same number computed a second way.
read_csv("tutorials/published_figures.csv", show_col_types = FALSE) %>%
  filter(survey %in% MY_SURVEYS)
# How I checked it, and what I found:


# ── Step 4. Break it down (Day 3) ────────────────────────────────────────
# Look back at: Tutorials 1 and 2, Parts 2 to 4.
# FILL IN your group, for example as_factor(age), as_factor(wealth_quintile),
# as_factor(urban), as_factor(sex) or as_factor(mother_edu_h). For grade,
# make it first as in Tutorial 1, Exercise 3.1. Groups of fewer than 25
# children are left out, as MICS does.
by_group <- design %>%
  filter(in_universe) %>%
  group_by(survey, group = ____) %>%
  summarise(percent = 100 * survey_mean(my_indicator, vartype = "ci", proportion = TRUE, na.rm = TRUE),
            children = unweighted(n())) %>%
  filter(children >= 25)
by_group
write_csv(by_group, file.path(project_output_dir, "by_group.csv"))

# Which differences are larger than the confidence intervals? Which
# surprise you?
# My answer:


# ── Step 5. My chart and its caveats (Day 3) ─────────────────────────────
# Look back at: Tutorial 3. Go through the four checks for your surveys:
# timing in the school year, grade and age, language (reading only),
# completion. FILL IN the title and the caveats that matter.
my_chart <- ggplot(by_group, aes(x = percent, y = group)) +
  geom_pointrange(aes(xmin = percent_low, xmax = percent_upp), colour = "#0077a3") +
  facet_wrap(~ survey) +
  expand_limits(x = 0) +
  labs(title = "____",
       subtitle = "Children aged 7-14. Lines: 95% confidence intervals.",
       x = "%", y = NULL,
       caption = paste("MICS6.", "____", sep = "\n")) +
  theme_minimal()
my_chart
ggsave(file.path(project_output_dir, "my_chart.png"), my_chart, width = 8, height = 5, bg = "white")


# ── Step 6. Add a MICS variable (Day 4) ──────────────────────────────────
# Look back at: Tutorial 4. Find the variable in its questionnaire and
# dataset, recode it so it means the same in every survey, merge it on
# the right key, check the merge, and keep the FLS universe and fsweight.
# Then use it as the group in Step 4. Remove the # signs to use it.
#
# new_variable <- read_sav(file.path(unicef_dir, MY_SURVEYS[1], "____.sav")) %>%
#   transmute(HH1 = as_number(HH1), HH2 = as_number(HH2), LN = as_number(LN),
#             ____)
# anyDuplicated(new_variable[c("HH1", "HH2", "LN")])   # must be 0
# rows_before <- nrow(my_fls)
# my_fls <- my_fls %>%
#   left_join(new_variable, by = c("HH1", "HH2", "LN"), relationship = "one-to-one")
# nrow(my_fls) == rows_before                              # must be TRUE


# ── Step 7. Before I present (Day 5) ─────────────────────────────────────
# Run these checks on your own work, and tick each one: [x]
# [ ] It runs from a clean start: restart R (Session > Restart R), then
#     click Source. It runs to the end with no errors, and
#     project/outputs/ has your chart.
# [ ] The chart says who the children are: ages, surveys and years.
# [ ] The caveats are on the chart, not only in what you say.
# [ ] Confidence intervals are shown, and groups of fewer than 25
#     children are left out.
# [ ] The result is checked against the report or another source (Step 3).
# [ ] Five minutes: your question, your chart, one finding, one caveat.
#
# My one finding, in one sentence:
# My one caveat, in one sentence:
