# ============================================================
# Module 34 - Deployment basics: Shiny and Quarto publishing
# Course: Kamama_2026_R_Data_Science_Course
#
# Run this file top to bottom (Ctrl+Enter line by line, or
# select all and click Run). Expected outputs are shown as
# comments. A fresh session is assumed.
# Working directory: the course project root (the folder that
# contains README.md).
#
# NOTE: the launch line shinyApp(ui, server) near the end of the
# Shiny section is COMMENTED OUT on purpose. Uncommenting it
# launches an interactive app that holds the console until you
# close the app window. Everything before that line runs
# standalone, so the file still executes top to bottom without
# launching anything.
# ============================================================

# install.packages("shiny")    # run once, first time only
# install.packages("ggplot2")  # run once, first time only
# install.packages("quarto")   # run once, first time only (R interface to the Quarto CLI)
library(shiny)
library(ggplot2)

# ---- 1. Setup: the data the app will serve -------------------

source(file.path("data", "gapminder", "load_data.R"))

nrow(gapminder)                    # 1704: 142 countries x 12 five-year steps
length(unique(gapminder$country))  # 142 countries
range(gapminder$year)              # 1952 2007: the slider's bounds

# ---- 2. The output-sharing spectrum --------------------------

# Three levels, one audience question each:
#   script file  -> for people who RUN code (Modules 22 and 29)
#   report       -> for people who READ (R Markdown in Module 30,
#                   Quarto in this module)
#   app          -> for people who EXPLORE (Shiny, this module)
# Each step up buys the reader convenience and costs you hosting
# and maintenance. Choose the lowest level that serves the reader.

# ---- 3. The app's picture, drawn standalone ------------------

# Build the exact figure the app will render BEFORE wrapping it in
# reactive code; if it is not worth building standalone, it is not
# worth putting in an app.
kenya <- gapminder |> filter(country == "Kenya")

nrow(kenya)   # 12: the five-year steps from 1952 through 2007

p_explorer <- ggplot(kenya, aes(x = year, y = lifeExp)) +
  geom_line(linewidth = 1, colour = "forestgreen") +
  labs(
    title = "Life expectancy in Kenya, 1952-2007",
    x = "Year",
    y = "Life expectancy (years)"
  ) +
  theme_minimal()

p_explorer
#> one rising line from 1952 to 2007, one point per five-year step

dir.create("outputs", showWarnings = FALSE)
ggsave(
  file.path("outputs", "gapminder_explorer_preview.png"),
  plot = p_explorer, width = 6, height = 4, dpi = 300
)
# -> a 1800 x 1200 pixel PNG (6 x 4 inches at 300 dpi)

# ---- 4. The ui: what the user sees ---------------------------

# Inputs live in the sidebar; the output slot sits in the main
# panel. The inputId strings ("country", "years", "life_plot") are
# the handles the server uses, so both sides must spell them alike.
ui <- fluidPage(
  titlePanel("Gapminder explorer"),
  sidebarLayout(
    sidebarPanel(
      selectInput(
        inputId = "country",
        label   = "Country",
        choices = sort(unique(as.character(gapminder$country)))
      ),
      sliderInput(
        inputId = "years",
        label   = "Year range",
        min     = min(gapminder$year),
        max     = max(gapminder$year),
        value   = c(1952, 2007),
        step    = 5
      )
    ),
    mainPanel(
      plotOutput("life_plot", height = "300px")
    )
  )
)

ui
#> the ui object: a nested list describing the page, not yet drawn

# ---- 5. The server: reactive data and renderPlot -------------

# A reactive() computes a VALUE and caches it; outputs that read it
# re-run only when the inputs behind it change. It is READ like a
# function: country_data(), with parentheses.
server <- function(input, output, session) {
  country_data <- reactive({
    gapminder |>
      filter(
        country == input$country,
        year >= input$years[1],
        year <= input$years[2]
      )
  })

  output$life_plot <- renderPlot({
    ggplot(country_data(), aes(x = year, y = lifeExp)) +
      geom_line(linewidth = 1, colour = "forestgreen") +
      geom_point(size = 2) +
      labs(title = input$country, x = "Year", y = "Life expectancy (years)") +
      theme_minimal()
  })
}

server
#> the server function: defined here, runs only inside shinyApp()

# reactive() vs observeEvent():
#   reactive()   -> computes a value other code reads and reuses
#   observeEvent(input$button_id, { ... }) -> performs an ACTION in
#     response to one event (write a file, show a dialog, log a
#     click), usually wired to an actionButton()
# Rule of thumb: values with reactive(), actions with observeEvent().

# ---- 6. Launching and sharing the app ------------------------

# The launch line is commented out so this file runs top to bottom.
# Uncomment it in an interactive session to open the explorer:
# shinyApp(ui, server)

# To deploy: save ONE file named app.R in its own folder containing
# the loader line, this ui, this server, and shinyApp(ui, server):
#   app_folder/
#     app.R
# Then either of these runs/publishes it:
#   runApp("app_folder")                # run locally
#   rsconnect::deployApp("app_folder")  # publish to shinyapps.io
# Posit Connect and a self-hosted Shiny Server also run apps;
# GitHub Pages and Quarto Pub are static hosts and CANNOT run one.

# ---- 7. Quarto: write a small .qmd ---------------------------

# A .qmd has three parts: YAML options between --- lines, markdown
# prose, and fenced code cells. Rendering runs every cell fresh and
# weaves the results into the finished document.
quarto_dir <- file.path("outputs", "quarto")
dir.create(quarto_dir, showWarnings = FALSE, recursive = TRUE)

qmd_lines <- c(
  "---",
  "title: \"ToothGrowth at a glance\"",
  "format: html",
  "---",
  "",
  "## The data",
  "",
  "The built-in `ToothGrowth` data frame holds `r nrow(ToothGrowth)`",
  "observations of tooth length under two supplements (VC and OJ)",
  "at three doses.",
  "",
  "```{r}",
  "aggregate(len ~ supp, data = ToothGrowth, FUN = mean)",
  "```",
  "",
  "The chunk above computes the means at render time, so the report",
  "can never drift from the code that produced it."
)
writeLines(qmd_lines, file.path(quarto_dir, "toothgrowth_note.qmd"))

file.exists(file.path(quarto_dir, "toothgrowth_note.qmd"))
#> TRUE: the template is on disk, ready to render

# ---- 8. Render the .qmd (guarded) ----------------------------

# Render from R with quarto::quarto_render(), or from a terminal with
#   quarto render outputs/quarto/toothgrowth_note.qmd
# Formats: format: html (default), format: docx (Word); format: pdf
# additionally needs LaTeX (quarto install tinytex in a terminal).
quarto_available <- nzchar(Sys.which("quarto"))

if (quarto_available) {
  quarto::quarto_render(
    input = file.path(quarto_dir, "toothgrowth_note.qmd"),
    quiet = TRUE
  )
  file.exists(file.path(quarto_dir, "toothgrowth_note.html"))
  #> TRUE once the render has succeeded
} else {
  message("Quarto CLI not found on PATH; the render step was skipped.")
  message("Install Quarto from https://quarto.org/docs/get-started/")
  message("and re-run section 8 to produce the HTML.")
}

# ---- 9. Publishing options and the choice --------------------

# Static documents, three common homes:
#   Quarto Pub      -> quarto publish, free account at quarto.pub
#   GitHub Pages    -> quarto publish gh-pages, or render into the
#                      repo and enable Pages in its settings
#   Posit Connect   -> the organizational server, reports and apps
# Interactive apps, two common homes:
#   shinyapps.io    -> rsconnect::deployApp("app_folder")
#   Posit Connect   -> or a self-hosted Shiny Server
#
# The choice in one test:
#   reader must change something   -> app
#   numbers refresh with the data  -> parameterized report (Module 30)
#   one fixed message, one audience-> static report, shared as a file

# Done. Tick Module 34 in PROGRESS.md and move to the exercises.
