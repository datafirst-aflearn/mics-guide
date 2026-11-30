# Tutorials

The guided tutorials of the course. Each one reads the analysis file in `data/final/`
(made by `run_all.R`) and saves its figures in `tutorials/outputs/`.

| When | Script | What you do |
|---|---|---|
| Day 2, 09:45-11:45 | `01_numeracy.R` | Compute foundational numeracy yourself and check it against the workflow and the report; the score and its distribution; numeracy by age, grade, wealth and mother's education, with a chart; the four tasks. The figures follow UNICEF's *Unpacking foundational numeracy* |
| Day 2, 13:45-15:15 | `02_reading.R` | Compute foundational reading yourself and check it; reading by age, grade, wealth and mother's education; the parts of reading by grade, wealth, mother's education, area or sex |
| Day 3, 09:30-10:30 | `03_comparing_countries.R` | Reading and numeracy for a set of countries side by side; check each comparison for timing, completion, language and grade by age; put the caveats on the chart |
| Day 4, 09:45-10:30 | `04_adding_mics_variables.R` | Add functional difficulty through the crosswalk; merge child labour from `fs.sav` and check the merge; reading and numeracy by the new variable |

How to work: open `aflearn-mics.Rproj`, open a tutorial and run one block at a time
(Ctrl+Enter). Replace each `____` (FILL IN) and discuss the EXPLAIN questions with your
neighbour. The answers are in `solutions/`.

`published_figures.csv` holds each survey's reading and numeracy figures from its Survey
Findings Report (Tables LN.4.1 and LN.4.2), for the CHECK steps.
