#-------------------------------------------------------------------
# run_all.R
# Runs the whole workflow, from the download to the analysis file
# data/final/afr-mics-harmonised-fls-v1 (.rds for R, .dta for Stata).
# Open aflearn-mics.Rproj first, then click "Source" on this file.
#
# You can also open the scripts one by one and run them in order,
# which is the best way to see what each step does.
#-------------------------------------------------------------------

scripts <- c(
  "scripts/00_setup.R",
  "scripts/01_unzip.R",                # take the files out of the download
  "scripts/02_prepare_background.R",   # background variables, one name for all surveys
  "scripts/03_prepare_fls.R",          # the reading stories and numeracy answers
  "scripts/04_compute_fls.R",          # foundational reading and numeracy
  "scripts/05_reading_status.R"        # a reading result cascade
)

for (script in scripts) {
  message("\n=== ", script, " ===")
  source(here::here(script))
}
