# Module 34 - Exercises

Work through these in order. Write your code in a new script (`exercises.R`) inside this module folder, run every line, and only then compare with `solutions/README.md`. Difficulty labels: (Easy) checks the lesson directly, (Medium) combines two ideas, (Hard) requires synthesis.

Start every session with this setup block so all exercises run:

```r
library(shiny)
library(ggplot2)

source(file.path("data", "gapminder", "load_data.R"))
```

## Exercise 1 - Prototype before you reactify (Easy)

1. Build the standalone explorer plot from the lesson for three countries in turn - Kenya, Japan, and Brazil - assigning each to `p_kenya`, `p_japan`, and `p_brazil`.
2. Print the row count for each country's filtered data before plotting it.
3. Save the Japan plot to `outputs/japan_explorer_preview.png` with `ggsave()` and confirm with `file.exists()`.

## Exercise 2 - A one-continent menu (Easy)

1. Build a second ui object, `ui_africa`, identical to the lesson's except that the `selectInput()` choices are the African countries only (filter `gapminder` to `continent == "Africa"`, then `sort(unique(...))`).
2. Print the number of choices in the menu with `length()`.
3. In a comment, explain why the server function needs no changes to serve this smaller menu.

## Exercise 3 - Add a text output (Medium)

1. Extend the lesson's server with a `reactive()` named `latest_lifeexp` that returns the selected country's `lifeExp` in the most recent year available for that country (use `max()` on the filtered year).
2. Add `output$latest_label <- renderText({ ... })` that builds a sentence from the reactive and `input$country`, and add `textOutput("latest_label")` to `mainPanel()` of a new ui.
3. In a comment, trace what happens to `latest_lifeexp` and `latest_label` when the user moves the year slider - which one recomputes, and why?

## Exercise 4 - Toggle the points (Medium)

1. Add `checkboxInput(inputId = "show_points", label = "Show points", value = FALSE)` to the sidebar and make `renderPlot()` add `geom_point()` only when `input$show_points` is `TRUE` (use `if ()` inside the render).
2. Rebuild the launch line as a comment: `# shinyApp(ui_points, server_points)` - leave it commented so the script still runs top to bottom, and note in a comment what launching it would do.
3. In a comment, explain why `renderPlot()` re-runs when the checkbox flips, even though the checkbox never appears in the plot's data.

## Exercise 5 - Write and render your own .qmd (Medium)

1. Use `writeLines()` to create `outputs/quarto/lifeexp_by_continent.qmd` with a YAML block (`title`, `format: html`), a short prose paragraph, and one R chunk that loads gapminder from the course data folder and prints the 2007 mean life expectancy per continent (compute with `aggregate()` or dplyr; the chunk must load its own data, as a render runs in a fresh session).
2. Guard the render on `nzchar(Sys.which("quarto"))`; when the CLI is missing, `message()` an informative instruction instead of rendering.
3. When the render runs, confirm the HTML exists with `file.exists()` and print its size in KB with `file.size()`.

## Exercise 6 - Report or app? (Hard)

1. Re-render your Exercise 5 document to Word by calling `quarto::quarto_render()` with `output_format = "docx"` (same guard as before).
2. Write a four-sentence comment choosing a static report or a Shiny app for each of two audiences: (a) a county health officer who reads one summary each month, and (b) a classroom of students who want to pick their own countries. Justify each choice with one reason about hosting and one about the reader.
3. Write one final comment naming a dataset question from your own interests that genuinely needs an app, and one that a static report serves better.
