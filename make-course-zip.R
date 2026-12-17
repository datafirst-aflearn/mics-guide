# Builds docs/aflearn-mics.zip: the course folder participants download.
# render-site.R runs this, so the download on the site always matches the
# scripts in the repo. Run it from the mics-guide project root.
#
# The zip holds the aflearn-mics/ folder without any data or outputs:
# participants download the MICS surveys with their own UNICEF account.
# It also leaves out what is for facilitators: the solutions (released after
# each tutorial) and review comments. The pre-course is not in the zip either:
# it has its own folder, precourse/, and is sent by email.

if (!dir.exists("aflearn-mics")) stop("Run this script from the mics-guide project root.")

build <- file.path(tempfile("course"), "aflearn-mics")
dir.create(build, recursive = TRUE)

# Everything in aflearn-mics/ except data, outputs, solutions, review comments
# and RStudio's own files.
files <- list.files("aflearn-mics", recursive = TRUE, all.files = TRUE)
skip <- grepl("^data/|(^|/)outputs/|(^|/)solutions?/|(^|/)review/|^\\.Rproj\\.user/|\\.Rhistory$|(^|/)~\\$|\\.html$|_files/|Rplots\\.pdf$", files)
for (f in files[!skip]) {
  dir.create(file.path(build, dirname(f)), recursive = TRUE, showWarnings = FALSE)
  file.copy(file.path("aflearn-mics", f), file.path(build, f))
}

# An empty data/raw/ with a note, so participants see where the download goes.
dir.create(file.path(build, "data", "raw"), recursive = TRUE)
file.copy("aflearn-mics/data/raw/PUT_MICS_DATASETS_ZIP_HERE.txt", file.path(build, "data", "raw"))

dir.create("docs", showWarnings = FALSE)
zip_file <- file.path(normalizePath("docs"), "aflearn-mics.zip")
unlink(zip_file)
zip::zip(zip_file, files = "aflearn-mics", root = dirname(build), mode = "mirror")
unlink(dirname(build), recursive = TRUE)
message("Wrote docs/aflearn-mics.zip (", length(files[!skip]), " files)")
