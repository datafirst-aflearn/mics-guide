# Pre-course assignment: answers (facilitators only)

For the people who hand in the assignment to skip the session (Route 2). The data is made up
and typed in the script, so everyone gets the same answers.

| Question | Answer |
| --- | --- |
| 1. How many children are in the table? | 12 |
| 2. How many children have a score of at least 18? | 3 |
| 3. Which child in Grade 3 has the highest score? | Child 5 (score 19) |
| 4. Average score in each country | 10 in both countries |
| 5. What was the mistake? | `=` instead of `==` |
| 6. Do children in the two countries read equally well? | No: the averages are the same, but in Country A the scores are very low (0 to 2) or very high (18 to 20), and in Country B all are around the average (7 to 13) |

## Marking

Each participant sends two files with their name in the file names: `precourse_yourname.R`
(name on the first line, answers in it) and `precourse_yourname.png` (a screenshot of RStudio).

- **Can skip the session:** the script runs; Questions 1 to 5 are right; Question 6 says that
  the same average hides a different spread; the screenshot shows R 4.4 or newer, RStudio 2026.11 or newer,
  and the chart with their name.
- **Joins the session:** anything else, or nothing sent.

Common near misses: Question 2 with `>` instead of `>=` gives 2. Question 4 without
`group_by()` also gives 10, but in one row for all children: check for the two countries. Different code with the same result is fine.

To check a script runs, open it in RStudio, restart R, and Source with Echo.
