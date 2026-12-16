#-------------------------------------------------------------------
# 01_unzip.R
# Takes the files we need out of the UNICEF download and puts each
# survey in its own short folder:
#   data/raw/unicef/GHA_2017/fs.sav   the selected child aged 5-17
#   data/raw/unicef/GHA_2017/hl.sav   everyone in the household
#   data/raw/unicef/GHA_2017/hh.sav   the household
#
# Before running it, put in data/raw/ either
#   - the bulk download from mics.unicef.org (MICS_Datasets.zip), or
#   - one survey's zip, in a folder named after the survey, e.g.
#     data/raw/unicef/GHA_2017/Ghana MICS6 SPSS Datasets.zip
#
# Only surveys with include = yes on the surveys sheet are taken out.
# A survey that is already unpacked is left alone, so you can run
# this script again after adding a survey.
#-------------------------------------------------------------------

source("scripts/00_setup.R")

files_we_need <- c("fs.sav", "hl.sav", "hh.sav")

already_unpacked <- function(survey) {
  all(file.exists(file.path(unicef_dir, survey, files_we_need)))
}

# Takes fs.sav, hl.sav and hh.sav out of one survey's zip.
unzip_one_survey <- function(survey_zip, survey) {
  folder <- file.path(unicef_dir, survey)
  dir.create(folder, showWarnings = FALSE)
  in_zip <- unzip(survey_zip, list = TRUE)$Name
  wanted <- in_zip[tolower(basename(in_zip)) %in% files_we_need]
  unzip(survey_zip, files = wanted, exdir = folder, junkpaths = TRUE)
  # Some surveys write the names in capitals (FS.sav): make them lower case.
  for (f in list.files(folder, pattern = "\\.sav$", ignore.case = TRUE)) {
    file.rename(file.path(folder, f), file.path(folder, tolower(f)))
  }
}

# ── 1. A zip you put in a survey's own folder ───────────────────────
for (survey in surveys$survey) {
  if (already_unpacked(survey)) next
  own_zip <- list.files(file.path(unicef_dir, survey), pattern = "\\.zip$", full.names = TRUE)
  if (length(own_zip) == 1) unzip_one_survey(own_zip, survey)
}

# ── 2. The bulk download ────────────────────────────────────────────
# Inside MICS_Datasets.zip each survey is a zip of its own, in a folder
# whose name starts with the survey, e.g. GHA_2017_MICS6_v01_M/.
for (bulk_zip in list.files(raw_dir, pattern = "^MICS_Datasets.*\\.zip$", full.names = TRUE)) {
  in_bulk <- unzip(bulk_zip, list = TRUE)$Name
  for (survey in surveys$survey) {
    if (already_unpacked(survey)) next
    survey_zip <- in_bulk[str_detect(in_bulk, paste0("/", survey, "_MICS")) & str_ends(in_bulk, "\\.zip")]
    if (length(survey_zip) == 0) next
    # Unpack to a temporary folder with a short name first: long paths
    # can break unzipping on Windows.
    temp <- tempfile("mics")
    unzip(bulk_zip, files = survey_zip[1], exdir = temp, junkpaths = TRUE)
    unzip_one_survey(list.files(temp, full.names = TRUE)[1], survey)
    unlink(temp, recursive = TRUE)
  }
}

# ── 3. What is there now? ───────────────────────────────────────────
found <- sapply(surveys$survey, already_unpacked)
if (!any(found)) {
  stop("No surveys found. Put MICS_Datasets.zip in data/raw/ first, then run this again.", call. = FALSE)
}
message("Unpacked: ", sum(found), " of ", length(found), " surveys")
if (any(!found)) {
  message("Not found (the next scripts skip them): ", paste(surveys$survey[!found], collapse = ", "))
}
