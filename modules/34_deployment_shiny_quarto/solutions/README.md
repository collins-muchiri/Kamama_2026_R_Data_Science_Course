# Module 34 - Solutions

Open this file only after attempting the exercises in `exercises/README.md`. Your console formatting may differ slightly; the values are what matter.

Shared setup for every solution:

```r
library(shiny)
library(ggplot2)

source(file.path("data", "gapminder", "load_data.R"))

dir.create("outputs", showWarnings = FALSE)
```

## Exercise 1 - Prototype before you reactify

```r
make_explorer_plot <- function(country_name) {
  one <- gapminder |> filter(country == country_name)
  nrow(one)   # 12 for every country: 12 five-year steps each
  ggplot(one, aes(x = year, y = lifeExp)) +
    geom_line(linewidth = 1, colour = "forestgreen") +
    labs(
      title = paste("Life expectancy in", country_name, "1952-2007"),
      x = "Year", y = "Life expectancy (years)"
    ) +
    theme_minimal()
}

p_kenya  <- make_explorer_plot("Kenya")   # 12 rows behind the line
p_japan  <- make_explorer_plot("Japan")   # 12 rows
p_brazil <- make_explorer_plot("Brazil")  # 12 rows

p_japan

ggsave(
  file.path("outputs", "japan_explorer_preview.png"),
  plot = p_japan, width = 6, height = 4, dpi = 300
)
file.exists(file.path("outputs", "japan_explorer_preview.png"))
#> TRUE
```

Every country has exactly 12 rows because gapminder observes each one at the same twelve five-year steps, so the filtered count is the same each time. Prototyping as a function here is a preview of the app: the country name is already a parameter, exactly what `input$country` will become.

## Exercise 2 - A one-continent menu

```r
african_countries <- sort(unique(
  as.character(gapminder$country[gapminder$continent == "Africa"])
))

length(african_countries)
#> computed: the number of distinct African countries in the data

ui_africa <- fluidPage(
  titlePanel("Gapminder explorer: Africa"),
  sidebarLayout(
    sidebarPanel(
      selectInput(
        inputId = "country",
        label   = "Country",
        choices = african_countries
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
    mainPanel(plotOutput("life_plot", height = "300px"))
  )
)
```

The server needs no change because it was written against the input handle `"country"`, not against any particular list of choices; shrinking the menu only changes what the browser offers. This is the payoff of deriving choices from the data: the ui can be re-scoped without touching the reactive logic behind it.

## Exercise 3 - Add a text output

```r
server_text <- function(input, output, session) {
  country_data <- reactive({
    gapminder |>
      filter(
        country == input$country,
        year >= input$years[1],
        year <= input$years[2]
      )
  })

  latest_lifeexp <- reactive({
    country_data()$lifeExp[which.max(country_data()$year)]
  })

  output$life_plot <- renderPlot({
    ggplot(country_data(), aes(x = year, y = lifeExp)) +
      geom_line(linewidth = 1, colour = "forestgreen") +
      geom_point(size = 2) +
      labs(title = input$country, x = "Year", y = "Life expectancy (years)") +
      theme_minimal()
  })

  output$latest_label <- renderText({
    paste0(
      input$country, " reaches ", round(latest_lifeexp(), 1),
      " years in ", max(country_data()$year), "."
    )
  })
}

ui_text <- fluidPage(
  titlePanel("Gapminder explorer"),
  sidebarLayout(
    sidebarPanel(
      selectInput(
        inputId = "country", label = "Country",
        choices = sort(unique(as.character(gapminder$country)))
      ),
      sliderInput(
        inputId = "years", label = "Year range",
        min = min(gapminder$year), max = max(gapminder$year),
        value = c(1952, 2007), step = 5
      )
    ),
    mainPanel(
      textOutput("latest_label"),
      plotOutput("life_plot", height = "300px")
    )
  )
)

# shinyApp(ui_text, server_text)   # left commented, as in the lesson
```

When the slider moves, `latest_lifeexp` recomputes, because it reads `country_data()`, which depends on `input$years` - but the sentence it builds changes only if the latest year actually left the filtered range. Moving the lower slider bound, for instance, recomputes both reactives yet usually redraws the same text, a concrete case of recomputation without visible change.

## Exercise 4 - Toggle the points

```r
server_points <- function(input, output, session) {
  country_data <- reactive({
    gapminder |>
      filter(
        country == input$country,
        year >= input$years[1],
        year <= input$years[2]
      )
  })

  output$life_plot <- renderPlot({
    p <- ggplot(country_data(), aes(x = year, y = lifeExp)) +
      geom_line(linewidth = 1, colour = "forestgreen") +
      labs(title = input$country, x = "Year", y = "Life expectancy (years)") +
      theme_minimal()
    if (isTRUE(input$show_points)) {
      p <- p + geom_point(size = 2)
    }
    p
  })
}

ui_points <- fluidPage(
  titlePanel("Gapminder explorer"),
  sidebarLayout(
    sidebarPanel(
      selectInput(
        inputId = "country", label = "Country",
        choices = sort(unique(as.character(gapminder$country)))
      ),
      sliderInput(
        inputId = "years", label = "Year range",
        min = min(gapminder$year), max = max(gapminder$year),
        value = c(1952, 2007), step = 5
      ),
      checkboxInput(inputId = "show_points", label = "Show points", value = FALSE)
    ),
    mainPanel(plotOutput("life_plot", height = "300px"))
  )
)

# shinyApp(ui_points, server_points)  # uncomment to launch the app
```

`renderPlot()` re-runs because it reads `input$show_points` inside its own body - Shiny tracks every input read, not only data-shaping ones. The plot's data never changes when the checkbox flips, but the drawing instructions do, and Shiny re-renders the whole output whenever any value it read has changed.

## Exercise 5 - Write and render your own .qmd

```r
quarto_dir <- file.path("outputs", "quarto")
dir.create(quarto_dir, showWarnings = FALSE, recursive = TRUE)

qmd_lines <- c(
  "---",
  "title: \"Life expectancy by continent, 2007\"",
  "format: html",
  "---",
  "",
  "The table below is computed at render time from the course",
  "gapminder data, so it can never drift from the code.",
  "",
  "```{r}",
  "source(file.path(\"..\", \"..\", \"data\", \"gapminder\", \"load_data.R\"))",
  "gap_2007 <- gapminder |> filter(year == 2007)",
  "aggregate(lifeExp ~ continent, data = gap_2007, FUN = mean)",
  "```",
  "",
  "The relative path climbs two levels because a render runs with",
  "the working directory set to the folder holding this document."
)
writeLines(qmd_lines, file.path(quarto_dir, "lifeexp_by_continent.qmd"))

quarto_available <- nzchar(Sys.which("quarto"))

if (quarto_available) {
  quarto::quarto_render(
    input = file.path(quarto_dir, "lifeexp_by_continent.qmd"),
    quiet = TRUE
  )
  html_path <- file.path(quarto_dir, "lifeexp_by_continent.html")
  file.exists(html_path)
  #> TRUE once the render has succeeded
  round(file.size(html_path) / 1024, 1)
  #> the rendered size in KB (computed from your own render)
} else {
  message("Quarto CLI not found on PATH.")
  message("Install it from https://quarto.org/docs/get-started/ and re-run.")
}
```

The chunk must load its own data because a render runs in a fresh session with the working directory set to the document's folder - the same lesson as the parameterized templates of Module 30. The guard keeps the exercise honest on machines without the CLI: you get a clear instruction instead of a cryptic error.

## Exercise 6 - Report or app?

```r
if (nzchar(Sys.which("quarto"))) {
  quarto::quarto_render(
    input          = file.path("outputs", "quarto", "lifeexp_by_continent.qmd"),
    output_format  = "docx",
    quiet          = TRUE
  )
  file.exists(file.path("outputs", "quarto", "lifeexp_by_continent.docx"))
  #> TRUE once the Word version exists
} else {
  message("Quarto CLI not found on PATH; the docx render was skipped.")
}
```

A worked choice: for the county health officer, the static report wins - one fixed monthly message, no hosting to maintain, and a file that can be archived and quoted. For the classroom, the Shiny app wins - the students' task is to explore their own choices, and one hosted app serves many users at once. Hosting follows the audience: a file costs nothing per reader, an app costs a running R session per visitor, so the interactivity must earn its keep. A question that genuinely needs an app is one where the reader's own choice changes the answer - comparing countries they pick themselves; a question that a report serves better has one answer the author can state and defend.

## Where to go next

Tick Module 34 in `PROGRESS.md`. If any solution still feels unclear, re-run the lesson examples for that topic before moving to Module 35.
