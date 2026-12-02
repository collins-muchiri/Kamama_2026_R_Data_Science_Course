# Module 34 - Deployment basics: Shiny and Quarto publishing

**Estimated time:** 3-6 hours
**Prerequisites:** Module 33 (Git and GitHub)
**Track:** Required

## Learning Objectives

By the end of this module you will be able to:

1. Describe the output-sharing spectrum - a script file, a rendered report, and an interactive app - and choose the right level for a given audience.
2. Explain Shiny's input/output/reactive model and trace how one user action becomes exactly one recomputation and one redraw.
3. Build a complete Shiny app with `fluidPage()`, `selectInput()`, `sliderInput()`, and `plotOutput()`, driven by `renderPlot()` and a `reactive()` expression.
4. Say what `observeEvent()` is for, and when an action belongs in `observeEvent()` rather than in a `reactive()`.
5. Write a small Quarto document (.qmd), name its three parts (YAML options, prose, code cells), and render it with `quarto::quarto_render()` or the terminal command `quarto render`.
6. Compare the publishing options - Quarto Pub, GitHub Pages, and Posit Connect - and name where a Shiny app can and cannot be hosted.
7. Decide when a static report serves readers better than an interactive app, and justify the choice in one sentence.

## 1. The output-sharing spectrum

Every analysis ends in a hand-off, and the hand-off has three levels. A script file is for people who run code: cheapest to produce, hardest to read. A rendered report - HTML, Word, PDF - is for people who read: it fixes the numbers and the figures into one document anyone can open. An interactive app is for people who explore: the audience chooses the country, the year range, the outcome, and the app recomputes live.

Interactivity is valuable, and it is also expensive. A report is a file you can email or commit; an app must run R somewhere, for every visitor, every session. The craft is matching the level to the audience, not defaulting to the flashiest one.

```r
# install.packages("shiny")    # run once, first time only
# install.packages("ggplot2")  # run once, first time only
# install.packages("quarto")   # run once, first time only (R interface to Quarto)
library(shiny)
library(ggplot2)

source(file.path("data", "gapminder", "load_data.R"))

nrow(gapminder)                    # 1704: 142 countries x 12 five-year steps
length(unique(gapminder$country))  # 142 countries
range(gapminder$year)              # 1952 2007: the app's slider bounds
```

## 2. Shiny in one sentence: input, output, reactive

A Shiny app is an R program that re-runs pieces of itself when the user acts. The browser sends an input value; the server recomputes everything that depends on it; the browser receives the updated output. Three words carry the whole design. Inputs are what the user controls. Outputs are what R draws or prints. Reactive expressions are the wiring that knows which outputs depend on which inputs.

```r
# The mental model, as a chain (illustrative, not runnable):
#   input$country  ->  reactive filter  ->  output$life_plot
#        (user)         (server)              (browser)
#
# Change the country and only the code that reads input$country
# re-runs; everything else stays untouched. That selective re-run
# is what makes Shiny feel instant instead of script-like.
```

Every app you build this module follows the same shape, whether it has three controls or thirty: collect inputs, wire them through reactives, render outputs.

## 3. The app's picture, drawn standalone

Before building the app, draw exactly what it will show: a life-expectancy line for one country between two years. The module script draws this plot first so the file runs top to bottom - the app itself needs `shinyApp()` to launch, and that line stays commented out so nothing blocks the console.

```r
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
```

If a plot is not worth building standalone, it is not worth putting in an app. Prototyping the picture first catches wrong encodings and bad labels before they are buried inside reactive code.

## 4. The ui: what the user sees

The ui describes the page. `fluidPage()` is the canvas; `sidebarLayout()` splits it into a control panel and a display panel. Inside `sidebarPanel()` live the inputs - here a `selectInput()` for the country and a `sliderInput()` for the year range. Inside `mainPanel()` sits the output slot that the server will fill.

```r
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
```

Two habits to keep for life. The `inputId` strings (`"country"`, `"years"`, `"life_plot"`) are the handles the server uses, so they must match exactly on both sides. And the choices come from the data - `sort(unique(...))` for the menu, `min()` and `max()` for the slider bounds - so the app cannot offer a country or year that does not exist.

## 5. The server: reactive data and renderPlot

The server is a function that runs behind the page. A `reactive()` expression computes the filtered data once and caches it; every output that reads it re-runs when the inputs behind it change. `renderPlot()` fills the `plotOutput` slot named `"life_plot"`.

```r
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
```

Note that the reactive is read like a function - `country_data()` with parentheses - even though it behaves like a cached data frame. That call is the moment Shiny checks whether the underlying inputs changed and, if so, recomputes.

`reactive()` and `observeEvent()` answer different questions, and mixing them up is the classic beginner bug:

```r
# reactive() computes a VALUE that outputs and other reactives read.
# observeEvent() performs an ACTION in response to one event - writing
# a file, showing a dialog, logging a click:
#
#   observeEvent(input$update_btn, {
#     message("User clicked Update; side effects go here.")
#   })
#
# Rule of thumb: values with reactive(), actions with observeEvent().
```

## 6. Launching and sharing the app

Launching is one line - but it opens an interactive session that blocks the console until you close the app, which is why the script keeps it commented out:

```r
# shinyApp(ui, server)   # uncomment to launch the gapminder explorer
```

To share an app, package it as one file named `app.R` inside its own folder, together with any files it needs - the loader line, the `ui`, the `server`, and the final `shinyApp(ui, server)` call. This app-as-app.R layout is what every hosted deployment expects:

```r
# app_folder/
#   app.R        # load data, define ui and server, call shinyApp(ui, server)
#
# runApp("app_folder")                # run it locally
# rsconnect::deployApp("app_folder")  # publish to shinyapps.io (needs an account)
```

Where apps can live: shinyapps.io and Posit Connect run Shiny for you; the open-source Shiny Server can run on your own machine. Where they cannot: GitHub Pages and Quarto Pub host static files only - they cannot run R per visitor. An app is a running service with running costs; budget attention for it accordingly.

## 7. Quarto: anatomy of a .qmd

Quarto is the publishing system behind the report level of the spectrum. A `.qmd` file has three parts: a YAML block between `---` lines holding options such as the title and output format; markdown prose; and fenced code cells that run when the document renders. Rendering runs every cell in a fresh session and weaves results into the finished file, so the document can never drift from the code.

````markdown
---
title: "ToothGrowth at a glance"
format: html
---

## The data

The built-in `ToothGrowth` data frame holds `r nrow(ToothGrowth)`
observations of tooth length under two supplements at three doses.

```{r}
aggregate(len ~ supp, data = ToothGrowth, FUN = mean)
```
````

The module script writes a small note in exactly this shape to `outputs/quarto/toothgrowth_note.qmd`, then renders it - so you can watch the whole render cycle without opening an editor first.

## 8. Rendering: html, docx, pdf

Render from R with `quarto::quarto_render()`, or from a terminal with `quarto render`. HTML is the default format; `format: docx` produces a Word document; `format: pdf` additionally requires LaTeX, which Quarto can install for you with `quarto install tinytex` in a terminal.

The script guards the render on the Quarto CLI being available, with an informative message when it is not:

```r
quarto_dir <- file.path("outputs", "quarto")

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
}
```

The guard pattern from Module 30 reappears here: a batch step that needs an external tool checks for the tool first and says clearly what it would have done. The terminal equivalent of the render is `quarto render outputs/quarto/toothgrowth_note.qmd` - same document, same result.

## 9. Publishing and choosing well

For static documents there are three common homes. Quarto Pub is the fastest: run `quarto publish`, create a free account at quarto.pub, and the document is online. GitHub Pages fits when the report belongs with its repository - `quarto publish gh-pages`, or render the site into the repo and enable Pages in the settings. Posit Connect is the organizational option, for reports and apps inside an institution.

Choosing between the levels is a three-question test. Does the reader need to change anything? If yes, an app. Do the numbers need to update when the data changes? If yes, a parameterized report (Module 30) or a Quarto document. Is it one fixed message for one audience? Then a static report, shared as a file. The gapminder explorer earns its interactivity because country and year range are genuinely the reader's choices; a monthly county snapshot does not need a slider.

## Key Takeaways

- The sharing spectrum runs script file, rendered report, interactive app; each step up buys the reader convenience and costs you hosting and maintenance.
- Shiny's model is input, output, reactive: the browser sends `input$...`, the server recomputes dependents through reactives, and `renderPlot()`-style renderers redraw the named outputs.
- `reactive()` computes and caches a value that outputs read with parentheses; `observeEvent()` performs a side-effecting action in response to one event, usually a button.
- A deployable app is a folder with one `app.R` (data, ui, server, `shinyApp(ui, server)`), publishable via `rsconnect::deployApp()`, Posit Connect, or a self-hosted Shiny Server; static hosts cannot run apps.
- A `.qmd` is YAML options plus prose plus code cells; `quarto::quarto_render()` (or `quarto render`) runs the cells fresh; html and docx need nothing extra, pdf needs LaTeX.
- Quarto Pub, GitHub Pages, and Posit Connect cover the static publishing cases; choose the app level only when the reader truly must interact.

## Checklist before Module 35

- [ ] I can name the three levels of the output-sharing spectrum and say what each costs and buys.
- [ ] I built the gapminder explorer ui and server and can trace one input change to exactly one re-render.
- [ ] I can explain what `reactive()` caches, why the reactive is called with parentheses, and when `observeEvent()` is the right tool.
- [ ] I know what belongs in `app.R` and can name two hosts that can run a Shiny app and two that cannot.
- [ ] I rendered a `.qmd` to HTML with `quarto::quarto_render()` behind a CLI guard, or I know exactly what the missing-CLI message says.
- [ ] I ran the exercises and checked my answers against the solutions.

**Next:** Module 35 - Capstone project: scoping and data selection, where Phase 4 begins and you choose the dataset your final project will be built on.

## Free YouTube video and hands-on practice

Open the [free Module 34 video walkthrough and practical task](../../resources/youtube-practice-pathway.md#module-34-deployment-with-shiny-and-quarto). Recreate the technique yourself, complete the build task, and save your script plus output as a reproducible learning artifact. The video is optional reinforcement; this lesson and its exercises remain the source of truth.
