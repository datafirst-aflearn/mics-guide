#-------------------------------------------------------------------
# tutorials/04_adding_mics_variables.R            Day 4, 09:45-10:30
# Adding a MICS variable  (SOLUTIONS)
#
#   1. Through the crosswalk: functional difficulty     about 15 min
#   2. With a merge: child labour from fs.sav           about 15 min
#   3. Reading and numeracy by the new variable         about 15 min
#
# How to work: as before. Run one block at a time (Ctrl+Enter).
#   FILL IN   replace each ____
#   EXPLAIN   discuss with your neighbour, write a sentence as a comment
# Stuck? The answers are in tutorials/solutions/04_adding_mics_variables.R.
#-------------------------------------------------------------------

source("scripts/00_setup.R")
library(srvyr)
options(survey.lonely.psu = "adjust")

# FILL IN: your survey.
MY_SURVEY <- "GHA_2017"


# ── 1. Through the crosswalk: functional difficulty (about 15 min) ──
# fs.sav has `fsdisability`: 1 when the child has a functional difficulty
# (seeing, hearing, walking, learning, ...), 2 when not. Add it:
#   1. Open crosswalk/crosswalk.xlsx, sheet "variables".
#   2. Add a row at the bottom:
#        new_name      functional_difficulty
#        label         Child has a functional difficulty
#        file          fs
#        mics_name     fsdisability
#        exceptions    (empty: every survey uses this name)
#        value_labels  1=Has functional difficulty; 2=Has no functional difficulty
#   3. Save, close Excel, and run run_all.R again.
# The same works for any variable of fs, hh or hl: the file column says
# which. If a survey names it differently, write that in exceptions.

fls <- readRDS(file.path(final_dir, "afr-mics-harmonised-fls-v1.rds"))
if (!"functional_difficulty" %in% names(fls)) stop("Add the crosswalk row and run run_all.R first.")

my_fls <- fls %>%
  filter(survey == MY_SURVEY) %>%
  mutate(in_fls = age %in% 7:14 & fl_child_result %in% 1)

# CHECK: every child aged 7-14 has a value, and the labels are right.
my_fls %>% filter(in_fls) %>% count(as_factor(functional_difficulty))


# ── 2. With a merge: child labour (about 15 min) ────────────────────
# The child labour questions are in fs.sav too, about the same child.
# In your FS questionnaire:
#   CL1A  worked on a plot, farm or garden in the past week
#   CL1B  helped in a family business
#   CL1C  produced or sold articles, handicrafts or food
#   CL1X  any other activity for income
# (1 = yes, 2 = no.) Tunisia 2018 has no child labour module.
fs <- read_sav(file.path(unicef_dir, MY_SURVEY, "fs.sav"))

# FILL IN: worked is "Yes" if any of the four is yes.
child_work <- fs %>%
  transmute(HH1 = as_number(HH1), HH2 = as_number(HH2), LN = as_number(LN),
            worked = case_when(CL1A %in% 1 | CL1B %in% 1 | CL1C %in% 1 | CL1X %in% 1 ~ "Yes",
                               CL1A %in% 2 ~ "No"))

# Three questions before every merge:
#   1. What identifies a row? Here HH1 (cluster), HH2 (household) and
#      LN (the child's line in the household list).
#   2. Is it unique on both sides? anyDuplicated() gives 0 if it is.
#   3. After the merge: did every row find its match?
anyDuplicated(child_work[c("HH1", "HH2", "LN")])
anyDuplicated(my_fls[c("HH1", "HH2", "LN")])

# FILL IN the key. relationship = "one-to-one" makes R stop if the key
# is not unique, instead of quietly copying rows.
my_fls <- my_fls %>%
  left_join(child_work, by = c("HH1", "HH2", "LN"), relationship = "one-to-one")

# CHECK: must be 0.
my_fls %>% anti_join(child_work, by = c("HH1", "HH2", "LN")) %>% nrow()

# EXPLAIN: what could go wrong if you merged on HH1 and HH2 only?


# ── 3. Reading and numeracy by the new variable (about 15 min) ──────
design <- my_fls %>% as_survey_design(ids = psu, strata = stratum, weights = fsweight, nest = TRUE)

# FILL IN: group by worked. Then run it again with
# group = as_factor(functional_difficulty).
by_group <- design %>%
  filter(in_fls) %>%
  group_by(group = worked) %>%
  summarise(reading  = 100 * survey_mean(reading_skill, vartype = "ci", proportion = TRUE),
            numeracy = 100 * survey_mean(numeracy_skill, vartype = "ci", proportion = TRUE, na.rm = TRUE),
            children = unweighted(n())) %>%
  filter(!is.na(group))
by_group

# For the chart: reading and numeracy one under the other, as on Day 3.
both <- bind_rows(
  by_group %>% select(group, percent = reading, low = reading_low, upp = reading_upp) %>% mutate(skill = "Reading"),
  by_group %>% select(group, percent = numeracy, low = numeracy_low, upp = numeracy_upp) %>% mutate(skill = "Numeracy")
)

figure_work <- ggplot(both, aes(x = group, y = percent, colour = skill)) +
  geom_pointrange(aes(ymin = low, ymax = upp), position = position_dodge(width = 0.4)) +
  scale_colour_manual(values = c(Reading = "#0077a3", Numeracy = "#f9a01b"), breaks = c("Reading", "Numeracy")) +
  expand_limits(y = 0) +
  labs(title = "Foundational skills of children who worked in the past week",
       subtitle = "Children aged 7-14. Lines: 95% confidence intervals.",
       x = "Worked in the past week", y = "%", colour = NULL) +
  theme_minimal()
figure_work
ggsave(file.path(tutorial_output_dir, paste0(MY_SURVEY, "_skills_and_work.png")), figure_work,
       width = 7, height = 4.5, bg = "white")

# EXPLAIN: is the gap larger than the confidence intervals? Does working
# lower learning, or do children who learn less leave for work, or does
# something else (like poverty) cause both? Write a sentence for a report
# that describes the pattern without claiming a cause.


# ── For your own project ────────────────────────────────────────────
# a) Other questions of the child labour module, e.g. CL13: hours of
#    household chores in the past week.
# b) Other questionnaires have other topics: wm.sav (women), ch.sav
#    (children under 5). 01_unzip.R takes out fs, hl and hh; add another
#    file to files_we_need there to get it. Then follow part 2: the key,
#    unique on both sides, merge, check.
