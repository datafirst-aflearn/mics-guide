#-------------------------------------------------------------------
# workshop_exercises/story2_subdomains.R
# Story 2: Where are the gaps in children's foundational numeracy skills?
#
# The numeracy test has four subdomains: number reading, number
# discrimination, addition and pattern recognition. Here you rebuild
# Story 2 of UNICEF's site:
#   https://unicef-dapm.shinyapps.io/FLS-Unpacking-Numeracy/tasks.html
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
# Stuck? The answers are in solutions/story2_subdomains.R.
#
# What you need: data/final/mics_fls.rds (made by run_all.R).
#-------------------------------------------------------------------

source(here::here("scripts", "00_setup.R"))

fls <- readRDS(file.path(final_dir, "mics_fls.rds"))
count(fls, survey)

# FILL IN: choose your survey from the list above.
MY_SURVEY <- "____"

# The children in the numeracy results: aged 7-14, with a completed interview
# (FL28 = 1), leaving out the children with shifted pattern answers.
children <- fls %>% filter(FL28 == 1, age %in% 7:14, fl27_shift == 0, fsweight > 0)

# ── Exercise 1: the four subdomains ─────────────────────────────────
# number_read, number_dis, number_add and number_patt are each 100 if the
# child answered all questions of that subdomain correctly, and 0 if not.
#
# PREDICT: in your survey, which subdomain will have the highest share of
# children with all its questions correct, and which the lowest?

# FILL IN. pivot_longer() turns the four columns into one, with one row per
# child and subdomain, so one calculation treats all four the same way.
# The weighted mean of a 0 or 100 column is a percentage.
subdomains <- children %>%
  select(survey, fsweight, number_read, number_dis, number_add, number_patt) %>%
  pivot_longer(starts_with("number_"), names_to = "subdomain", values_to = "all_correct") %>%
  group_by(survey, subdomain) %>%
  summarise(percent = ____, .groups = "drop") %>%
  mutate(subdomain = factor(subdomain, levels = c("number_read", "number_dis", "number_add", "number_patt")))

my_subdomains <- subdomains %>% filter(survey == MY_SURVEY) %>% arrange(subdomain)
my_subdomains

# CHECK: compare with Story 2 on your survey's page.

# EXPLAIN: can you say that the subdomain with the lowest share is the
# hardest one for children? Look at how the subdomains differ in your
# questionnaire: the number of questions, and what they ask.

# ── Exercise 2: draw the shape ──────────────────────────────────────
# The site draws the four shares as a spider chart. ggplot2 has no spider
# chart, so this block works out the corners: each subdomain gets a
# direction (top, right, bottom, left), and the higher its share, the
# further its corner is from the centre.
#
# FILL IN: the column that holds the share, in the two lines that use it.
spider <- my_subdomains %>%
  mutate(angle = pi / 2 - (row_number() - 1) * pi / 2,
         x = ____ * cos(angle),
         y = ____ * sin(angle),
         label = c("Number reading", "Number discrimination", "Addition", "Pattern recognition"))

frame <- tibble(x = c(0, 100, 0, -100), y = c(100, 0, -100, 0))   # 100% at the edge

chart_spider <- ggplot(spider, aes(x, y)) +
  geom_polygon(data = frame, fill = NA, colour = "grey80") +
  geom_polygon(fill = "#0077a3", alpha = 0.2, colour = "#0077a3", linewidth = 1) +
  geom_point(colour = "#0077a3", size = 3) +
  geom_text(aes(x = 125 * cos(angle), y = 118 * sin(angle),
                label = paste0(label, "\n", round(percent, 1), "%")), size = 3) +
  coord_equal(xlim = c(-160, 160), ylim = c(-135, 135)) +
  labs(title = "Where are the gaps in children's foundational numeracy skills?",
       subtitle = MY_SURVEY) +
  theme_void()

chart_spider
ggsave(file.path(output_dir, "figures", paste0(MY_SURVEY, "_story2_subdomains.png")),
       chart_spider, width = 7, height = 7, bg = "white")

# ── Exercise 3: how many subdomains does a child answer fully? ──────
# number_read == 100 is TRUE or FALSE, and R counts TRUE as 1, so adding the
# four gives a number from 0 to 4.
# FILL IN the rest of the sum, then the percentage. A percentage is 100 *
# this group / all groups together.
how_many <- children %>%
  mutate(n_subdomains = (number_read == 100) + (number_dis == 100) +
           ____) %>%
  count(survey, n_subdomains, wt = fsweight, name = "weighted_children") %>%
  group_by(survey) %>%
  mutate(percent = ____) %>%
  ungroup()

how_many %>% filter(survey == MY_SURVEY)

# EXPLAIN: what does the row n_subdomains = 4 show? Where have you seen that
# number before? What does the row for 3 add to it?

chart_how_many <- ggplot(how_many, aes(x = percent, y = survey, fill = factor(n_subdomains))) +
  geom_col(position = position_stack(reverse = TRUE)) +
  scale_fill_manual(values = c("#dde8ef", "#bcd9e8", "#7ebdd8", "#2f93c0", "#2e8540")) +
  labs(title = "Number of subdomains with all questions correct",
       x = "Share of children (%)", y = NULL, fill = "Subdomains") +
  theme_minimal()

chart_how_many
ggsave(file.path(output_dir, "figures", paste0(MY_SURVEY, "_story2_how_many.png")),
       chart_how_many, width = 10, height = 7, bg = "white")

# ── If you finish early: the lowest subdomain in each survey ────────
# WRITE: from `subdomains`, keep the lowest row of each survey (group_by()
# and slice_min(percent, n = 1, with_ties = FALSE)), then count how many
# surveys have each subdomain as their lowest, in a table called lowest.
# Nothing is averaged across surveys. Draw it with geom_col().
