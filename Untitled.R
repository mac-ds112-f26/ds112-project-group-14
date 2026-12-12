library(tidyverse)
library(scales)

# ==========================================
# 1. Load Seattle Pets Data
# ==========================================

pets <- read_csv(
  "https://www.openintro.org/data/csv/seattlepets.csv",
  show_col_types = FALSE
)

# ==========================================
# 2. Clean Pet Data
# ==========================================

pets_clean <- pets |>
  filter(species %in% c("Cat", "Dog")) |>
  mutate(
    animal_name = str_squish(str_to_lower(animal_name))
  ) |>
  filter(
    !is.na(animal_name),
    animal_name != ""
  )

# ==========================================
# 3. Load U.S. Baby Names (2021–2025)
# ==========================================

baby_names <- map(2021:2025, function(year) {
  read_csv(
    paste0("data/names/yob", year, ".txt"),
    col_names = c("name", "sex", "births"),
    col_types = "cci"
  ) |>
    mutate(year = year)
}) |>
  list_rbind() |>
  mutate(
    name = str_squish(str_to_lower(name))
  )

# ==========================================
# 4. Calculate Total Records
# ==========================================

pet_total <- nrow(pets_clean)

baby_total <- sum(baby_names$births)

# ==========================================
# 5. Rank Baby Names
# ==========================================

baby_ranked <- baby_names |>
  group_by(name) |>
  summarize(
    births = sum(births),
    .groups = "drop"
  ) |>
  arrange(desc(births), name) |>
  mutate(
    rank = row_number(),
    proportion = births / baby_total
  )

baby_top100 <- baby_ranked |>
  slice_head(n = 100)

baby_top10 <- baby_ranked |>
  slice_head(n = 10)

# ==========================================
# 6. Calculate Pet Name Proportions
# ==========================================

pet_plot <- pets_clean |>
  count(animal_name, species) |>
  mutate(
    proportion = n / pet_total
  ) |>
  rename(
    name = animal_name,
    group = species
  ) |>
  select(name, group, proportion)

# ==========================================
# 7. Calculate Baby Name Proportions
# ==========================================

baby_plot <- baby_ranked |>
  mutate(group = "Baby") |>
  select(name, group, proportion)

# ==========================================
# 8. Select Names for Plot 1
#    From Pets to Babies
# ==========================================

pet_selected <- pet_plot |>
  filter(name %in% baby_top100$name) |>
  group_by(name) |>
  summarize(
    total_pet_prop = sum(proportion),
    .groups = "drop"
  ) |>
  arrange(desc(total_pet_prop), name) |>
  slice_head(n = 10) |>
  pull(name)

# ==========================================
# 9. Select Names for Plot 2
#    From Babies to Pets
# ==========================================

baby_selected <- baby_top10$name

# ==========================================
# 10. Combine Pet and Baby Data
# ==========================================

all_plot_data <- bind_rows(
  pet_plot,
  baby_plot
)

# ==========================================
# 11. Prepare Plot 1 Data
#     Pets ranked from highest to lowest
# ==========================================

pet_first_data <- all_plot_data |>
  filter(name %in% pet_selected) |>
  complete(
    name = pet_selected,
    group = c("Cat", "Dog", "Baby"),
    fill = list(proportion = 0)
  ) |>
  mutate(
    name_position = match(
      name,
      rev(pet_selected)
    ),

    bar_position = if_else(
      group == "Baby",
      name_position - 0.19,
      name_position + 0.19
    ),

    group = factor(
      group,
      levels = c("Cat", "Dog", "Baby")
    )
  )

# ==========================================
# 12. Prepare Plot 2 Data
#     Babies ranked from highest to lowest
# ==========================================

baby_first_data <- all_plot_data |>
  filter(name %in% baby_selected) |>
  complete(
    name = baby_selected,
    group = c("Cat", "Dog", "Baby"),
    fill = list(proportion = 0)
  ) |>
  mutate(
    name_position = match(
      name,
      rev(baby_selected)
    ),

    bar_position = if_else(
      group == "Baby",
      name_position + 0.19,
      name_position - 0.19
    ),

    group = factor(
      group,
      levels = c("Cat", "Dog", "Baby")
    )
  )

# ==========================================
# 13. Set the Same X-Axis for Both Plots
# ==========================================

max_prop <- bind_rows(
  pet_first_data,
  baby_first_data
) |>
  group_by(name, bar_position, group) |>
  summarize(
    proportion = max(proportion),
    .groups = "drop"
  )

pet_max <- pet_plot |>
  filter(name %in% c(pet_selected, baby_selected)) |>
  group_by(name) |>
  summarize(
    total = sum(proportion),
    .groups = "drop"
  ) |>
  pull(total) |>
  max()

baby_max <- baby_plot |>
  filter(name %in% c(pet_selected, baby_selected)) |>
  pull(proportion) |>
  max()

x_limit <- max(pet_max, baby_max) * 1.08

# ==========================================
# 14. Shared Colors
# ==========================================

name_colors <- c(
  "Cat" = "#D99CA7",
  "Dog" = "#D2AD85",
  "Baby" = "#8EAAC1"
)

# ==========================================
# 15. Shared Theme
# ==========================================

shared_theme <- theme_minimal(base_size = 14) +
  theme(
    legend.position = "top",

    legend.text = element_text(
      size = 13
    ),

    plot.title = element_text(
      face = "bold",
      size = 24,
      color = "#51453F"
    ),

    plot.subtitle = element_text(
      size = 13,
      color = "#77716B"
    ),

    axis.text.y = element_text(
      size = 13,
      color = "#51453F"
    ),

    axis.text.x = element_text(
      size = 11,
      color = "#51453F"
    ),

    axis.title.x = element_text(
      size = 12,
      color = "#51453F"
    ),

    panel.grid.major.y = element_blank(),

    panel.grid.minor = element_blank(),

    panel.grid.major.x = element_line(
      color = "#E5DED4"
    ),

    plot.background = element_rect(
      fill = "#F7F3EA",
      color = NA
    ),

    panel.background = element_rect(
      fill = "#F7F3EA",
      color = NA
    ),

    legend.background = element_rect(
      fill = "#F7F3EA",
      color = NA
    ),

    plot.caption = element_text(
      size = 10,
      color = "#77716B"
    ),

    plot.margin = margin(
      20, 25, 20, 25
    )
  )

# ==========================================
# 16. Plot 1: From Pets to Babies
# ==========================================

pet_comparison_plot <- ggplot(
  pet_first_data,
  aes(
    x = proportion,
    y = bar_position,
    fill = group,
    group = group
  )
) +
  geom_col(
    width = 0.34,
    position = position_stack(reverse = TRUE),
    orientation = "y"
  ) +
  scale_fill_manual(
    values = name_colors
  ) +
  scale_x_continuous(
    labels = label_percent(accuracy = 0.1),
    limits = c(0, x_limit),
    expand = expansion(mult = c(0, 0))
  ) +
  scale_y_continuous(
    breaks = 1:10,
    labels = str_to_title(rev(pet_selected)),
    expand = expansion(add = 0.6)
  ) +
  labs(
    title = "Top Pets names VS Baby names",

    subtitle = "Top 10 Seattle pets names and their popularity among US baby",

    x = "Percentage of Records or Births",

    y = NULL,

    fill = NULL,

    caption = "Source: Seattle Pets & SSA Baby Names (2021–2025 baby data)"
  ) +
  shared_theme

# ==========================================
# 17. Plot 2: From Babies to Pets
# ==========================================

baby_comparison_plot <- ggplot(
  baby_first_data,
  aes(
    x = proportion,
    y = bar_position,
    fill = group,
    group = group
  )
) +
  geom_col(
    width = 0.34,
    position = position_stack(reverse = TRUE),
    orientation = "y"
  ) +
  scale_fill_manual(
    values = name_colors
  ) +
  scale_x_continuous(
    labels = label_percent(accuracy = 0.1),
    limits = c(0, x_limit),
    expand = expansion(mult = c(0, 0))
  ) +
  scale_y_continuous(
    breaks = 1:10,
    labels = str_to_title(rev(baby_selected)),
    expand = expansion(add = 0.6)
  ) +
  labs(
    title = "Top Baby names VS Pets names",

    subtitle = "Top 10 US baby and their popularity among Seattle pets",

    x = "Percentage of Records or Births",

    y = NULL,

    fill = NULL,

    caption = "Source: Seattle Pets & SSA Baby Names (2021–2025 baby data)"
  ) +
  shared_theme

# ==========================================
# 18. Display Both Plots
# ==========================================

print(pet_comparison_plot)

print(baby_comparison_plot)

# ==========================================
# 19. Calculate Baby Name Match Rates
# ==========================================

match_rates <- pets_clean |>
  group_by(species) |>
  summarize(
    total_records = n(),

    matched_records = sum(
      animal_name %in% baby_top100$name
    ),

    match_rate = matched_records / total_records,

    .groups = "drop"
  ) |>
  mutate(
    percentage = percent(
      match_rate,
      accuracy = 0.01
    )
  )

print(match_rates)

# ==========================================
# 20. Calculate Difference in Percentage Points
# ==========================================

match_difference <-
  match_rates$match_rate[match_rates$species == "Dog"] -
  match_rates$match_rate[match_rates$species == "Cat"]

print(
  paste(
    "Difference:",
    round(match_difference * 100, 2),
    "percentage points"
  )
)

# ==========================================
# 21. Save Both Charts
# ==========================================

dir.create(
  "figures",
  showWarnings = FALSE
)

ggsave(
  filename = "figures/pet_baby_comparison.png",
  plot = pet_comparison_plot,
  width = 10,
  height = 7,
  dpi = 300,
  bg = "#F7F3EA"
)

ggsave(
  filename = "figures/baby_pet_comparison.png",
  plot = baby_comparison_plot,
  width = 10,
  height = 7,
  dpi = 300,
  bg = "#F7F3EA"
)
# Top 100 cat names

cat_top100 <- pets_clean |>
  filter(species == "Cat") |>
  count(animal_name) |>
  arrange(desc(n), animal_name) |>
  slice_head(n = 100) |>
  pull(animal_name)

# Top 100 dog names

dog_top100 <- pets_clean |>
  filter(species == "Dog") |>
  count(animal_name) |>
  arrange(desc(n), animal_name) |>
  slice_head(n = 100) |>
  pull(animal_name)

# Top 100 baby names

baby_top100_names <- baby_top100$name

# All three groups

all_three <- Reduce(
  intersect,
  list(
    cat_top100,
    dog_top100,
    baby_top100_names
  )
)

# Calculate all seven Venn diagram regions

venn_results <- tibble(
  category = c(
    "Cats only",
    "Dogs only",
    "Babies only",
    "Cats and dogs only",
    "Cats and babies only",
    "Dogs and babies only",
    "All three groups"
  ),

  count = c(
    length(setdiff(
      cat_top100,
      union(dog_top100, baby_top100_names)
    )),

    length(setdiff(
      dog_top100,
      union(cat_top100, baby_top100_names)
    )),

    length(setdiff(
      baby_top100_names,
      union(cat_top100, dog_top100)
    )),

    length(setdiff(
      intersect(cat_top100, dog_top100),
      baby_top100_names
    )),

    length(setdiff(
      intersect(cat_top100, baby_top100_names),
      dog_top100
    )),

    length(setdiff(
      intersect(dog_top100, baby_top100_names),
      cat_top100
    )),

    length(all_three)
  )
)

print(venn_results)

# Display the names shared by all three groups

print(str_to_title(all_three))

tibble(
  Cats_Only = str_to_title(cat_only),
  Dogs_Only = str_to_title(dog_only)
) |>
  print(n = 33)


library(tidyverse)
library(scales)

# 1. Identify the Top 100 U.S. Baby Names

baby_top100_names <- baby_names |>
  mutate(
    name = str_squish(str_to_lower(name))
  ) |>
  group_by(name) |>
  summarize(
    births = sum(births),
    .groups = "drop"
  ) |>
  arrange(desc(births), name) |>
  slice_head(n = 100) |>
  pull(name)

# 2. Calculate Baby Name Match Rates

match_rates <- pets_clean |>
  group_by(species) |>
  summarize(
    total_records = n(),
    matched_records = sum(
      animal_name %in% baby_top100_names
    ),
    unmatched_records = total_records - matched_records,
    match_rate = matched_records / total_records,
    .groups = "drop"
  ) |>
  mutate(
    species = factor(
      species,
      levels = c("Cat", "Dog")
    ),

    percentage_label = percent(
      match_rate,
      accuracy = 0.01
    ),

    count_label = paste0(
      comma(matched_records),
      " / ",
      comma(total_records)
    )
  )

print(match_rates)

# 3. Calculate Difference in Percentage Points

match_difference <-
  match_rates$match_rate[match_rates$species == "Dog"] -
  match_rates$match_rate[match_rates$species == "Cat"]

difference_label <- paste0(
  "Difference: ",
  round(match_difference * 100, 2),
  " percentage points (Dogs - Cats)"
)

# 4. Create Bar Chart

match_plot <- ggplot(
  match_rates,
  aes(
    x = species,
    y = match_rate,
    fill = species
  )
) +
  geom_col(
    width = 0.55,
    show.legend = FALSE
  ) +

  # Percentage labels above bars
  geom_text(
    aes(label = percentage_label),
    vjust = -0.6,
    size = 8,
    fontface = "bold",
    color = "#51453F"
  ) +

  # Raw counts inside bars
  geom_text(
    aes(
      y = match_rate * 0.5,
      label = count_label
    ),
    size = 5,
    color = "#51453F"
  ) +

  scale_fill_manual(
    values = c(
      "Cat" = "#D99CA7",
      "Dog" = "#D2AD85"
    )
  ) +

  scale_x_discrete(
    labels = c(
      "Cat" = "Cats",
      "Dog" = "Dogs"
    )
  ) +

  scale_y_continuous(
    labels = label_percent(accuracy = 1),
    breaks = seq(0, 0.10, by = 0.02),
    limits = c(0, 0.10),
    expand = expansion(mult = c(0, 0))
  ) +

  labs(
    title = "Which Pets Are More Likely to Share Baby Names?",

    subtitle = "Percentage of pet records matching the U.S. Top 100 baby names",

    x = NULL,

    y = "Percentage of Registration Records",

    caption = paste0(
      difference_label,
      "\n",
      "Source: Seattle Pets (2003–2018) & SSA Baby Names (2021–2025)"
    )
  ) +

  theme_minimal(base_size = 15) +

  theme(
    plot.title = element_text(
      face = "bold",
      size = 22,
      color = "#51453F",
      hjust = 0.5
    ),

    plot.subtitle = element_text(
      size = 13,
      color = "#77716B",
      hjust = 0.5
    ),

    axis.text.x = element_text(
      size = 17,
      face = "bold",
      color = "#51453F"
    ),

    axis.text.y = element_text(
      size = 12,
      color = "#51453F"
    ),

    axis.title.y = element_text(
      size = 13,
      color = "#51453F"
    ),

    panel.grid.major.x = element_blank(),

    panel.grid.minor = element_blank(),

    panel.grid.major.y = element_line(
      color = "#E5DED4"
    ),

    plot.background = element_rect(
      fill = "#F7F3EA",
      color = NA
    ),

    panel.background = element_rect(
      fill = "#F7F3EA",
      color = NA
    ),

    plot.caption = element_text(
      size = 11,
      color = "#51453F",
      hjust = 0.5,
      lineheight = 1.5
    ),

    plot.margin = margin(
      20, 25, 20, 25
    )
  )

# 5. Display the Chart

print(match_plot)

# 6. Save the Chart

dir.create(
  "figures",
  showWarnings = FALSE
)

ggsave(
  filename = "figures/baby_name_match_rates.png",
  plot = match_plot,
  width = 10,
  height = 7,
  dpi = 300,
  bg = "#F7F3EA"
)
