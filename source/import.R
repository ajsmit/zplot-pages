# Render reference bodies without copying the implementation into the site.
src <- "../zplot/man"
dir.create("source/manual",showWarnings=FALSE)
for (file in list.files(src,pattern="[.]Rd$",full.names=TRUE)) {
    target <- file.path("source/manual",sub("[.]Rd$",".html",basename(file)))
    tools::Rd2HTML(file,package="zplot",no_links=TRUE,out=target)
}
writeLines(sort(getNamespaceExports("zplot")),"source/exports.txt")
