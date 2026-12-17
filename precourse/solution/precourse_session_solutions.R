#-------------------------------------------------------------------
# Pre-course R session: the filled-in script
#
# This is precourse_session.R with every blank filled in, the answers to
# the questions, and an explanation of each step. Keep it next to you in
# the course: the tutorials use the same functions with MICS data.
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
children <- read_excel("reading_scores.xlsx")

# What often goes wrong:
# - "could not find function": you did not run the library() lines.
# - "path does not exist": the Excel file is not in your project folder, or
#   you did not open the project. Look in the Files pane: do you see the file?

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
nrow(children)

# Question 1: how many children are in the table?
# 21. Always ask first what one row is. Here it is one child. In the data of
# the course it is one child too, but MICS also has files with one row for
# each household.

# How many children are there in each country, and in each grade?
children %>% count(country, grade)


# B5. Keep some rows: filter() ----

# filter() keeps the rows for which the condition is true.
country_a <- filter(children, country == "Country A")
nrow(country_a)

# In MICS, a child reads a story well enough when at least 90% of the words
# are correct. Here that is 18 of the 20 words. Keep these children.
good_readers <- filter(children, score >= 18)
nrow(good_readers)

# Question 2: how many children have a score of at least 18?
# 5. With > you get 3: the code runs without an error, but the children with
# exactly 18 are gone. When you read "at least", write >=
# (We come back to this 5 in Step C1.)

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
  filter(grade == 6) %>%
  arrange(desc(score))

# Question 3: which child in Grade 6 has the highest score?
# Child 9, with a score of 20.
#
# The pipe goes at the end of a line, never at the start of the next one, and
# not after the last line. Does a long pipe not do what you want? Run it one
# step at a time: first only the first two lines, and then add the next.
# You may also see |> : for what we do, it works in the same way.


# B7. One table by group: group_by() and summarise() ----

# group_by() splits the rows into groups. summarise() makes one row for each
# group: n() counts the rows, mean() gives the average.
averages <- children %>%
  group_by(country) %>%
  summarise(children = n(),
            average  = mean(score))
averages

# Question 4: what is the average score in each country?
# 10 in Country A and 18.1 in Country B.
#
# In the course we use weighted averages, because MICS is a sample. The idea
# stays the same: groups first, then one number for each group.


# B8. A chart: ggplot() ----

# We build the chart one step at a time. Each step has the full code of the
# chart, with one thing added. The steps of a table are joined with %>% , the
# parts of a chart with +

# Chart 1: the data and the axes. You get an empty chart.
chart_1 <- ggplot(averages, aes(x = country, y = average))
chart_1

# Chart 2: add the bars.
chart_2 <- ggplot(averages, aes(x = country, y = average)) +
  geom_col()
chart_2

# Chart 3: choose a colour, and put the number on each bar. ylim() sets the axis
# from 0 to 20, because the story has 20 words.
chart_3 <- ggplot(averages, aes(x = country, y = average)) +
  geom_col(fill = "steelblue") +
  geom_text(aes(label = round(average, 1)), vjust = -0.5) +
  ylim(0, 20)
chart_3

# Chart 4: add the text. Put your own name in the title.
chart_4 <- ggplot(averages, aes(x = country, y = average)) +
  geom_col(fill = "steelblue") +
  geom_text(aes(label = round(average, 1)), vjust = -0.5) +
  ylim(0, 20) +
  labs(title = "Average reading score - Firstname Lastname",
       x = "Country",
       y = "Words read correctly (average)")
chart_4

# The names of columns have no quotes (country). Your own text does ("Country").
# If you use %>% between the parts of a chart, R gives an error that asks
# whether you meant +



# C1. Is the number right? ----

# A colleague looks at your chart and says: "Children in Country B read much
# better: on average 18 of the 20 words." All your code ran without an error.
# But is the number right? Look at the scores themselves before you agree.

# The lowest score, the average, the highest score, ...
summary(children$score)

# The children with the highest scores first:
children %>%
  arrange(desc(score))

# Question 5: one score cannot be right. Which child has it, and why is it wrong?
# Child 14 has a score of 99, but the story has only 20 words. Surveys use codes
# such as 99 for "no answer". They look like numbers, but they are not. R does
# not know that, so it counted this child as the best reader of all.

# Take this child out: keep the children with a score of 20 or lower.
children <- filter(children, score <= 20)
nrow(children)

# Now make the numbers again.
nrow(filter(children, score >= 18))

averages <- children %>%
  group_by(country) %>%
  summarise(children = n(),
            average  = mean(score))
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
# Question 1: 20 children with a score, not 21.
# Question 2: 4 children read at least 18 words, not 5. All 4 are in Country A.
# Question 4: the average of Country B is 10, not 18.1. Both countries have 10.
# Question 3 stays the same, because child 14 is in Grade 3.
#
# One wrong score changed the conclusion, and R gave no error. So look at the
# lowest and the highest value before you calculate. In the course, the 99s are
# already taken out of the file, but in the original MICS files they are there.


# C2. What does the average hide? ----

# Now your colleague says: "So the average is the same. Children in both
# countries read equally well." Look at the children behind the average.

# The lowest and the highest score in each country:
children %>%
  group_by(country) %>%
  summarise(average = mean(score),
            lowest  = min(score),
            highest = max(score))

# One dot for each child. geom_jitter() moves the dots a little to the side,
# so that two children with the same score do not hide each other.
chart_children <- ggplot(children, aes(x = country, y = score)) +
  geom_jitter(width = 0.1, height = 0, size = 3, colour = "steelblue") +
  labs(title = "Reading score of each child - Firstname Lastname",
       x = NULL,
       y = "Words read correctly (of 20)")
chart_children

# Question 7: do children in the two countries read equally well? What does the
# average show, and what does it hide?
# No. The average is 10 in both countries. But in Country A half of the children
# read almost no words (0 to 3) and the other half almost all of them (17 to 20).
# No child is near the average. In Country B all children are around it (7 to 13).
# And nobody in Country B reads at least 18 words, while 4 of the 10 children in
# Country A do. So the same average can mean something very different.


# C3. What would you write? ----

# Maybe the children with the low scores are just the younger ones, in Grade 3.
# Check it: give each grade its own colour. factor() tells R that the grade is
# a group and not an amount.
chart_grades <- ggplot(children, aes(x = country, y = score, colour = factor(grade))) +
  geom_jitter(width = 0.1, height = 0, size = 3) +
  labs(title = "Reading scores by grade - Firstname Lastname",
       x = NULL,
       y = "Words read correctly (of 20)",
       colour = "Grade")
chart_grades

# Question 8: does the grade explain the difference in Country A? Write two or
# three sentences for a report about the two countries, and one question you
# would want to look into next.
# No: in Country A both grades have children with very low and very high scores.
#
# An example: "On average, children in both countries read 10 of the 20 words.
# In Country A, half of the children read almost no words and half read almost
# all of them, in both grades. In Country B, all children read between 7 and 13
# words."
#
# What to look into next: who are the children in Country A who read almost no
# words? For example, is the story in a language they speak at home? Do they
# come from poorer households? You do exactly this in the course, with MICS data.
# These are only 20 made-up children: with so few, you cannot say anything about
# a real country. In the course you have thousands.


# Before you go ----

# Save this script (Ctrl+S). Then check that it runs from a clean start:
# Session > Restart R, and run it again from the top.

# What to remember:
#   put steps in a row                      %>%
#   keep some rows                          filter()
#   sort the rows                           arrange(), arrange(desc())
#   one number for each group               group_by() and summarise()
#   count rows                              count(), or n() inside summarise()
#   a chart                                 ggplot() + geom_col() + labs()
#
# Three questions to ask about every average:
#   1. Are all the values real, or is there a code such as 99 in between?
#   2. What is behind it? Are all children close to it, or are some far away?
#   3. Who is in each group, and how many children is it based on?
