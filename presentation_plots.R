
# ==================================================
# STAT 112 Final Project
# Pets and Babies: Comparing Popular Names
# ==================================================

library(tidyverse)


# ==================================================
# 1. Load and Clean Data
# ==================================================

pets <- read_csv(
  "https://www.openintro.org/data/csv/seattlepets.csv",
  show_col_types = FALSE
)

baby_names <- map(2021:2025, function(year) {
  read_csv(
    paste0("data/names/yob", year, ".txt"),
    col_names = c("name", "sex", "births"),
    col_types = "cci"
  ) |>
    mutate(year = year)
}) |>
  list_rbind()

pets_clean <- pets |>
  filter(species %in% c("Cat", "Dog")) |>
  mutate(
    animal_name = str_squish(str_to_lower(animal_name))
  ) |>
  filter(!is.na(animal_name), animal_name != "")

baby_names_clean <- baby_names |>
  mutate(name = str_squish(str_to_lower(name)))

dir.create("figures", showWarnings = FALSE)


# ==================================================
# 2. Colors and Theme
# ==================================================

cat_color <- "#DFA0A6"
dog_color <- "#D9B38C"
baby_color <- "#9DB8CC"
text_color <- "#594743"

presentation_theme <- theme_minimal(base_size = 16) +
  theme(
    plot.title = element_text(
      face = "bold",
      size = 20,
      color = text_color
    ),
    plot.subtitle = element_text(
      size = 13,
      color = text_color
    ),
    axis.text = element_text(
      size = 13,
      color = text_color
    ),
    panel.grid.major.y = element_blank(),
    panel.grid.minor = element_blank(),
    plot.background = element_rect(
      fill = "transparent",
      color = NA
    ),
    panel.background = element_rect(
      fill = "transparent",
      color = NA
    )
  )


# ==================================================
# 3. Most Popular Names
# ==================================================

# Calculate all cat name frequencies

cat_names <- pets_clean |>
  filter(species == "Cat") |>
  count(animal_name) |>
  arrange(desc(n), animal_name) |>
  mutate(proportion = n / sum(n))

# Calculate all dog name frequencies

dog_names <- pets_clean |>
  filter(species == "Dog") |>
  count(animal_name) |>
  arrange(desc(n), animal_name) |>
  mutate(proportion = n / sum(n))

# Calculate all baby name frequencies

baby_rankings <- baby_names_clean |>
  group_by(name) |>
  summarize(n = sum(births), .groups = "drop") |>
  arrange(desc(n), name) |>
  mutate(proportion = n / sum(n))

# Select Top 10

top_cats <- cat_names |>
  slice_head(n = 10) |>
  mutate(name = str_to_title(animal_name))

top_dogs <- dog_names |>
  slice_head(n = 10) |>
  mutate(name = str_to_title(animal_name))

top_babies <- baby_rankings |>
  slice_head(n = 10) |>
  mutate(name = str_to_title(name))

print(top_cats)
print(top_dogs)
print(top_babies)

# Set common axis scale

max_prop <- max(
  top_cats$proportion,
  top_dogs$proportion,
  top_babies$proportion
)

# Function for Top 10 charts

make_name_plot <- function(data, title, subtitle, color) {
  ggplot(
    data,
    aes(x = reorder(name, proportion),
        y = proportion)
  ) +
    geom_col(fill = color, width = 0.7) +
    geom_text(
      aes(label = scales::percent(
        proportion, accuracy = 0.01
      )),
      hjust = -0.15,
      size = 3.8
    ) +
    coord_flip() +
    scale_y_continuous(
      labels = scales::label_percent(),
      limits = c(0, max_prop * 1.3)
    ) +
    labs(
      title = title,
      subtitle = subtitle,
      x = NULL,
      y = "Percentage"
    ) +
    presentation_theme
}

# Create three charts

cat_plot <- make_name_plot(
  top_cats,
  "Top 10 Cat Names",
  "Seattle",
  cat_color
)

dog_plot <- make_name_plot(
  top_dogs,
  "Top 10 Dog Names",
  "Seattle",
  dog_color
)

baby_plot <- make_name_plot(
  top_babies,
  "Top 10 Baby Names",
  "United States, 2021–2025",
  baby_color
)

print(cat_plot)
print(dog_plot)
print(baby_plot)

# Save charts

ggsave(
  "figures/top_cats.png",
  cat_plot,
  width = 5, height = 6,
  dpi = 300, bg = "transparent"
)

ggsave(
  "figures/top_dogs.png",
  dog_plot,
  width = 5, height = 6,
  dpi = 300, bg = "transparent"
)

ggsave(
  "figures/top_babies.png",
  baby_plot,
  width = 5, height = 6,
  dpi = 300, bg = "transparent"
)


# ==================================================
# 4. Do Cats and Dogs Have Different Names?
# ==================================================

selected_names <- union(
  top_cats$animal_name,
  top_dogs$animal_name
)

cat_dog_comparison <- pets_clean |>
  count(species, animal_name) |>
  group_by(species) |>
  mutate(proportion = n / sum(n)) |>
  ungroup() |>
  filter(animal_name %in% selected_names) |>
  complete(
    species,
    animal_name,
    fill = list(n = 0, proportion = 0)
  ) |>
  mutate(name = str_to_title(animal_name))

cat_dog_plot <- ggplot(
  cat_dog_comparison,
  aes(
    x = reorder(name, proportion, FUN = max),
    y = proportion,
    fill = species
  )
) +
  geom_col(
    position = position_dodge(width = 0.8),
    width = 0.7
  ) +
  coord_flip() +
  scale_fill_manual(
    values = c(
      "Cat" = cat_color,
      "Dog" = dog_color
    )
  ) +
  scale_y_continuous(
    labels = scales::label_percent()
  ) +
  labs(
    title = "Do Cats and Dogs Have Different Names?",
    x = NULL,
    y = "Percentage of Registration Records",
    fill = NULL
  ) +
  presentation_theme +
  theme(legend.position = "top")

print(cat_dog_plot)

ggsave(
  "figures/cat_dog_comparison.png",
  cat_dog_plot,
  width = 10, height = 8,
  dpi = 300, bg = "transparent"
)

print("Shared Top 10 Names:")
print(intersect(top_cats$name, top_dogs$name))


# ==================================================
# 5. Do Pets Have Human Names?
# ==================================================

top100_babies <- baby_rankings |>
  slice_head(n = 100)

top100_cats <- cat_names |>
  slice_head(n = 100)

top100_dogs <- dog_names |>
  slice_head(n = 100)

# Calculate percentages

human_name_comparison <- pets_clean |>
  group_by(species) |>
  summarize(
    total_pets = n(),
    matching_names = sum(
      animal_name %in% top100_babies$name
    ),
    percentage = matching_names / total_pets * 100,
    .groups = "drop"
  )

print(human_name_comparison)

# Names for the Venn diagram

cats <- top100_cats$animal_name
dogs <- top100_dogs$animal_name
babies <- top100_babies$name

name_sets <- list(
  Cats = cats,
  Dogs = dogs,
  Babies = babies
)

# Names shared by all three groups

shared_names <- Reduce(intersect, name_sets)

print("Names shared by all three groups:")
print(str_to_title(shared_names))


# ==================================================
# 6. Pastel Venn Diagram
# ==================================================

# Calculate all seven regions

venn_counts <- tibble(
  x = c(-1.20, 1.20, 0, -0.65, 0.65, 0, 0),
  y = c(0.35, 0.35, 0.85, -0.55, -0.55, 0, -1.20),
  count = c(
    length(setdiff(cats, union(dogs, babies))),
    length(setdiff(dogs, union(cats, babies))),
    length(setdiff(intersect(cats, dogs), babies)),
    length(setdiff(intersect(cats, babies), dogs)),
    length(setdiff(intersect(dogs, babies), cats)),
    length(shared_names),
    length(setdiff(babies, union(cats, dogs)))
  )
)

# Create three circles

theta <- seq(0, 2 * pi, length.out = 360)

circles <- bind_rows(
  tibble(
    x = -0.7 + 1.15 * cos(theta),
    y = 0.4 + 1.15 * sin(theta),
    group = "Cats"
  ),
  tibble(
    x = 0.7 + 1.15 * cos(theta),
    y = 0.4 + 1.15 * sin(theta),
    group = "Dogs"
  ),
  tibble(
    x = 1.15 * cos(theta),
    y = -0.6 + 1.15 * sin(theta),
    group = "Babies"
  )
)

# Circle labels

group_labels <- tibble(
  x = c(-1.15, 1.15, 0),
  y = c(1.05, 1.05, -1.52),
  label = c("Cats", "Dogs", "Babies")
)

# Draw the diagram

beautiful_venn <- ggplot() +
  geom_polygon(
    data = circles,
    aes(
      x = x, y = y,
      group = group,
      fill = group,
      color = group
    ),
    alpha = 0.48,
    linewidth = 0.8
  ) +
  geom_text(
    data = venn_counts,
    aes(x = x, y = y, label = count),
    size = 9,
    fontface = "bold",
    color = text_color
  ) +
  geom_text(
    data = group_labels,
    aes(x = x, y = y, label = label),
    size = 7,
    fontface = "bold",
    color = text_color
  ) +
  scale_fill_manual(
    values = c(
      "Cats" = cat_color,
      "Dogs" = dog_color,
      "Babies" = baby_color
    )
  ) +
  scale_color_manual(
    values = c(
      "Cats" = "#C78380",
      "Dogs" = "#B99571",
      "Babies" = "#829FB5"
    )
  ) +
  coord_equal() +
  theme_void() +
  theme(
    legend.position = "none",
    plot.background = element_rect(
      fill = "transparent",
      color = NA
    )
  )

print(beautiful_venn)

ggsave(
  "figures/beautiful_venn.png",
  beautiful_venn,
  width = 8,
  height = 7,
  dpi = 300,
  bg = "transparent"
)

# Final results

print(human_name_comparison)
print(venn_counts)
print(str_to_title(shared_names))

print("All presentation charts saved successfully!")
# ==================================================
# 7. Naming Trends Over Time
# ==================================================

# Select popular baby names

trend_data <- baby_names_clean |>
  group_by(year, sex) |>
  arrange(desc(births), name, .by_group = TRUE) |>
  mutate(rank = row_number()) |>
  ungroup() |>
  filter(
    (sex == "F" & name %in% c("olivia", "ava")) |
      (sex == "M" & name %in% c("liam", "theodore"))
  ) |>
  mutate(
    name = str_to_title(name),
    sex = recode(sex, F = "Girls", M = "Boys")
  )

print(trend_data)

# Create trend chart

trend_plot <- ggplot(
  trend_data,
  aes(
    x = year,
    y = rank,
    color = name,
    group = name
  )
) +
  geom_line(linewidth = 1.5) +
  geom_point(size = 4) +
  facet_wrap(~ sex) +
  scale_x_continuous(breaks = 2021:2025) +
  scale_y_reverse(breaks = 1:15) +
  scale_color_manual(
    values = c(
      "Olivia" = "#C78380",
      "Ava" = "#D9B38C",
      "Liam" = "#829FB5",
      "Theodore" = "#8FA88B"
    )
  ) +
  labs(
    title = "Naming Trends Over Time",
    subtitle = "U.S. Baby Name Rankings, 2021–2025",
    x = NULL,
    y = "Rank (1 = Most Popular)",
    color = NULL
  ) +
  presentation_theme +
  theme(
    legend.position = "top",
    strip.text = element_text(
      face = "bold",
      size = 16
    )
  )

print(trend_plot)

ggsave(
  "figures/naming_trends.png",
  trend_plot,
  width = 10,
  height = 6,
  dpi = 300,
  bg = "transparent"
)
