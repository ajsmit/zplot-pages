# Save both examples under separate names
paper <- tempfile(fileext = ".pdf")
slide <- tempfile(fileext = ".pdf")
zsave(zplot(1:5), paper, format = zformat("A4"))
zsave(zplot(1:5), slide, format = zformat("slide"),
      output = zoutput(colour = "monochrome"))
file.exists(paper, slide)
