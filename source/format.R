# Format downloadable examples and confirm that the parsed expressions agree.
for (file in list.files("code",pattern="^[etm][0-9]+[.]R$",full.names=TRUE)) {
  before <- readLines(file)
  after <- styler::style_text(before, strict=TRUE)
  if (!identical(parse(text=before,keep.source=FALSE),parse(text=after,keep.source=FALSE))) {
    message("Preserving source for ",file)
    next
  }
  writeLines(as.character(after),file)
}
