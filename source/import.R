# Render reference bodies without copying the implementation into the site.
src <- "../zplot/man"
topics <- list.files(src, pattern = "[.]Rd$")
stopifnot(length(topics) > 0)
dir.create("source/manual",showWarnings=FALSE)
obsolete <- setdiff(list.files("source/manual", pattern = "[.]html$"), sub("[.]Rd$", ".html", topics))
unlink(file.path("source/manual", obsolete))
for (file in list.files(src,pattern="[.]Rd$",full.names=TRUE)) {
    target <- file.path("source/manual",sub("[.]Rd$",".html",basename(file)))
    tools::Rd2HTML(file,package="zplot",no_links=TRUE,out=target)
    lines <- trimws(readLines(target, warn = FALSE), which = "right")
    lines <- sub("zrecipe(selections = TRUE)</code> lists it.",
                 "zrecipe(selections = TRUE)</code> lists the selection.", lines, fixed = TRUE)
    lines <- sub("added to it. Use <code>ztarget()", "added before recalculation. Use <code>ztarget()", lines, fixed = TRUE)
    writeLines(lines, target)
}
writeLines(sort(getNamespaceExports("zplot")),"source/exports.txt")
source("source/worked.R")
