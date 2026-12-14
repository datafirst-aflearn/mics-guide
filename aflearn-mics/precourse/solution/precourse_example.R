# Firstname Lastname, Country
# (An example of a finished pre-course script, for facilitators only.
#  Run it in RStudio with Source with Echo (Ctrl+Shift+Enter).
#  The answers and how to mark are in answers.md.)

# B3. Load the packages
library(tidyverse)   # loads dplyr and ggplot2

# B4. Look at the data
nrow(iris)
# Question 1: 150

# B5. Keep some rows
long_petals <- filter(iris, Petal.Length > 5)
nrow(long_petals)
# Question 2: 42

# B6. One table by group
iris %>%
  group_by(Species) %>%
  summarise(flowers = n(), average_petal_length = mean(Petal.Length))
# Question 3: 5.55

# B7. A chart with your name on it
ggplot(iris, aes(x = Species, y = Petal.Length)) +
  geom_boxplot() +
  labs(title = "Petal length by species - Firstname Lastname")

# My setup
R.version.string            # your version of R
RStudio.Version()$version   # your version of RStudio
