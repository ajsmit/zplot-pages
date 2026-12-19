# Run every help example and keep its code, printed output and figures for the reference pages.
library(zplot)
src <- "../zplot/man"
stopifnot(as.character(packageVersion("zplot")) == read.dcf("../zplot/DESCRIPTION")[1,"Version"])
unlink("source/worked", recursive = TRUE)
unlink("img/reference", recursive = TRUE)
dir.create("source/worked")
dir.create("img/reference")
esc <- function(x) gsub(">", "&gt;", gsub("<", "&lt;", gsub("&", "&amp;", x, fixed = TRUE), fixed = TRUE), fixed = TRUE)
block <- function(text, open) {
    text <- strsplit(sub("\n+$", "", paste(text, collapse = "")), "\n")[[1]]
    if (grepl("output", open) && length(text) > 30) {
        lines <- trimws(text, which = "right")
        return(paste0(open, esc(paste(lines[1:15], collapse = "\n")), "</code></pre>",
                      "<details><summary>Show the remaining ", length(lines) - 15, " lines</summary>",
                      open, esc(paste(lines[-(1:15)], collapse = "\n")), "</code></pre></details>"))
    }
    text <- paste(trimws(text, which = "right"), collapse = "\n")
    if (nzchar(text)) paste0(open, esc(text), "</code></pre>") else NULL
}
# The page is the default of zsave(), 180 by 120 mm. A sheet needs 180 by 180 mm.
height <- 120
device <- function(file) ragg::agg_png(file, 180, height, units = "mm", res = 150)
run <- function(code) {
    for (height in c(120, 180)) {
        height <<- height
        device(tempfile(fileext = ".png"))
        dev.control("enable")
        set.seed(1)
        env <- new.env(parent = globalenv())
        steps <- evaluate::evaluate(code, envir = env, new_device = FALSE, stop_on_error = 1L)
        dev.off()
        if (!any(vapply(steps, inherits, TRUE, "error"))) break
    }
    if (topic == "zsave") {
        for (dest in c("paper", "slide")) {
            pdf <- env[[dest]]
            preview <- file.path("img/reference", paste0("zsave-", dest))
            status <- system2("pdftoppm", c("-singlefile", "-scale-to", "1050", "-png", shQuote(pdf), preview))
            stopifnot(status == 0, file.exists(paste0(preview, ".png")))
        }
    }
    steps
}
for (file in list.files(src, pattern = "[.]Rd$", full.names = TRUE)) {
    topic <- sub("[.]Rd$", "", basename(file))
    script <- tempfile()
    tools::Rd2ex(file, script, commentDontrun = TRUE)
    if (!file.exists(script)) next
    code <- readLines(script)
    code <- code[-seq_len(grep("^### \\*\\* Examples", code))]
    code <- code[cumsum(nzchar(code)) > 0 & rev(cumsum(rev(nzchar(code)))) > 0]
    # Give file-based examples reproducible inputs and keep the interactive app closed.
    input <- file.path("source/inputs", paste0(topic, ".R"))
    if (file.exists(input)) code <- readLines(input)
    if (topic %in% c("zosm", "zfeatures")) {
        code <- c(readLines("source/inputs/network.R"), if (topic == "zosm") "names(layers)" else
            c('roads <- zfeatures(layers$network, scale = 50000, min_mm = 5)', 'attr(roads, "selection")'))
    }
    if (topic == "zelevation") code <- sub("^##D ", "", grep("^##D ", code, value = TRUE))
    if (topic %in% c("zearth_data", "zdetail")) {
        code <- sub('Sys.getenv("ZPLOT_CACHE")', 'system.file("earth", package = "zplot")', code, fixed = TRUE)
        code <- c(code, if (topic == "zdetail") "p" else "land")
    }
    steps <- run(code)
    # An example that only assigns its result gains a last line that shows the result.
    shown <- function(steps) any(!vapply(steps, inherits, TRUE, "source"))
    name <- regmatches(code, regexec("^\\s*([A-Za-z.][A-Za-z0-9._]*)\\s*<-", code))
    name <- vapply(name[lengths(name) > 0], `[`, "", 2)
    if (!shown(steps) && length(name)) {
        more <- run(c(code, "", name[length(name)]))
        text <- unlist(more[vapply(more, is.character, TRUE)])
        # A temporary file path or a failed lookup is no result to show.
        if (shown(more) && !any(vapply(more, inherits, TRUE, "error")) && !any(grepl(tempdir(), text, fixed = TRUE))) steps <- more
    }
    html <- character()
    pending <- character()
    figures <- 0
    flush <- function() {
        html <<- c(html, block(pending, "<pre><code class='language-R'>"))
        pending <<- character()
    }
    for (step in steps) {
        if (inherits(step, "source")) {
            pending <- c(pending, step$src)
        } else if (inherits(step, "recordedplot")) {
            flush()
            figures <- figures + 1
            name <- sprintf("%s-%d.png", topic, figures)
            device(file.path("img/reference", name))
            replayPlot(step)
            dev.off()
            html <- c(html, sprintf('<figure><a href="../img/reference/%s"><img src="../img/reference/%s" loading="lazy" alt="Figure %d drawn by the example code for %s."></a></figure>', name, name, figures, topic))
        } else if (inherits(step, "error")) {
            stop("The example for ", topic, " failed: ", conditionMessage(step))
        } else {
            flush()
            text <- if (is.character(step)) step else paste0(if (inherits(step, "warning")) "Warning: ", conditionMessage(step), "\n")
            html <- c(html, block(text, "<pre class='output'><code>"))
        }
    }
    flush()
    if (topic == "zsave") {
        html <- c(html, sprintf('<figure><a href="../img/reference/zsave-%s.png"><img src="../img/reference/zsave-%s.png" loading="lazy" alt="A line through five observations."></a><figcaption>%s</figcaption></figure>',
            c("paper", "slide"), c("paper", "slide"), c("A4 column", "Monochrome slide")))
    }
    if (file.exists(input) || topic %in% c("zosm", "zfeatures", "zdetail", "zearth_data")) {
        html <- c('<p>Adapted from the package help for a reproducible example.</p>', html)
    }
    writeLines(html, file.path("source/worked", paste0(topic, ".html")))
}
