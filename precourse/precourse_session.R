#-------------------------------------------------------------------
# Pre-course R session
# Name: ____
#
# We fill in this script together in the session. Replace each ____ and run
# the code. Did you try Parts B and C at home? Keep your own script open next
# to this one, and compare.
#
# How to run code: put the cursor on a line and press Ctrl+Enter
# (Cmd+Return on a Mac). R runs the whole step the line belongs to.
# Results show in the Console, charts in the Plots pane.
#
# A line that starts with # is a comment. R skips it: it is a note for you.
# A comment that ends in ---- starts a section. The outline button (top
# right of this script) lists them all.
#
# The steps have the same numbers as in the document "Before the course".
#-------------------------------------------------------------------


# B3. Load the packages and the data ----

# A package adds functions to R. You install it once, but you load it
# every time you start R.
library(tidyverse)   # tables and charts
library(readxl)      # read_excel(), to read Excel files

# Read the Excel file, and save it under the name children.
# Read the arrow <- as "is now".
children <- read_excel("____")

# The data is made up: children from two countries read a story of 20 words
# aloud. The columns:
#   child     the number of the child
#   country   Country A or Country B
#   grade     3 or 6
#   score     the number of words read correctly, from 0 to 20


# B4. Look at the data ----

# Always look before you calculate. Type the name of the table:
children

# Each row is one child. How many rows are there?
nrow(____)

# Question 1: how many children are in the table?
#

# How many children are there in each country, and in each grade?
children %>% count(country, grade)


# B5. Keep some rows: filter() ----

# filter() keeps the rows for which the condition is true.
country_a <- filter(children, country == "Country A")
nrow(country_a)

# In MICS, a child reads a story well enough when at least 90% of the words
# are correct. Here that is 18 of the 20 words. Keep these children.
good_readers <- filter(children, score ____ 18)
nrow(good_readers)

# Question 2: how many children have a score of at least 18?
#

# Conditions you will use a lot:
#   grade == 3                           is equal to 3 (two equals signs!)
#   grade != 3                           is not equal to 3
#   score > 18                           more than 18
#   score >= 18                          18 or more
#   grade == 3, country == "Country A"   both are true


# B6. Put steps in a row: the pipe and arrange() ----

# Read the pipe %>% as "and then". Start from children, and then keep Grade 6,
# and then sort by score. desc() means: from high to low.
children %>%
  filter(____) %>%
  arrange(desc(____))

# Question 3: which child in Grade 6 has the highest score?
#


# B7. One table by group: group_by() and summarise() ----

# group_by() splits the rows into groups. summarise() makes one row for each
# group: n() counts the rows, mean() gives the average.
averages <- children %>%
  group_by(____) %>%
  summarise(children = n(),
            average  = mean(____))
averages

# Question 4: what is the average score in each country?
#


# B8. A chart: ggplot() ----

# We build the chart one step at a time. Each step has the full code of the
# chart, with one thing added. The steps of a table are joined with %>% , the
# parts of a chart with +

# Chart 1: the data and the axes. You get an empty chart.
chart_1 <- ggplot(averages, aes(x = ____, y = ____))
chart_1

# Chart 2: add the bars.
chart_2 <- ggplot(averages, aes(x = country, y = average)) +
  geom_col()
chart_2

# Chart 3: choose a colour, and put the number on each bar. ylim() sets the axis
# from 0 to 20, because the story has 20 words.
chart_3 <- ggplot(averages, aes(x = country, y = average)) +
  geom_col(fill = "____") +
  geom_text(aes(label = round(____, 1)), vjust = -0.5) +
  ylim(0, 20)
chart_3

# Chart 4: add the text. Put your own name in the title.
chart_4 <- ggplot(averages, aes(x = country, y = average)) +
  geom_col(fill = "____") +
  geom_text(aes(label = round(average, 1)), vjust = -0.5) +
  ylim(0, 20) +
  labs(title = "Average reading score - ____",
       x = "____",
       y = "____")
chart_4


# C1. Is the number right? ----

# A colleague looks at your chart and says: "Children in Country B read much
# better: on average 18 of the 20 words." All your code ran without an error.
# But is the number right? Look at the scores themselves before you agree.

# The lowest score, the average, the highest score, ...
summary(children$score)

# The children with the highest scores first:
children %>%
  arrange(desc(____))

# Question 5: one score cannot be right. Which child has it, and why is it wrong?
#

# Take this child out: keep the children with a score of 20 or lower.
children <- filter(children, score <= ____)
nrow(children)

# Now make the numbers again.
nrow(filter(children, score >= 18))

averages <- children %>%
  group_by(____) %>%
  summarise(children = n(),
            average  = mean(____))
averages

chart_5 <- ggplot(averages, aes(x = country, y = average)) +
  geom_col(fill = "steelblue") +
  geom_text(aes(label = round(average, 1)), vjust = -0.5) +
  ylim(0, 20) +
  labs(title = "Average reading score, without the wrong score",
       x = "Country",
       y = "Words read correctly (average)")
chart_5

# Question 6: which of your earlier answers change, and what are they now?
#


# C2. What does the average hide? ----

# Now your colleague says: "So the average is the same. Children in both
# countries read equally well." Look at the children behind the average.

# The lowest and the highest score in each country:
children %>%
  group_by(country) %>%
  summarise(average = mean(score),
            lowest  = ____,
            highest = ____)

# One dot for each child. geom_jitter() moves the dots a little to the side,
# so that two children with the same score do not hide each other.
chart_children <- ggplot(____, aes(x = country, y = score)) +
  geom_jitter(width = 0.1, height = 0, size = 3, colour = "steelblue") +
  labs(title = "Reading score of each child - ____",
       x = NULL,
       y = "____")
chart_children

# Question 7: do children in the two countries read equally well? What does the
# average show, and what does it hide?
#


# C3. What would you write? ----

# Maybe the children with the low scores are just the younger ones, in Grade 3.
# Check it: give each grade its own colour. factor() tells R that the grade is
# a group and not an amount.
chart_grades <- ggplot(children, aes(x = country, y = score, colour = factor(____))) +
  geom_jitter(width = 0.1, height = 0, size = 3) +
  labs(title = "Reading scores by grade - ____",
       x = NULL,
       y = "Words read correctly (of 20)",
       colour = "Grade")
chart_grades

# Question 8: does the grade explain the difference in Country A? Write two or
# three sentences for a report about the two countries, and one question you
# would want to look into next.
#
#
#


# Before you go ----

# Save this script (Ctrl+S). Then check that it runs from a clean start:
# Session > Restart R, and run it again from the top.
