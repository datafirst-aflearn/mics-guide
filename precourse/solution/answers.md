# Pre-course assignment: answers (facilitators only)

For the people who hand in the assignment to skip the session (Route 2). Everyone has the
same data, so everyone gets the same answers.

| Question | Answer |
| --- | --- |
| 1. How many children are in the table? | 21 |
| 2. How many children have a score of at least 18? | 5 |
| 3. Which child in Grade 6 has the highest score? | Child 9 (score 20) |
| 4. Average score in each country | 10 in Country A, 18.1 in Country B |
| 5. Which score cannot be right? | Child 14, with 99: the story has only 20 words. In surveys, 99 is often a code for "no answer" |
| 6. Which answers change? | Question 1: 20 children. Question 2: 4 children. Question 4: 10 in both countries. Question 3 stays the same |
| 7. Do children in the two countries read equally well? | No: the averages are the same, but in Country A the scores are very low (0 to 3) or very high (17 to 20), and in Country B all are around the average (7 to 13) |
| 8. Does the grade explain it? | No: in Country A both grades have very low and very high scores. The sentences and the next question are open: see the filled-in script for an example |

## Marking

Each participant sends two files with their name in the file names: `precourse_yourname.R`
(name on the first line, answers in it) and `precourse_yourname.png` (a screenshot of RStudio).

- **Can skip the session:** the script runs; Questions 1 to 6 are right; Question 7 says that
  the same average hides a different spread; Question 8 has sentences that fit the data; the
  screenshot shows R 4.4 or newer, RStudio 2026.11 or newer, and a chart with their name.
- **Joins the session:** anything else, or nothing sent.

Common near misses:

- Question 2 with `>` instead of `>=` gives 3 (and 2 in Question 6).
- The 99 was taken out already in Part B: then Questions 1, 2 and 4 show 20, 4 and 10 from the
  start. That is fine, if Question 5 explains it.
- Question 4 without `group_by()` gives one row for all children: check for the two countries.
- Question 8 with "children in Country A read worse": the averages are the same, so ask which
  children.

Different code with the same result is fine.

To check that a script runs, put it in a folder with `reading_scores.xlsx`, open it in
RStudio, restart R, and choose Source with Echo.
