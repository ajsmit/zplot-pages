# Render a separate preview from the same plot at card width.
args <- commandArgs(trailingOnly = TRUE)
key <- tools::file_path_sans_ext(basename(args[1]))
source(args[1], chdir = FALSE)
atlas <- startsWith(key, "m")
if (inherits(fig, "zfigure")) {
    # The card already supplies the title and explanatory text.
    fig$title <- fig$subtitle <- fig$caption <- NULL
}
size <- switch(key,
    e034 = c(140, 104), e035 = c(118, 102), e039 = c(140, 136),
    e089 = c(98, 100), m04 = c(146, 94),
    e097 = c(126, 112), e098 = c(116, 102),
    if (atlas) c(130, 90) else c(98, 76)
)
width <- size[1]
height <- size[2]
zsave(fig, paste0(key, "-thumb.png"), width, height, dpi = if (atlas) 195 else 220)
