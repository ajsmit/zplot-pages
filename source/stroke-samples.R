# Run from the website root with the development version of zplot installed.
template <- readLines("code/stroke-sample.R")
for (head in c("stealth", "triangle", "open", "curved")) {
    for (weight in c("light", "standard", "heavy")) {
        output <- sprintf("img/stroke-%s-%s.png", head, weight)
        sample <- sub('"standard"', sprintf('"%s"', weight), template, fixed = TRUE)
        sample <- sub('"curved"', sprintf('"%s"', head), sample, fixed = TRUE)
        sample <- sub("stroke-sample.png", output, sample, fixed = TRUE)
        eval(parse(text = sample), envir = new.env())
    }
}

# Record widths from the same package build used to draw the examples.
roles <- c("axis", "tick", "grid", "line", "coast", "flow")
weights <- c("light", "standard", "heavy")
widths <- sapply(weights, function(w) unlist(zstrokes(w)[roles]))
write.table(widths, "source/stroke-widths.tsv", sep = "\t", col.names = NA,
            quote = FALSE)
