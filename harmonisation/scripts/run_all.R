#-------------------------------------------------------------------
# run_all.R
# Runs everything, from the download to a first table and chart.
# Open mics_fls.Rproj first, then click "Source" on this file.
#
# You can also open the scripts one by one and run them in order,
# which is the best way to see what each step does.
#-------------------------------------------------------------------

scripts <- c(
  "scripts/01_unzip.R",                # take the files out of the download
  "scripts/02_prepare_background.R",   # background variables, one name for all surveys
  "scripts/03_prepare_fls.R",          # the reading stories and numeracy answers
  "scripts/04_compute_fls.R"           # foundational reading and numeracy
  # "scripts/analysis/01_first_look.R"  # a first table and chart in outputs/
)

for (script in scripts) {
  message("\n=== ", script, " ===")
  source(here::here(script))
}
