# Render reference bodies without copying the implementation into the site.
src <- "../zplot/man"
topics <- list.files(src, pattern = "[.]Rd$")
stopifnot(length(topics) > 0)
dir.create("source/manual",showWarnings=FALSE)
obsolete <- setdiff(list.files("source/manual", pattern = "[.]html$"), sub("[.]Rd$", ".html", topics))
unlink(file.path("source/manual", obsolete))
exports <- sort(getNamespaceExports("zplot"))
links <- setNames(paste0(exports, ".html"), exports)
for (file in list.files(src,pattern="[.]Rd$",full.names=TRUE)) {
    target <- file.path("source/manual",sub("[.]Rd$",".html",basename(file)))
    tools::Rd2HTML(file,package="zplot",Links=links,out=target)
    lines <- trimws(readLines(target, warn = FALSE), which = "right")
    # Other packages' relative help paths only resolve in a local R installation.
    lines <- gsub('<a href="[.][.]/[.][.]/[^/"]+/help/[^"]+">([^<]+)</a>', '\\1', lines)
    lines <- sub("zrecipe(selections = TRUE)</code> lists it.",
                 "zrecipe(selections = TRUE)</code> lists the selection.", lines, fixed = TRUE)
    lines <- sub("added to it. Use <code>ztarget()", "added before recalculation. Use <code>ztarget()", lines, fixed = TRUE)
    writeLines(lines, target)
}
writeLines(exports,"source/exports.txt")
source("source/worked.R")
