# Pets and Babies: Comparing Popular Names

STAT 112 — Introduction to Data Science  
Macalester College | Fall 2026  
Group 14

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

- [Seattle Pet Licenses — OpenIntro](https://www.openintro.org/data/index.php?data=seattlepets)
- [U.S. Baby Names — Social Security Administration](https://www.ssa.gov/oact/babynames/limits.html)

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

### 2. Open the RStudio Project

Open `project.Rproj` in RStudio.

### 3. Restore the R Environment

Run the following command in the RStudio Console:

```r
renv::restore()
```

This installs the package versions recorded in the project's lockfile.

### 4. Generate the Visualizations

Open `figures/presentation_plots.qmd` and render the file to reproduce the presentation figures.

The resulting figures are saved in the `figures` directory.

### 5. Render the Website

Open the RStudio Terminal and run:

```bash
quarto render
```

### 6. Preview the Website

Run the following command in the Terminal:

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
- Project appendices and references

![Preview of the project website](assets/website-preview.png)

The website allows readers to explore our research questions, visualizations, findings, and conclusions.

## Repository Structure

| File or Directory | Description |
|---|---|
| `index.qmd` | Final data story report |
| `data/` | Project datasets |
| `figures/` | Visualizations and figure-generation code |
| `eda/` | Individual exploratory data analyses |
| `presentation/` | Presentation slides and video |
| `appx/` | Project appendices |
| `assets/` | Website assets |
| `style/` | Website styling |
| `_quarto.yml` | Quarto website configuration |
| `renv.lock` | R package dependencies |
| `README.md` | Project documentation |

## Key Findings

- Cats and dogs share more popular names with each other than with babies.
- Twelve names appear in all three top 100 name lists.
- Dogs have a slightly higher baby-name matching rate than cats: 7.64% compared with 6.45%.

## Reproducibility

The project uses relative file paths and a managed R environment to support reproducibility. The source code, data, visualizations, and presentation materials are organized within this repository.
