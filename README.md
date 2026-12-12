# Pets and Babies: Comparing Popular Names

STAT 112 — Introduction to Data Science  
Macalester College | Fall 2026  
Group 14

## Project Website

[View the Final Project Website](https://mac-ds112-f26.github.io/ds112-project-group-14/)

The published website can be viewed directly without installing software or running any code.

## Team Members

- Kristen Wang — Technical Lead
- Jiwei Liu — Point of Contact
- Blair Chang — Style Lead

## Project Overview

Our project explores similarities and differences in naming preferences among cats, dogs, and babies. Using Seattle pet registration records and U.S. baby name data, we examine popular names, naming overlap, and whether cats or dogs are more likely to share popular baby names.

## Research Questions

1. What are the most popular names among cats, dogs, and babies?
2. How similar or different are naming preferences across cats, dogs, and babies?
3. Are cats or dogs more likely to have names that match popular baby names?

## Data Sources

- [Seattle Pet Licenses — OpenIntro](https://www.openintro.org/data/index.php?data=seattlepets) (2003–2018)
- [U.S. Baby Names — Social Security Administration](https://www.ssa.gov/oact/babynames/limits.html) (2021–2025)

## Software Requirements

The following software versions were used to develop the project:

| Software | Version |
|---|---|
| R | 4.6.1 |
| RStudio | 2026.9.0.174 |
| Quarto | 1.10.18 |

The project uses R packages including `tidyverse`, `ggplot2`, `openintro`, `scales`, `ggforce`, and `renv`.

Package versions and dependencies are recorded in `renv.lock` to support reproducibility.

## How to Run the Project

### 1. Clone the Repository

Clone this repository using GitHub Desktop or Git.

```bash
git clone https://github.com/mac-ds112-f26/ds112-project-group-14.git
```

### 2. Open the RStudio Project

Open `project.Rproj` in RStudio.

### 3. Restore the R Environment

Run the following command in the RStudio Console:

```r
renv::restore()
```

This installs the package versions recorded in the project's lockfile.

### 4. Optional: Reproduce the Visualizations

The presentation figures have already been generated and are included in the repository.

To reproduce these figures, open and render `presentation_plots.qmd` in the root directory.

If needed, download `names.zip` from the SSA website listed under Data Sources and place it in the same directory as `presentation_plots.qmd`.

This step is optional when viewing the existing visualizations.

### 5. Render the Website

Open the RStudio Terminal and run:

```bash
quarto render
```

The rendered website is saved in the `docs/` directory.

### 6. Preview the Website

Run the following command in the RStudio Terminal:

```bash
quarto preview
```

The project website should open in your browser.

## Expected Output

The expected output is a Quarto website containing:

- A complete data story report
- Seven visualizations comparing cat, dog, and baby names
- Individual exploratory data analyses
- Presentation slides
- An embedded presentation video
- Project proposal
- Milestone 3 case study
- Conclusions, limitations, and references

![Preview of the project website](assets/website-preview.png)

The website allows readers to explore our research questions, visualizations, findings, and conclusions.

## Repository Structure

| File or Directory | Description |
|---|---|
| `index.qmd` | Final data story report |
| `data/` | Project data and supporting files |
| `figures/` | Project visualizations |
| `presentation/` | Supporting presentation materials |
| `presentation_plots.qmd` | Figure-generation code |
| `presentation.pdf` | Final presentation slides |
| `presentation.mp4` | Recorded group presentation |
| `eda/` | Individual exploratory data analyses |
| `appx/` | Project proposal and case study |
| `assets/` | Website assets |
| `style/` | Website styling |
| `results/` | Supporting analysis results |
| `docs/` | Rendered website files |
| `project.Rproj` | RStudio project file |
| `_quarto.yml` | Quarto website configuration |
| `renv.lock` | R package dependencies |
| `README.md` | Project documentation |

## Key Findings

- Cats and dogs share more popular names with each other than with babies.
- Cats and dogs share 64 names across their respective top 100 name lists.
- Twelve names appear in all three top 100 name lists.
- Eighty-two of the top 100 baby names do not appear in either pet top 100 name list.
- Dogs have a slightly higher baby-name matching rate than cats: 7.64% compared with 6.45%, a difference of 1.19 percentage points.

## Limitations

The pet and baby name datasets cover different geographic regions and time periods. Seattle pet registration records may not represent all pets, and registration records do not necessarily represent unique animals.

Our findings describe naming patterns within the available datasets rather than naming preferences across the entire population.

## Reproducibility

The project uses relative file paths and a managed R environment to support reproducibility.

The `renv.lock` file records package dependencies, while `presentation_plots.qmd` contains the code used to reproduce the presentation figures.

The generated visualizations and presentation materials are included in the repository for convenient access.

The final website is published through GitHub Pages.
