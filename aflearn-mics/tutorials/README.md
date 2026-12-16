# Tutorials

The guided tutorials of the course, one R Markdown file for each tutorial slot in the
timetable. Each runs on its own: it starts with a **Setup** chunk that loads the packages
and reads the analysis file in `data/final/` (made by `run_all.R` on Day 1). Charts are
saved in `tutorials/outputs/`.

| When | File | Parts |
|---|---|---|
| Day 2, morning | `01_numeracy.Rmd` | 1. Compute numeracy yourself, and check it · 2. The numeracy score: distribution, learning gap · 3. What children can and cannot do: the tasks and the 21 questions · 4. Wealth, school and numeracy |
| Day 2, afternoon | `02_reading.Rmd` | 1. Compute reading yourself, and check it · 2. Reading the words and understanding the story · 3. Where do children stop? · 4. Reading, school and children's lives |
| Day 3, morning | `03_comparing_countries.Rmd` | 1. Reading and numeracy side by side · 2. Check each comparison: timing, grade and age, language (reading), completion · 3. The caveats on the chart |
| Day 4, morning | `04_adding_mics_variables.Rmd` | 1. The crosswalk · 2. Add a variable with one row · 3. Reading and numeracy by the new variable · 4. The same steps for child labour |
| Days 3 to 5 | `../project/own_project.R` | Your own analysis, and the checks before you present |

## How to work

1. Open `aflearn-mics.Rproj`, then the tutorial.
2. Run the grey code boxes (chunks) one at a time, in order: the green arrow at the top
   right of a chunk, or Ctrl+Shift+Enter.
3. Exercises are numbered by part: Exercise 2.3 is the third exercise of Part 2. Each
   has up to three kinds of step:
   - **Fill in**: replace each `____` in the chunk, then run it.
   - **Check**: compare your result with the one given.
   - **Discuss**: talk it over with your neighbour, then write your answer under
     *Your answer*.
4. When every blank is filled in, click **Knit**: the report is saved in
   `tutorials/outputs/`.

The solutions are released after each tutorial.

`published_figures.csv` holds each survey's reading and numeracy figures from its Survey
Findings Report (Tables LN.4.1 and LN.4.2), for the validation exercises, with a note
where the workflow is known to differ from the report.
