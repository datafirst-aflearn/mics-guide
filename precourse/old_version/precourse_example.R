# Firstname Lastname, Country
# (An example of a finished pre-course script, for facilitators only.
#  Run it in RStudio with Source with Echo (Ctrl+Shift+Enter).
#  How to mark is in answers.md; the explanations are in
#  precourse_session_solutions.)

# B3. Load the packages and make the data
library(tidyverse)   # loads dplyr (tables) and ggplot2 (charts)

children <- tribble(
  ~child, ~country,    ~grade, ~score,
  1,      "Country A", 6,      20,
  2,      "Country B", 3,      9,
  3,      "Country A", 3,      0,
  4,      "Country B", 6,      12,
  5,      "Country A", 3,      19,
  6,      "Country B", 3,      7,
  7,      "Country A", 6,      1,
  8,      "Country B", 6,      13,
  9,      "Country A", 3,      2,
  10,     "Country B", 3,      11,
  11,     "Country A", 6,      18,
  12,     "Country B", 6,      8
)

# B4. Look at the data
nrow(children)
# Question 1: 12

# B5. Keep some rows
good_readers <- filter(children, score >= 18)
nrow(good_readers)
# Question 2: 3

# B6. The pipe and arrange
children %>%
  filter(grade == 3) %>%
  arrange(desc(score))
# Question 3: child 5 (score 19)

# B7. One table by group
averages <- children %>%
  group_by(country) %>%
  summarise(children = n(), average = mean(score))
averages
# Question 4: 10 in both countries

# B8. A chart with your name on it
ggplot(averages, aes(x = country, y = average)) +
  geom_col() +
  labs(title = "Average reading score - Firstname Lastname")

# C1. Find the mistake
children %>% filter(grade == 3)
# Question 5: it had one equals sign (=); to compare you need two (==)

# C2. Make it simpler
children %>%
  filter(country == "Country A") %>%
  group_by(grade) %>%
  summarise(average = mean(score))
# The same as the long version: 7 in Grade 3, 13 in Grade 6

# C3. What does the average tell you?
children %>%
  group_by(country) %>%
  summarise(average = mean(score), lowest = min(score), highest = max(score))

ggplot(children, aes(x = country, y = score)) +
  geom_point() +
  labs(title = "Reading score of each child - Firstname Lastname")
# Question 6: no. The average is 10 in both countries, but in Country A half
# of the children read almost nothing and half almost everything. In Country B
# all children are around the average. The average hides that difference.

# My setup
R.version.string            # your version of R
RStudio.Version()$version   # your version of RStudio
