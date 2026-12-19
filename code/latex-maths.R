# zplot version 2.1.0.9032
# A simulated tide at two stations with the same amplitude and a phase lag.
# Install latex2exp once with install.packages("latex2exp").
library(zplot)
phase <- seq(0, 2*pi, length.out = 241)
lag <- pi/3
p <- zplot(rep(phase, 2), c(sin(phase), sin(phase - lag)),
           group = rep(c("mouth", "lagoon"), each = length(phase)),
           type = "line", family = "serif",
           title = ztex(r"(Tidal elevation at two stations, $\eta = \mathit{A}\,\sin(\theta - \phi)$)"),
           xlab = ztex(r"(Tidal phase $\theta$ (radians))"),
           ylab = ztex(r"(Elevation $\eta$ (m))"),
           strokes = zstrokes(tick_direction = "in", line = .4)) |>
    zgroups(c(mouth = "#066E71", lagoon = "#A04321"),
            labels = ztex(c(r"(Mouth   $\phi = 0$)", r"(Lagoon   $\phi = \frac{\pi}{3}$)"))) |>
    zaxes(x = c(0, 2*pi), y = c(-1.25, 1.25), xticks = (0:4)*pi/2,
          xlabels = ztex(c("0", r"($\frac{\pi}{2}$)", r"($\pi$)",
                           r"($\frac{3\pi}{2}$)", r"($2\pi$)"))) |>
    zmark(pi, 0, "arrows", pi + lag, 0, shorten_mm = 1, width_mm = .22, head = "open") |>
    zmark(pi + lag/2, .17, "text", size = 10, text = ztex(r"($\Delta\phi$)"))
for (ext in c("png", "pdf", "svg"))
    zsave(p, paste0("latex-maths.", ext), 164, 92, dpi = 220)
