#-------------------------------------------------------------------
# project/own_project.R                 Days 3 to 5
# My project: ____
# Name: ____
#
# Your own analysis: your question, your surveys, your children, your
# indicator, your chart. Use anything from the tutorials, and organise
# this script however suits you. It reads data/final/ and saves to
# project/outputs/ (project_output_dir).
#
# A comment line that ends in ---- starts a section, like a chunk in
# the tutorials. Ctrl+Alt+T runs the section you are in; the outline
# button (top right) lists them. Add as many as you need.
#-------------------------------------------------------------------

# My question ----
# Before you write code, answer these in a line each:
# 1. My question: what do I want to know?
# 2. Which surveys, and can I compare them? (Tutorial 3, Part 2)
# 3. Which children: which ages, and who is counted?
# 4. Which indicator: the share with the skills, the score or a component?
# 5. Which chart, and by which group?


# Load the data ----
source("scripts/00_setup.R")
library(srvyr)
options(survey.lonely.psu = "adjust")

fls <- readRDS(file.path(final_dir, "afr-mics-harmonised-fls-v1.rds"))

# The basics ----
# Your surveys, your children and the survey design. Copy them from
# Tutorial 3: Exercise 1.1 (from MY_COUNTRIES <- on) and Exercise 1.2.
# Tutorial 3, Exercise 4.1 walks you through it.


# My analysis ----



# Before I present (Day 5) ----
# [ ] It runs from a clean start: restart R (Session > Restart R), then
#     click Source. It runs to the end with no errors.
# [ ] The chart says who the children are: ages, surveys and years.
# [ ] The caveats are on the chart, not only in what you say.
# [ ] Confidence intervals are shown, and groups of fewer than 25
#     children are left out.
# [ ] The result is checked against the report or another source.
# [ ] Five minutes: your question, your chart, one finding, one caveat.
