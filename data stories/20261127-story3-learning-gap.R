#-------------------------------------------------------------------
# workshop_exercises/story3_learning_gap.R
# Story 3: What do we know about the children who fall short?
#
# This story is only about the children who did not answer all questions
# correctly. How far are they from a full score, and what do they already
# answer correctly? Here you rebuild Story 3 of UNICEF's site:
#   https://unicef-dapm.shinyapps.io/FLS-Unpacking-Numeracy/below.html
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
# Stuck? The answers are in solutions/story3_learning_gap.R.
#
# What you need: data/final/mics_fls.rds (made by run_all.R).
#-------------------------------------------------------------------

source(here::here("scripts", "00_setup.R"))

fls <- readRDS(file.path(final_dir, "mics_fls.rds"))
count(fls, survey)

# FILL IN: choose your survey from the list above.
MY_SURVEY <- "____"

# The children in the numeracy results: aged 7-14, with a completed interview
# (FL28 = 1), leaving out the children with shifted pattern answers. Their
# score is the number of the 21 answers (FL23A to FL27E) with code 1, correct.
# Sierra Leone 2017 counts only the first three pattern questions, so its
# full score is 19.
children <- fls %>%
  filter(FL28 == 1, age %in% 7:14, fl27_shift == 0, fsweight > 0) %>%
  mutate(
    full_score = if_else(survey == "SLE_2017", 19, 21),
    score = if_else(survey == "SLE_2017",
                    rowSums(across(FL23A:FL27C) == 1, na.rm = TRUE),
                    rowSums(across(FL23A:FL27E) == 1, na.rm = TRUE))
  )

# ── Exercise 1: the learning gap ────────────────────────────────────
# The learning gap is how far children who fall short are from a full score:
#   learning gap = full score - the average score of children who fall short
#
# This block gives the average score of the two groups in your survey:
# numbskill = 100 answered all questions correctly, numbskill = 0 did not.
children %>%
  filter(survey == MY_SURVEY) %>%
  group_by(numbskill) %>%
  summarise(average_score = weighted.mean(score, fsweight))

# EXPLAIN: which row do you need for the learning gap? What would go wrong if
# you used the average score of all children instead?

# FILL IN the learning gap for every survey.
fall_short <- children %>% filter(numbskill == ____)

gaps <- fall_short %>%
  group_by(survey) %>%
  summarise(
    average_below = ____,
    full_score    = first(full_score),
    learning_gap  = ____,
    percent_zero  = 100 * weighted.mean(score == 0, fsweight)
  )

gaps %>% filter(survey == MY_SURVEY)

# CHECK: compare the learning gap with Story 3 on your survey's page.

# Each bar is the whole test. Sierra Leone 2017 stays out, as on the site,
# because its test is shorter. FILL IN: where does the blue part end?
chart_gaps <- gaps %>%
  filter(full_score == 21) %>%
  ggplot(aes(y = reorder(survey, -learning_gap))) +
  geom_col(aes(x = 21), fill = "#f9a01b") +
  geom_col(aes(x = ____), fill = "#0077a3") +
  geom_text(aes(x = (average_below + 21) / 2, label = round(learning_gap, 1)), size = 2.8) +
  labs(title = "Learning gap, by survey",
       subtitle = "Blue: average correct answers of children who fall short. Orange: the correct answers missing to reach 21.",
       x = "Questions", y = NULL) +
  theme_minimal()

chart_gaps
ggsave(file.path(output_dir, "figures", paste0(MY_SURVEY, "_story3_learning_gap.png")),
       chart_gaps, width = 10, height = 7, bg = "white")

# ── Exercise 2: what does a score of zero mean? ─────────────────────
# percent_zero above is the share of these children with no correct answer.
# What did they do at the very first question?
fall_short %>%
  filter(survey == MY_SURVEY, score == 0) %>%
  count(FL23A, wt = fsweight, name = "weighted_children") %>%
  mutate(percent = 100 * weighted_children / sum(weighted_children))

# EXPLAIN: code 2 is a wrong answer and code 3 is no attempt. Can you read a
# score of zero as "this child cannot do any of this"? What would you write
# under a chart of zero scores? How is this different from a zero in
# reading, where a child may never have been given a story?

# ── Exercise 3: what do these children answer correctly? ────────────
# PREDICT: among children who fall short, which subdomain will have the
# highest share with all questions correct?

# FILL IN the data to start from: the children who fall short.
subdomains_below <- ____ %>%
  select(survey, fsweight, number_read, number_dis, number_add, number_patt) %>%
  pivot_longer(starts_with("number_"), names_to = "subdomain", values_to = "all_correct") %>%
  group_by(survey, subdomain) %>%
  summarise(percent = weighted.mean(all_correct, fsweight), .groups = "drop") %>%
  mutate(subdomain = factor(subdomain, levels = c("number_read", "number_dis", "number_add", "number_patt")))

chart_below <- subdomains_below %>%
  filter(survey == MY_SURVEY) %>%
  ggplot(aes(x = subdomain, y = percent)) +
  geom_col(fill = "#0077a3") +
  geom_text(aes(label = paste0(round(percent, 1), "%")), vjust = -0.5) +
  ylim(0, 100) +
  labs(title = "What do we know about the children who fall short?",
       subtitle = paste(MY_SURVEY, "- share with all questions correct in each subdomain"),
       x = NULL, y = "Share of children who fall short (%)") +
  theme_minimal()

chart_below
ggsave(file.path(output_dir, "figures", paste0(MY_SURVEY, "_story3_children_who_fall_short.png")),
       chart_below, width = 7, height = 5, bg = "white")

# EXPLAIN: what does this chart add to the learning gap? Write one sentence
# that says what these children already answer correctly.

# ── If you finish early: zero scores in every survey ────────────────
# WRITE: draw one bar per survey with percent_zero from `gaps`, sorted with
# reorder(survey, percent_zero).
