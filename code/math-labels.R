# zplot version 2.1.0.9035
# The two panels show the same simulated oxygen record.
library(zplot)
hours <- seq(0, 24, by = .2)
oxygen <- 7.5 + 1.4 * sin(2*pi*(hours - 8)/24)
minimum <- hours[which.min(oxygen)]
daily_range <- diff(range(oxygen))
record <- function(family, title) {
    zplot(hours, oxygen, family = family, colour = "#007970",
          strokes = zstrokes(tick_direction = "in")) |>
      zlabels(title = title,
              xlab = zlabel("Time", "h"),
              ylab = zlabel("Dissolved O_2", "mg L^-1")) |>
        zaxes(x = c(0, 24), y = c(5, 10), xticks = seq(0, 24, 6)) |>
        zmark(6.2, 9, "text", size = 10,
              text = bquote(italic(t)["min"] == .(minimum)~"h")) |>
        zmark(16, 6.3, "text", size = 10,
              text = bquote(Delta*plain(O)[2] == .(round(daily_range, 1))~"mg"~"L"^{-1})) |>
        zmark(6, 8.65, "arrows", minimum, min(oxygen) + .12,
              bend = 30, head = "curved", width_mm = .24)
}
fig <- zfigure(record("serif", "Serif"), record("sans", "Sans serif"),
               ncol = 2, font = 10)
for (ext in c("png", "pdf", "svg"))
    zsave(fig, paste0("math-labels.", ext), 180, 81, dpi = 200)
