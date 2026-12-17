# Before the course: R session and assignment (version 3)

We run a pre-course R session, so that everyone starts the course at the same level and we
do not spend course time on the basics of R. This folder is for facilitators. It is outside
`aflearn-mics/`, the folder participants download, so send the files below by email.

Everyone tries the assignment before the session. Participants choose a route:

- **Route 1, join the session:** new to R or not sure. They install everything (Part A), try
  Parts B and C as far as they get, and hand in nothing. In the session we go through it
  together.
- **Route 2, hand in the assignment:** experienced in R. They send two files, and can skip
  the session if it is right.

| When | File | What it is |
| --- | --- | --- |
| Send before the session | `Before the course - getting started with R.docx` / `.pdf` | The instructions: installing, the steps, and how to hand in. Participants make their own script |
| | `reading_scores.xlsx` | The data: 21 made-up children in two countries |
| Use in the session | `precourse_session.R` | The script with blanks, to fill in together. Do not send it before the session |
| Send after the session | `solution/precourse_session_solutions.R` | The filled-in script, with the answers and an explanation of each step |
| Do not send | `solution/answers.md` | The answers, and how to mark Route 2 |

The document and the two scripts use the same step numbers (B3 to C3) and the same eight
questions.

- **Part B, the basics:** loading an Excel file, the pipe, `filter()`, `arrange()`,
  `group_by()`, `summarise()` and `ggplot()`.
- **Part C, what does it mean:** two conclusions that look right and are not. First, child 14
  has a score of 99, the code for "no answer", so Country B looks much better than it is
  (C1). Without it, both averages are 10, but the children behind them are very different
  (C2 and C3).
- **Do not give away the 99 in Part B.** Participants find it themselves in Step C1.
- **In the session:** open `precourse_session.R` on the shared screen and fill it in while
  participants do the same. Keep the filled-in script open next to it.
- **Still to set up:** the date of the session and the deadline for Route 2, both in the email.
- **To edit:** change the document in Word and save it as PDF too. If you change a step,
  change it in the document and in both scripts.

`old_version/` holds version 2, with the data typed in the script. It is not used any more.
