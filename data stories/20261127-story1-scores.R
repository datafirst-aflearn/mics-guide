#-------------------------------------------------------------------
# workshop_exercises/story1_scores.R
# Story 1: How close are children to a full score?
#
# MICS presents foundational numeracy through one indicator: the share of
# children aged 7-14 who answer all questions of the test correctly. The
# same test records how many questions each child answered. Here you turn
# the answers into a score, and rebuild Story 1 of UNICEF's site:
#   https://unicef-dapm.shinyapps.io/FLS-Unpacking-Numeracy/results.html
#
# Run one block at a time (Ctrl+Enter), not Source. A block gives an
# error until its blanks are filled. Each task says what is asked:
#   PREDICT   write your guess as a comment BEFORE you run the block
#   FILL IN   replace each ____
#   WRITE     write the code yourself, from the steps given
#   EXPLAIN   discuss with your neighbour, then write a sentence or two
#   CHECK     compare with your survey on the site:
#             .../FLS-Unpacking-Numeracy/country.html?survey=GHA_2017
#             (write your own survey at the end of the link)
# Stuck? The answers are in solutions/story1_scores.R.
#
# What you need: data/final/mics_fls.rds (made by run_all.R).
#-------------------------------------------------------------------

source(here::here("scripts", "00_setup.R"))

fls <- readRDS(file.path(final_dir, "mics_fls.rds"))
count(fls, survey)

# FILL IN: choose your survey from the list above.
MY_SURVEY <- "____"

# ── Exercise 1: who is in the results? ──────────────────────────────
# The numeracy results are for children aged 7-14 whose own interview was
# completed (FL28 = 1). In three surveys the practice answer was typed into
# the pattern questions for some children, and MICS leaves those children
# out (fl27_shift = 1). A child with no weight cannot count either.
children <- fls %>% filter(FL28 == 1, age %in% 7:14, fl27_shift == 0, fsweight > 0)

nrow(fls)
nrow(children)

# EXPLAIN: run this block. What do the other codes of FL28 tell you? Why do
# these children have no numeracy result?
fls %>% filter(survey == MY_SURVEY) %>% count(FL28, FL28_label)

# ── Exercise 2: count each child's correct answers ──────────────────
# Open the numeracy part of your questionnaire. The file keeps the 21
# answers, FL23A to FL27E: 1 = correct, 2 = incorrect, 3 = no attempt,
# 7 = inconsistent. The line for number reading reads like this:
#   across(FL23A:FL23F)  the columns from FL23A to FL23F
#   == 1                 is the answer correct? (TRUE or FALSE)
#   rowSums(...)         count the TRUEs for each child
#   na.rm = TRUE         an empty answer is not a correct answer
#
# WRITE the two missing lines, for number discrimination (FL24) and
# addition (FL25), then add the four parts up.

children <- children %>%
  mutate(
    score_read = rowSums(across(FL23A:FL23F) == 1, na.rm = TRUE),
    # score_dis = ...
    # score_add = ...
    score_patt = if_else(survey == "SLE_2017",
                         rowSums(across(FL27A:FL27C) == 1, na.rm = TRUE),
                         rowSums(across(FL27A:FL27E) == 1, na.rm = TRUE)),
    score      = ____,
    full_score = if_else(survey == "SLE_2017", 19, 21)
  )

# CHECK: this table must have two rows only: all_correct FALSE with
# numbskill 0, and all_correct TRUE with numbskill 100.
children %>% count(all_correct = score == full_score, numbskill)

# EXPLAIN: Sierra Leone 2017 is treated differently above. Why can you
# not compare its average score directly with the others? What would you
# calculate instead?

# ── Exercise 3: the average score ───────────────────────────────────
# FILL IN. numbskill is 0 or 100, so its weighted mean is a percentage.
overview <- children %>%
  group_by(survey) %>%
  summarise(
    share_all_correct = weighted.mean(numbskill, ____),
    average_score     = ____,
    full_score        = first(full_score)
  )

overview %>% filter(survey == MY_SURVEY)
my_full <- overview %>% filter(survey == MY_SURVEY) %>% pull(full_score)

# CHECK: compare both numbers with your survey on the site.

# EXPLAIN: run this block. Why is the plain mean not the same as the
# weighted one? Which of the two describes the children of the country?
children %>%
  filter(survey == MY_SURVEY) %>%
  summarise(plain_mean = mean(score), weighted_mean = weighted.mean(score, fsweight))

# ── Exercise 4: how are children spread over the scores? ────────────
# PREDICT: sketch on paper what you expect the bars to look like, from 0
# correct to a full score. Where are the peaks?

# FILL IN. count(..., wt = fsweight) adds up the weights, so it gives the
# weighted number of children at each score.
scores <- children %>%
  count(survey, score, wt = fsweight, name = "weighted_children") %>%
  group_by(survey) %>%
  mutate(percent = ____) %>%
  ungroup()

# FILL IN: the score along the bottom, the percent up the side.
chart_scores <- scores %>%
  filter(survey == MY_SURVEY) %>%
  ggplot(aes(x = ____, y = ____, fill = score == my_full)) +
  geom_col() +
  scale_fill_manual(values = c("#0077a3", "#2e8540"), guide = "none") +
  labs(title = paste("How close are children to a full score?", MY_SURVEY),
       x = "Questions answered correctly", y = "Share of children (%)") +
  theme_minimal()

chart_scores
ggsave(file.path(output_dir, "figures", paste0(MY_SURVEY, "_story1_scores.png")),
       chart_scores, width = 8, height = 5, bg = "white")

# EXPLAIN: how close was your sketch? From the chart or from `scores`, what
# share of children are one question short of a full score? What would you
# miss if you only had the green bar?

# ── Exercise 5: two surveys with a similar share ────────────────────
# One dot per survey, yours in orange. Only surveys with the same test
# length can be compared in questions.
same_test <- overview %>% filter(full_score == 21)

ggplot(same_test, aes(x = share_all_correct, y = average_score)) +
  geom_point(colour = "#0077a3", size = 3) +
  geom_point(data = filter(same_test, survey == MY_SURVEY), colour = "#f9a01b", size = 5) +
  labs(x = "Share demonstrating foundational numeracy skills (%)",
       y = "Average score (questions correct, of 21)") +
  theme_minimal()

# Look at `overview` (View(overview), or arrange() it). Find a survey with
# about the same share_all_correct as yours but a different average_score.
# The site's example is Chad 2019 and Togo 2017.

# FILL IN: the survey you chose. Then write what goes in facet_wrap(), which
# draws one small chart for each value of a column.
MY_PAIR <- c(MY_SURVEY, "____")

chart_pair <- scores %>%
  filter(survey %in% MY_PAIR) %>%
  left_join(select(overview, survey, full_score), by = "survey") %>%
  ggplot(aes(x = score, y = percent, fill = score == full_score)) +
  geom_col() +
  facet_wrap(~ ____) +
  scale_fill_manual(values = c("#0077a3", "#2e8540"), guide = "none") +
  labs(title = "Two surveys with a similar share of children at a full score",
       x = "Questions answered correctly", y = "Share of children (%)") +
  theme_minimal()

chart_pair
ggsave(file.path(output_dir, "figures", paste0(MY_SURVEY, "_story1_two_surveys.png")),
       chart_pair, width = 10, height = 4.5, bg = "white")

# EXPLAIN: write the sentence for this chart the way the site does: the
# idea first, then "For example, ...". Describe what you see, without saying
# that one survey is better than the other.

# ── If you finish early: score groups ───────────────────────────────
# WRITE: use case_when() to make a column `group` with: None correct, 1-5,
# 6-10, 11-15, 16 or more, All correct. A full score goes in All correct in
# every survey. Make the percentages as in Exercise 4, in a table called
# score_groups, and draw one stacked bar per survey with geom_col(), fill = group.
