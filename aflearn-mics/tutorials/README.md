# Tutorials

The guided tutorials of the course, one R Markdown file for each tutorial slot in the
timetable. Each runs on its own: it starts with a **Setup** chunk that loads the packages
and reads the analysis file in `data/final/` (made by `run_all.R` on Day 1). Charts are
saved in `tutorials/outputs/`.

| When | File | Parts |
|---|---|---|
| Day 2, morning | `01_numeracy.Rmd` | 1. Compute the indicator, and compare it with the Survey Findings Report · 2. Unpack it: the score, the four sub-domains, the 21 questions · 3. Numeracy, school and wealth · Bonus: a regression |
| Day 2, afternoon | `02_reading.Rmd` | 1. The reading module in your country: method, stories, languages, who was offered a story · 2. Compute the indicator · 3. Where do children stop? · 4. Reading, school and language · Bonus: a regression |
| Day 3, morning | `03_comparing_countries.Rmd` | 1. Side by side · 2. Behind the number: the scores, and where children stop in reading · 3. Four checks: timing, school and grade, language, completion · 4. Compare like with like, and write the caveats · 5. From notebook to script · Bonus: a regression |
| Day 4, morning | `04_adding_mics_variables.Rmd` | 1. The crosswalk · 2. Add a variable with one row · 3. From a drawing to a chart, with the help of AI · 4. On your own: child labour |
| Days 3 to 5 | `../project/own_project.R` | Your own analysis, and the checks before you present |

## How to work

1. Open `aflearn-mics.Rproj`, then the tutorial.
2. Run the grey code boxes (chunks) one at a time, in order: the green arrow at the top
   right of a chunk, or Ctrl+Shift+Enter.
3. Exercises are numbered by part: Exercise 2.3 is the third exercise of Part 2. Each
   has up to three kinds of step:
   - **Fill in**: replace each `____` in the chunk, or write the code in an empty box, then
     run it.
   - **Check**: compare your result with the one given.
   - **Discuss**: talk it over with your neighbour, then write your answer under
     *Your answer*.
4. When every blank is filled in, click **Knit**: the report is saved in
   `tutorials/outputs/`.

The tutorials get harder step by step: Tutorial 1 has small blanks, later ones have more
empty boxes, with hints that point to the exercise where you did the same before.

The solutions are released after each tutorial.
