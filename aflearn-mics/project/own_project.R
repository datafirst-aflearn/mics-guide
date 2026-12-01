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
# This is your project: you choose the question, the surveys, the
# children, the indicator and the chart. Each step says what to do and
# which tutorial shows how. Copy code from the tutorials and change it.
# Write your answers as comments (lines starting with #).
# The script reads data/final/ and saves to project/outputs/.
#-------------------------------------------------------------------

source("scripts/00_setup.R")
library(srvyr)
options(survey.lonely.psu = "adjust")

fls <- readRDS(file.path(final_dir, "afr-mics-harmonised-fls-v1.rds"))


# ── Step 1. My question (Day 3) ──────────────────────────────────────────
# Write your question in one sentence: which children, which skill, which
# comparison. Sketch on paper the chart that would answer it. Who would
# use the answer, and for what?
#
# My question:
# Who would use it:


# ── Step 2. My data (Day 3) ──────────────────────────────────────────────
# Choose your survey or surveys, your children and your indicator.
# - Children: the FLS universe is age 7-14 and FL28 = 1; for numeracy,
#   leave out fl27_shift = 1. If you narrow it (one age, children in
#   school), say so on your chart.
# - Indicator: reading_skill, numeracy_skill, a component, a score, or
#   something you build yourself.
# Look back at: Tutorials 1 and 2, Part 1.

MY_SURVEYS <- c("____")

# My code:



# ── Step 3. The headline, computed and checked (Day 3) ───────────────────
# Compute your headline with the survey design and fsweight. Then check
# it: against the report (tutorials/published_figures.csv for reading
# and numeracy), a UNICEF dashboard, or the same number computed another
# way. With more than one survey, make the clusters unique (Tutorial 3).
# Look back at: Tutorials 1 and 2, Exercise 1.4.

# My code:


# How I checked it, and what I found:


# ── Step 4. Break it down (Day 3) ────────────────────────────────────────
# Break your headline down by the groups that answer your question.
# Show confidence intervals and leave out groups of fewer than 25
# children, as MICS does.
# Look back at: Tutorials 1 and 2, Parts 2 to 4.

# My code:


# Which differences are larger than the confidence intervals? Which
# surprise you?
# My answer:


# ── Step 5. My chart and its caveats (Day 3) ─────────────────────────────
# Make the chart you sketched in Step 1 and save it to project_output_dir.
# Go through the four checks that apply to your comparison (timing in the
# school year, grade and age, language for reading, completion) and put
# the caveats that matter on the chart.
# Look back at: Tutorial 3, and any chart in the tutorials you liked.

# My code:



# ── Step 6. Add a MICS variable, if your question needs one (Day 4) ──────
# Find it, recode it so it means the same in every survey, merge it on
# the right key, check the merge, and keep the FLS universe and fsweight.
# Look back at: Tutorial 4.

# My code:



# ── Step 7. Before I present (Day 5) ─────────────────────────────────────
# Tick each one: [x]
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
