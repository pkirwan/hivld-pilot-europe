here::i_am("r/figures.R")

library(tidyverse)
library(patchwork)
library(here)
library(RColorBrewer)
library(extrafont)
loadfonts(device = "win")

data_availability <- read_csv(here("data/data_availability.csv"))

da_plot <- data_availability |>
  pivot_longer(
    cols = -country,
    names_to = "variable",
    values_to = "value"
  ) |>
  filter(variable != "diagnoses") |>
  mutate(
    variable = factor(
      variable,
      levels = c(
        "cd4_count_90_days",
        "at_least_one",
        "lab_evidence",
        "ln_test",
        "clinical_evidence"
      ),
      labels = c(
        "CD4 count within 90 days",
        "Any recent acquisition marker",
        "Laboratory evidence",
        "Last negative test",
        "Clinical evidence"
      )
    ),
    country = factor(
      country,
      levels = c(
        "Belgium",
        "Czechia",
        "Denmark",
        "Germany",
        "Greece",
        "Italy",
        "Netherlands",
        "Portugal",
        "Sweden"
      )
    )
  )

p1 <- ggplot(
  da_plot |>
    filter(
      variable %in%
        c("CD4 count within 90 days")
    )
) +
  aes(y = fct_rev(country), x = value, fill = variable) +
  geom_col(width = 0.7) +
  geom_text(
    aes(
      label = sprintf("%s", scales::percent(value, accuracy = 1))
    ),
    hjust = 1.2,
    size = 4,
    fontface = "bold",
    color = "white"
  ) +
  labs(
    x = "Proportion with CD4 data available (%)",
    y = "",
    fill = ""
  ) +
  theme_minimal(14) +
  theme(
    legend.position = "top",
    panel.grid.major.y = element_blank()
  ) +
  scale_x_continuous(
    expand = c(0, 0),
    limits = c(0, 1.05),
    labels = scales::percent_format(accuracy = 1)
  ) +
  scale_fill_manual(
    values = c(
      "CD4 count within 90 days" = "#1B9E77",
      "Any recent acquisition marker" = "#D95F02",
      "Laboratory evidence" = "#7570B3",
      "Last negative test" = "#E7298A",
      "Clinical evidence" = "#66A61E"
    )
  )

p2 <- ggplot(
  da_plot |>
    filter(
      variable %in%
        c("Laboratory evidence", "Last negative test", "Clinical evidence")
    )
) +
  aes(y = fct_rev(country), x = value, fill = fct_rev(variable)) +
  geom_col(position = "dodge", width = 0.8) +
  geom_text(
    aes(
      label = if_else(
        value > 0.08,
        sprintf("%s", scales::percent(value, accuracy = 1)),
        NA_character_
      )
    ),
    position = position_dodge(width = 0.8),
    hjust = 1.2,
    size = 4,
    color = "white",
    fontface = "bold"
  ) +
  geom_text(
    aes(
      label = if_else(
        value <= 0.08 & value > 0,
        sprintf("%s", scales::percent(value, accuracy = 1)),
        NA_character_
      )
    ),
    position = position_dodge(width = 0.8),
    hjust = -0.3,
    size = 4,
    color = "black",
    fontface = "bold"
  ) +
  labs(
    x = "Proportion with recent acquisition evidence (%)",
    y = "",
    fill = ""
  ) +
  theme_minimal(14) +
  theme(
    legend.position = "top",
    panel.grid.major.y = element_blank(),
    # add minor y grid lines
    panel.grid.minor.y = element_line(color = "grey80", linewidth = 0.5)
  ) +
  scale_x_continuous(
    expand = c(0.05, 0.05),
    limits = c(0, 1),
    labels = scales::percent_format(accuracy = 1)
  ) +
  scale_fill_manual(
    values = c(
      "CD4 count within 90 days" = "#1B9E77",
      "Any recent acquisition marker" = "#D95F02",
      "Laboratory evidence" = "#7570B3",
      "Last negative test" = "#E7298A",
      "Clinical evidence" = "#66A61E"
    )
  ) +
  guides(
    fill = guide_legend(
      reverse = T
    )
  )

p1 +
  p2 +
  plot_layout(widths = c(1, 1), axes = "collect_y", guides = "collect") &
  theme(legend.position = "top")

ggsave(here("figures/data_availability.png"), width = 11, height = 9)
ggsave(
  here("figures/data_availability.pdf"),
  device = cairo_pdf,
  width = 11,
  height = 9
)

lddata_country <- read_csv(here("data/hivld.csv"))

lddata_country_plot <- lddata_country |>
  pivot_longer(
    cols = ld_rate:ld_rate_corrected,
    names_to = "reclassification",
    values_to = "ld_rate"
  ) |>
  mutate(
    cf = if_else(reclassification == "ld_rate_corrected", NA_real_, cf),
    reclassification = recode(
      reclassification,
      ld_rate = " Before reclassification",
      ld_rate_corrected = "After reclassification"
    )
  )

ggplot(lddata_country_plot) +
  aes(x = country, y = ld_rate, fill = reclassification) +
  geom_col(position = "dodge") +
  geom_text(
    aes(
      label = sprintf("%s", scales::percent(ld_rate, accuracy = 1))
    ),
    position = position_dodge(width = 0.9),
    vjust = 2,
    size = 3.5,
    color = "white",
    # bold text
    fontface = "bold"
  ) +
  geom_text(
    aes(label = scales::percent(cf, accuracy = 1)),
    vjust = -2,
    size = 4
  ) +
  geom_text(
    aes(label = if_else(!is.na(cf), sprintf('\u21b7'), NA_character_)),
    vjust = -0.5,
    size = 5,
    family = "Segoe UI Symbol"
  ) +
  labs(
    x = "Country",
    y = "Proportion diagnosed late (%)",
    fill = ""
  ) +
  theme_minimal(14) +
  theme(
    legend.position = "bottom",
    axis.text.x = element_text(angle = 45, hjust = 1),
    panel.grid.major.x = element_blank()
  ) +
  scale_y_continuous(
    expand = c(0, 0),
    limits = c(0, 0.75),
    labels = scales::percent_format(accuracy = 1)
  ) +
  scale_fill_brewer(palette = "Dark2", direction = -1)

ggsave(here("figures/ld_country.png"), width = 8, height = 6)
ggsave(
  here("figures/ld_country.pdf"),
  device = cairo_pdf,
  width = 8,
  height = 6,
  family = "Arial"
)

lddata_transmission <- read_csv(here("data/hivld_transmission.csv"))

lddata_transmission <- lddata_transmission |>
  mutate(
    pexp = factor(
      pexp,
      levels = c(
        "gbMSM",
        "Heterosexual (Female)",
        "Heterosexual (Male)",
        "PWID"
      )
    ),
    age_group = factor(
      age_group,
      levels = c("15-24", "25-34", "35-44", "45-54", "55-64", "65+")
    )
  )

ggplot(lddata_transmission) +
  aes(y = age_group, x = cf, fill = pexp) +
  geom_col(position = "dodge") +
  geom_text(
    aes(
      label = if_else(
        cf > 0.025,
        sprintf(
          "%s (n=%d)",
          scales::percent(cf, accuracy = 1),
          overall_evidence
        ),
        NA_character_
      )
    ),
    hjust = 1.1,
    color = "white",
    fontface = "bold",
    size = 4,
    position = position_dodge(width = 0.9)
  ) +
  geom_text(
    aes(
      label = if_else(
        cf <= 0.025,
        sprintf(
          "%s (n=%d)",
          scales::percent(cf, accuracy = 1),
          overall_evidence
        ),
        NA_character_
      )
    ),
    hjust = -0.15,
    color = "black",
    fontface = "bold",
    size = 4,
    position = position_dodge(width = 0.9)
  ) +
  labs(
    x = "Correction factor (%)",
    y = ""
  ) +
  theme_minimal(16) +
  theme(
    legend.position = "none",
    panel.grid.major.y = element_blank(),
    strip.placement = "outside"
  ) +
  scale_x_continuous(
    expand = c(0, 0),
    limits = c(0, 0.29),
    labels = scales::percent_format(accuracy = 1),
    position = "bottom"
  ) +
  scale_y_discrete(limits = rev) +
  facet_wrap(~pexp, ncol = 1, strip.position = "left") +
  scale_fill_manual(
    values = c(
      "gbMSM" = "#1B9E77",
      "Heterosexual (Female)" = "#D95F02",
      "Heterosexual (Male)" = "#7570B3",
      "PWID" = "#E7298A"
    )
  )

ggsave(here("figures/ld_transmission.png"), width = 10, height = 9)
ggsave(
  here("figures/ld_transmission.pdf"),
  device = cairo_pdf,
  width = 10,
  height = 9
)


# site of test

lddata_site <- read_csv(here("data/hivld_site.csv"))

ggplot(lddata_site) +
  aes(y = reorder(site, desc(cf)), x = cf) +
  geom_col(position = "dodge", fill = "#66A61E") +
  geom_text(
    aes(
      label = sprintf(
        "%s (n=%d)",
        scales::percent(cf, accuracy = 1),
        overall_evidence
      )
    ),
    hjust = 1.1,
    color = "white",
    fontface = "bold",
    size = 4,
    position = position_dodge(width = 0.9)
  ) +
  labs(
    x = "Correction factor (%)",
    y = ""
  ) +
  theme_minimal(16) +
  theme(
    legend.position = "none",
    panel.grid.major.y = element_blank(),
    strip.placement = "outside"
  ) +
  scale_x_continuous(
    expand = c(0, 0),
    limits = c(0, 0.29),
    labels = scales::percent_format(accuracy = 1),
    position = "bottom"
  ) +
  scale_y_discrete(limits = rev)

ggsave(here("figures/ld_site.png"), width = 12, height = 5)
ggsave(here("figures/ld_site.pdf"), device = cairo_pdf, width = 12, height = 5)

# lddata lab
lddata_lab <- read_csv(here("data/hivld_lab.csv")) |>
  filter(
    country %in% c("Czechia", "Germany", "Italy")
  )

lddata_lab_plot <- lddata_lab |>
  rename(upper_bound = cf) |>
  left_join(
    lddata_country |>
      select(country, lower_bound = cf) |>
      distinct(),
    by = "country"
  ) |>
  mutate(
    country = factor(country)
  )

lddata_lab_plot |>
  ggplot() +
  geom_errorbar(
    aes(
      y = fct_reorder(country, upper_bound),
      xmin = lower_bound,
      xmax = upper_bound
    ),
    width = 0.4,
    linewidth = 1
  ) +
  geom_text(
    aes(
      y = country,
      x = upper_bound,
      label = scales::percent(upper_bound, accuracy = 1)
    ),
    hjust = -0.4,
    size = 4
  ) +
  geom_text(
    aes(
      y = country,
      x = lower_bound,
      label = if_else(
        upper_bound == lower_bound,
        NA_character_,
        scales::percent(lower_bound, accuracy = 1)
      )
    ),
    hjust = 1.4,
    size = 4
  ) +
  labs(
    x = "Correction factor (%)",
    y = ""
  ) +
  theme_minimal(16) +
  theme(
    legend.position = "bottom",
    panel.grid.major.y = element_blank()
  ) +
  scale_x_continuous(
    expand = c(0, 0),
    limits = c(0, 0.35),
    labels = scales::percent_format(accuracy = 1),
    position = "top"
  )

ggsave(here("figures/ld_lab.png"), width = 10, height = 6)
ggsave(here("figures/ld_lab.pdf"), device = cairo_pdf, width = 10, height = 6)

# mi data
mi <- read_csv(here("data/mi.csv"))

mi |>
  mutate(imputation = "Range from multiple imputation") |>
  ggplot() +
  aes(
    y = fct_reorder(country, upper_bound),
    xmin = lower_bound,
    xmax = upper_bound,
    colour = imputation
  ) +
  geom_errorbar(width = 0.4, linewidth = 1) +
  geom_text(
    aes(
      y = country,
      x = upper_bound,
      label = scales::percent(upper_bound, accuracy = 1)
    ),
    hjust = 0.4,
    vjust = -1.8,
    size = 4,
    show.legend = FALSE
  ) +
  geom_text(
    aes(
      y = country,
      x = lower_bound,
      label = if_else(
        upper_bound == lower_bound,
        NA_character_,
        scales::percent(lower_bound, accuracy = 1)
      )
    ),
    hjust = 0.4,
    vjust = -1.8,
    size = 4,
    show.legend = FALSE
  ) +
  geom_point(
    data = lddata_country |> mutate(imputation = "Diagnoses as reported"),
    aes(y = country, x = cf, xmin = cf, xmax = cf),
    size = 4,
    shape = 15
  ) +
  geom_point(
    data = lddata_lab |> mutate(imputation = "Diagnoses with avidity results"),
    aes(y = country, x = cf, xmin = cf, xmax = cf),
    size = 4,
    shape = 17
  ) +
  labs(
    x = "Correction factor (%)",
    y = "",
    colour = "Method"
  ) +
  theme_minimal(16) +
  theme(
    legend.position = "top",
    panel.grid.major.y = element_blank()
  ) +
  scale_x_continuous(
    expand = c(0.1, 0),
    limits = c(0, 0.30),
    labels = scales::percent_format(accuracy = 1),
    position = "bottom"
  ) +
  scale_colour_manual(values = rev(c("#1B9E77", "#D95F02", "#000000"))) +
  guides(
    colour = guide_legend(
      reverse = T,
      title.position = "top",
      title.hjust = 0.5
    )
  )

ggsave(here("figures/ld_mi.png"), width = 10, height = 8)
ggsave(here("figures/ld_mi.pdf"), device = cairo_pdf, width = 10, height = 8)

# transmission data
transmission <- read_csv(here("data/transmission.csv"))

transmission_df <- transmission |>
  pivot_longer(
    cols = -c(category, value),
    names_to = "transmission",
    values_to = "n"
  ) |>
  mutate(
    transmission = factor(
      transmission,
      levels = c(
        "gbMSM",
        "HETERO (Female)",
        "HETERO (Male)",
        "PWID",
        "Other",
        "Unk"
      ),
      labels = c(
        "gbMSM",
        "Heterosexual (Female)",
        "Heterosexual (Male)",
        "PWID",
        "Other",
        "Unknown"
      )
    ),
    category = factor(
      category,
      levels = c(
        "Overall",
        "Country",
        "Year",
        "Age group",
        "Gender",
        "Site of test",
        "Region of origin"
      ),
      labels = c(
        "",
        "Country",
        "Year",
        "Age group",
        "Gender",
        "Site of test",
        "Region of origin"
      )
    )
  )

transmission_df |>
  ggplot() +
  aes(x = n, y = fct_rev(value), fill = fct_rev(transmission)) +
  geom_col(position = "fill") +
  labs(
    x = "Proportion (%)",
    y = "",
    fill = "Route of HIV transmission"
  ) +
  theme_minimal(16) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "top",
    strip.placement = "outside"
  ) +
  scale_x_continuous(
    labels = scales::percent_format(accuracy = 1),
    expand = expansion(c(0, 0.05)),
    position = "bottom"
  ) +
  facet_grid(
    rows = vars(category),
    scales = "free_y",
    space = "free",
    switch = "y"
  ) +
  scale_fill_manual(
    values = rev(c(
      "#1B9E77",
      "#D95F02",
      "#7570B3",
      "#E7298A",
      "#66A61E",
      "#D3D3D3"
    ))
  ) +
  guides(
    fill = guide_legend(reverse = T, title.position = "top", title.hjust = 0.5)
  )

ggsave(here("figures/transmission.png"), width = 12, height = 12)
ggsave(
  here("figures/transmission.pdf"),
  device = cairo_pdf,
  width = 12,
  height = 12
)

# Palette definition
brewer.pal(10, "Paired")
colorRampPalette(brewer.pal(7, "Dark2"))(9)

# country data
country <- read_csv(here("data/country.csv"))

country_df <- country |>
  pivot_longer(
    cols = -c(category, value),
    names_to = "country",
    values_to = "n"
  ) |>
  mutate(
    country = factor(
      country,
      levels = c(
        "Belgium",
        "Czechia",
        "Denmark",
        "Germany",
        "Greece",
        "Italy",
        "Netherlands",
        "Portugal",
        "Sweden"
      )
    ),
    category = factor(
      category,
      levels = c(
        "Overall",
        "Year",
        "Age group",
        "Gender",
        "Transmission",
        "Site of test",
        "Region of origin"
      ),
      labels = c(
        "",
        "Year",
        "Age group",
        "Gender",
        "Transmission",
        "Site of test",
        "Region of origin"
      )
    )
  ) |>
  filter(value != "Overall")

p1 <- country_df |>
  filter(category == "Year") |>
  ggplot() +
  aes(x = n, y = fct_rev(country), fill = fct_rev(value)) +
  geom_col(position = "fill") +
  labs(
    x = "Proportion (%)",
    y = "",
    fill = "Year of diagnosis"
  ) +
  theme_minimal(16) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "right",
    strip.placement = "outside"
  ) +
  scale_x_continuous(
    labels = scales::percent_format(accuracy = 1),
    expand = expansion(c(0, 0.05)),
    position = "bottom"
  ) +
  scale_fill_brewer(palette = "Dark2") +
  guides(
    fill = guide_legend(
      reverse = T,
      title.position = "top",
      title.hjust = 0.5,
      ncol = 2
    )
  )

p2 <- country_df |>
  filter(category == "Age group") |>
  ggplot() +
  aes(x = n, y = fct_rev(country), fill = fct_rev(value)) +
  geom_col(position = "fill") +
  labs(
    x = "Proportion (%)",
    y = "",
    fill = "Age group"
  ) +
  theme_minimal(16) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "right",
    strip.placement = "outside"
  ) +
  scale_x_continuous(
    labels = scales::percent_format(accuracy = 1),
    expand = expansion(c(0, 0.05)),
    position = "bottom"
  ) +
  scale_fill_brewer(palette = "Dark2") +
  guides(
    fill = guide_legend(
      reverse = T,
      title.position = "top",
      title.hjust = 0.5,
      ncol = 2
    )
  )

p3 <- country_df |>
  filter(category == "Gender") |>
  mutate(
    value = factor(
      value,
      levels = c("Female", "Male", "Transgender", "Unk"),
      labels = c("Female", "Male", "Transgender", "Unknown")
    )
  ) |>
  ggplot() +
  aes(x = n, y = fct_rev(country), fill = fct_rev(value)) +
  geom_col(position = "fill") +
  labs(
    x = "Proportion (%)",
    y = "",
    fill = "Gender"
  ) +
  theme_minimal(16) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "right",
    strip.placement = "outside"
  ) +
  scale_x_continuous(
    labels = scales::percent_format(accuracy = 1),
    expand = expansion(c(0, 0.05)),
    position = "bottom"
  ) +
  scale_fill_manual(
    values = rev(c("#1B9E77", "#E7298A", "#E6AB02", "#D3D3D3"))
  ) +
  guides(
    fill = guide_legend(
      reverse = T,
      title.position = "top",
      title.hjust = 0.5,
      ncol = 2
    )
  )

p4 <- country_df |>
  filter(category == "Transmission") |>
  mutate(
    value = factor(
      value,
      levels = c(
        "gbMSM",
        "HETERO (Female)",
        "HETERO (Male)",
        "PWID",
        "Other",
        "Unk"
      ),
      labels = c(
        "gbMSM",
        "Heterosexual (Female)",
        "Heterosexual (Male)",
        "PWID",
        "Other",
        "Unknown"
      )
    )
  ) |>
  ggplot() +
  aes(x = n, y = fct_rev(country), fill = fct_rev(value)) +
  geom_col(position = "fill") +
  labs(
    x = "Proportion (%)",
    y = "",
    fill = "Route of HIV transmission"
  ) +
  theme_minimal(16) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "right",
    strip.placement = "outside"
  ) +
  scale_x_continuous(
    labels = scales::percent_format(accuracy = 1),
    expand = expansion(c(0, 0.05)),
    position = "bottom"
  ) +
  scale_fill_manual(
    values = rev(c(
      "#1B9E77",
      "#D95F02",
      "#7570B3",
      "#E7298A",
      "#66A61E",
      "#D3D3D3"
    ))
  ) +
  guides(
    fill = guide_legend(
      reverse = T,
      title.position = "top",
      title.hjust = 0.5,
      ncol = 2
    )
  )

p5 <- country_df |>
  filter(category == "Site of test") |>
  mutate(
    value = factor(
      value,
      levels = c(
        "Community-based testing programme",
        "Accident and emergency department",
        "Infectious disease clinic",
        "Primary health care",
        "Sexual health or STI clinic",
        "Other hospital setting",
        "Other setting",
        "Undetermined or unknown"
      ),
      labels = c(
        "Community-based testing programme",
        "Accident and emergency department",
        "Infectious disease clinic",
        "Primary health care",
        "Sexual health or STI clinic",
        "Other hospital setting",
        "Other setting",
        "Unknown"
      )
    )
  ) |>
  ggplot() +
  aes(x = n, y = fct_rev(country), fill = fct_rev(value)) +
  geom_col(position = "fill") +
  labs(
    x = "Proportion (%)",
    y = "",
    fill = "Site of test"
  ) +
  theme_minimal(16) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "right",
    strip.placement = "outside"
  ) +
  scale_x_continuous(
    labels = scales::percent_format(accuracy = 1),
    expand = expansion(c(0, 0.05)),
    position = "bottom"
  ) +
  scale_fill_manual(
    values = c(
      "#D3D3D3",
      "#1B9E77",
      "#D95F02",
      "#7570B3",
      "#E7298A",
      "#66A61E",
      "#E6AB02",
      "#A6761D"
    )
  ) +
  guides(
    fill = guide_legend(
      reverse = T,
      title.position = "top",
      title.hjust = 0.5,
      ncol = 2
    )
  )

p6 <- country_df |>
  filter(category == "Region of origin") |>
  mutate(
    value = factor(
      value,
      levels = c(
        "Same as country of report",
        "Central Europe",
        "East Europe",
        "West Europe",
        "North Africa and Middle East",
        "Sub Saharan Africa",
        "Latin America and Caribbean",
        "South and South East Asia",
        "Abroad but sub continent unknown",
        "Unknown"
      ),
      labels = c(
        "Same as country of report",
        "Central Europe",
        "East Europe",
        "West Europe",
        "North Africa and Middle East",
        "Sub Saharan Africa",
        "Latin America and Caribbean",
        "South and South East Asia",
        "Abroad but sub continent unknown",
        "Unknown"
      )
    )
  ) |>
  ggplot() +
  aes(x = n, y = fct_rev(country), fill = fct_rev(value)) +
  geom_col(position = "fill") +
  labs(
    x = "Proportion (%)",
    y = "",
    fill = "Region of origin"
  ) +
  theme_minimal(16) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "right",
    strip.placement = "outside"
  ) +
  scale_x_continuous(
    labels = scales::percent_format(accuracy = 1),
    expand = expansion(c(0, 0.05)),
    position = "bottom"
  ) +
  scale_fill_manual(
    values = c(
      "#D3D3D3",
      "#A6CEE3",
      "#B2DF8A",
      "#33A02C",
      "#FB9A99",
      "#E31A1C",
      "#FDBF6F",
      "#FF7F00",
      "#CAB2D6",
      "#6A3D9A"
    )
  ) +
  guides(
    fill = guide_legend(
      reverse = T,
      title.position = "top",
      title.hjust = 0.5,
      ncol = 2
    )
  )

p1 / p2 / p3 / p5 / p6 + plot_layout(axes = "collect")

ggsave(here("figures/country.png"), width = 12, height = 10)
ggsave(here("figures/country.pdf"), device = cairo_pdf, width = 12, height = 10)

library(VennDiagram)

venn <- read_csv(here("data/venn.csv"))

# Expand data according to frequency (n) and assign unique IDs
venn_expanded <- venn |>
  uncount(n) |>
  mutate(id = row_number())

# select IDs where each category is "Yes"
lab <- venn_expanded |> filter(lab == "Yes") |> pull(id)
ln <- venn_expanded |> filter(ln == "Yes") |> pull(id)
clinical <- venn_expanded |>
  filter(clinical == "Yes" & reclassify == "Yes") |>
  pull(id)
non_lab <- venn_expanded |> filter(lab == "No") |> pull(id)
non_clinical <- venn_expanded |> filter(clinical == "No") |> pull(id)

# Chart
venn.diagram(
  x = list(lab, ln, clinical),
  category.names = c(
    "Laboratory evidence",
    "Last negative test",
    "Clinical evidence"
  ),
  filename = here("figures/venn_diagramm.png"),
  output = FALSE,
  imagetype = "png",
  height = 3000,
  width = 3000,
  resolution = 2000,
  compression = "lzw",
  lwd = 1,
  col = c("#440154ff", '#21908dff', '#FF7F00'),
  fill = c(
    alpha("#440154ff", 0.3),
    alpha('#21908dff', 0.3),
    alpha('#FF7F00', 0.3)
  ),
  cex = 0.41,
  fontfamily = "sans",
  cat.cex = 0.31,
  cat.default.pos = "outer",
  cat.pos = c(-27, 27, 135),
  cat.dist = c(0.055, 0.055, 0.085),
  cat.fontfamily = "sans",
  cat.col = c("#440154ff", '#21908dff', '#FF7F00'),
  rotation = 1
)
