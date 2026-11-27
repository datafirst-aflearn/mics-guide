#-------------------------------------------------------------------
# 00_setup.R
# Loads the packages, sets the folder paths and reads the crosswalk.
# Every other script runs this one first, so you never need setwd().
#
# Open mics_fls.Rproj before running anything: RStudio then starts in
# the project folder, and here() builds every path from that folder.
#-------------------------------------------------------------------

# ── Packages ────────────────────────────────────────────────────────
# Installs a package only if it is not there yet 
packages = c("tidyverse", "haven", "here", "readxl", "srvyr", "patchwork", "openxlsx")
for (p in packages) {
  if (!requireNamespace(p, quietly = TRUE)) install.packages(p)
}
library(tidyverse)   # data handling 
library(haven)       # reading SPSS (.sav) files and Stata (.dta) files
library(here)        # paths that start from the project folder

# ── Folders ─────────────────────────────────────────────────────────
raw_dir          = here("data", "raw")             # your download (never changed)
crosswalk_dir    = here("crosswalk")
unicef_dir       = here("data", "raw", "unicef")   # one folder per survey (01)
final_dir        = here("data", "final")           # the analysis file (04)
output_dir       = here("outputs")                 # your tables and figures

for (folder in c(unicef_dir, final_dir, crosswalk_dir, 
                 file.path(output_dir, "tables"), file.path(output_dir, "figures"))) {
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
}

# ── The crosswalk ───────────────────────────────────────────────────
# crosswalk/crosswalk.xlsx tells the scripts what to do for each survey.
# Its first sheet (read_me) explains the other sheets.
crosswalk <- here("crosswalk", "crosswalk.xlsx")
surveys   <- readxl::read_excel(crosswalk, sheet = "surveys") |> filter(include == "yes")
variables <- readxl::read_excel(crosswalk, sheet = "variables")
level_map <- readxl::read_excel(crosswalk, sheet = "level_map")
stories   <- readxl::read_excel(crosswalk, sheet = "stories")
questions <- readxl::read_excel(crosswalk, sheet = "questions")
derived   <- readxl::read_excel(crosswalk, sheet = "derived")

# ── Two small helpers ───────────────────────────────────────────────

# SPSS files store answers with labels ("1 = Yes"). as_number() keeps
# only the number, which is what we calculate with.
as_number <- function(x) as.numeric(zap_labels(x))

# get_variable() reads one MICS variable from a file.
#   - The name may be written in capitals or not (FL9 or fl9): both work.
#   - "A>B" means: take A, and use B where A is empty.
#   - "A|B" means: yes if any of them is yes. 1 = Yes is the smallest code,
#     so the smallest code across the columns is kept.
#   - "none" means this survey did not collect it.
#   - If the survey does not have the variable, it returns an empty column.

get_variable <- function(data, name) {
  if (is.na(name) || !nzchar(name) || identical(name, "none")) {
    return(rep(NA_real_, nrow(data)))
  }
  if (grepl("|", name, fixed = TRUE)) {
    parts <- str_split(name, "\\|")[[1]]
    cols <- lapply(parts, function(part) get_variable(data, part))
    result <- suppressWarnings(do.call(pmin, c(cols, list(na.rm = TRUE))))
    result[is.infinite(result)] <- NA_real_
    return(result)
  }
  names_to_try <- str_split(name, ">")[[1]]
  result <- rep(NA_real_, nrow(data))
  for (one_name in names_to_try) {
    column <- match(tolower(one_name), tolower(names(data)))
    if (is.na(column)) next
    values <- as_number(data[[column]])
    result[is.na(result)] <- values[is.na(result)]
  }
  result
}

# Attach the labels written on the variables sheet and the derived sheet.
# value_labels is one of:
#   "1=Yes; 2=No"  codes that mean the same thing in every survey
#   "survey"       each survey keeps its own codes; 02_prepare_background.R
#                  labels those, so this function leaves them as they are
#   "level_map"    harmonised codes, labelled from the level_map sheet
#   blank          no value labels
# The name column is "new_name" on the variables sheet and "variable" on
# the derived sheet.

apply_spec_labels <- function(data, spec) {
  name_col <- if ("new_name" %in% names(spec)) "new_name" else "variable"
  for (i in seq_len(nrow(spec))) {
    v <- spec[[name_col]][i]
    if (!v %in% names(data)) next
    vl <- spec$value_labels[i]
    if (!is.na(vl) && vl == "level_map") {
      stem <- sub("_h$", "", v)
      pairs <- unique(level_map[level_map$variable == stem, c("code_h", "label_h")])
      pairs <- pairs[!is.na(pairs$code_h) & !duplicated(pairs$code_h), ]
      data[[v]] <- labelled(data[[v]], labels = set_names(pairs$code_h, pairs$label_h))
    } else if (!is.na(vl) && grepl("=", vl, fixed = TRUE)) {
      pairs <- str_split_fixed(str_split(vl, ";\\s*")[[1]], "=", 2)
      data[[v]] <- labelled(data[[v]], labels = set_names(as.numeric(pairs[, 1]), pairs[, 2]))
    }
    if (!is.na(spec$label[i])) attr(data[[v]], "label") <- spec$label[i]
  }
  data
}
