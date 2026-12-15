# aflearn-mics: the course folder

This is the folder you work in during the whole course. It turns the MICS surveys you
download from UNICEF into one analysis file, `afr-mics-harmonised-fls-v1`, with a row for
every selected child aged 5–17: their background and their foundational reading and
numeracy results, computed the way MICS publishes them. The tutorials and your own
project then work from that file.

**No survey data is on GitHub or in this folder's download.** UNICEF shares the MICS
microdata with registered users, so you download the surveys with your own account.
Everything made from them stays on your computer.

## Getting started

You need R and **RStudio 2026.11 or newer** (<https://posit.co/download/rstudio-desktop/>).
In older versions, the Visual editor jumps to the top of the file and can skip chunks when
you run the tutorials.

1. **Download the course folder** from the course site
   (<https://datafirst-aflearn.github.io/mics-guide/aflearn-mics.zip>) and unzip it to a
   short path, for example `C:/aflearn-mics/`. Long paths can break unzipping on Windows.
2. **Download the surveys.** Make a free account on <https://mics.unicef.org/> and log in.
   On <https://mics.unicef.org/surveys> filter: *Round* = MICS6, *Region* = the African
   regions, *Data type* = MICS, *Status* = Completed. Check the list against the `surveys`
   sheet of `crosswalk/crosswalk.xlsx` (19 surveys), then click **Download MICS datasets**.
3. **Put `MICS_Datasets.zip`, as it is, in `data/raw/`.**
4. **Open `aflearn-mics.Rproj`.** RStudio starts in this folder, so every script finds its
   files and you never need `setwd()`.
5. **Open `run_all.R` and click Source.** The first run installs the packages it needs.

You do not need every survey: the scripts work with whatever is in the download and say
which surveys they skipped. To start with one country, put that survey's own zip in a
folder named after it, for example `data/raw/unicef/GHA_2017/`.

## The folders

```text
aflearn-mics/
├── aflearn-mics.Rproj          open this first
├── run_all.R                   runs the workflow, from the download to the analysis file
├── crosswalk/
│   └── crosswalk.xlsx          what to do for each survey
├── scripts/                    the workflow, one step per script
│   ├── 00_setup.R              packages, folders, crosswalk; every script here runs it first
│   ├── 01_unzip.R              takes fs.sav, hl.sav and hh.sav out of the download
│   ├── 02_prepare_background.R background variables under one name
│   ├── 03_prepare_fls.R        the reading stories and numeracy answers in one shape
│   ├── 04_compute_fls.R        foundational reading and numeracy
│   └── 05_reading_status.R     the reading status cascade
├── tutorials/                  the guided tutorials (Days 2 to 4), one .Rmd each
│   └── outputs/                their tables, figures and knitted reports
├── project/                    your own project
│   ├── own_project.R           a start for your own analysis
│   └── outputs/                its tables and figures
└── data/                       on your computer only
    ├── raw/                    your download; the scripts never change it
    │   └── unicef/             one folder per survey (step 1)
    ├── intermediate/           prepared files (steps 2 and 3)
    └── final/                  afr-mics-harmonised-fls-v1.rds and .dta: analyse these
```

Two rules keep it tidy:

- **Tutorials and your project read `data/final/` and write only to their own `outputs/`.**
  Each one loads its own packages and data, so you can open and run it on its own.
- **To add a variable, add a row to the crosswalk and run `run_all.R` again**, rather
  than editing the analysis file.
