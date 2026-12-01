#-------------------------------------------------------------------
# project/own_project.R                 Days 3 to 5
# My project: ____
# Name: ____
#
# Your own analysis: your question, your surveys, your children, your
# indicator, your chart. Use anything from the tutorials, and organise
# this script however suits you. It reads data/final/ and saves to
# project/outputs/ (project_output_dir).
#-------------------------------------------------------------------

source("scripts/00_setup.R")
library(srvyr)
options(survey.lonely.psu = "adjust")

fls <- readRDS(file.path(final_dir, "afr-mics-harmonised-fls-v1.rds"))

# My question:



# ── Before I present (Day 5) ─────────────────────────────────────────────
# [ ] It runs from a clean start: restart R (Session > Restart R), then
#     click Source. It runs to the end with no errors.
# [ ] The chart says who the children are: ages, surveys and years.
# [ ] The caveats are on the chart, not only in what you say.
# [ ] Confidence intervals are shown, and groups of fewer than 25
#     children are left out.
# [ ] The result is checked against the report or another source.
# [ ] Five minutes: your question, your chart, one finding, one caveat.
