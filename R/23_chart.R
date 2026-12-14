# Sourced after the first eight plots, with the working directory set to docs/.
# Annual points sit at the centre of each observed period. Vertical guides use
# actual calendar dates, independently of the placement of these annual rates.
local({
  id <- "F05.1"
  stopifnot(id %in% audit[verdict == "can_measure", fig_id])
  x <- read("breakdown-rates")[partition == "match", .(year, group, articles, cues, value = cue_pct)]
  stopifnot(!anyDuplicated(x, by = c("year", "group")), nrow(x) == 10L,
            all(x$articles > 0), all(abs(x$value - 100 * x$cues / x$articles) < 1e-10))
  x[, start := as.Date(paste0(year, "-01-01"))]
  x[, end := pmin(as.Date(paste0(year, "-12-31")), max(as.Date(diary[applies == "web", date])))]
  x[, date := start + floor(as.numeric(end - start) / 2)]
  x[, version := ver]
  setorder(x, group, year)
  a <- read("matched-coverage")[order(year)]
  check("F05.1 article and cue denominators",
        all(x[group == "matched", year] == a$year) &&
        all(x[group == "unmatched", year] == a$year) &&
        all(x[group == "matched", articles] == a$matched) &&
        all(x[group == "matched", cues] == a$cue_matched) &&
        all(x[group == "unmatched", articles] == a$articles - a$matched) &&
        all(x[group == "unmatched", cues] == a$cue_articles - a$cue_matched))
  hr <- c("Crte prikazuju godišnje udjele naslova koji upućuju na nastavak.",
          "Udio je više porastao među člancima bez bliskog para na drugom portalu.")
  en <- c("Lines show the annual share of headlines with a forward-reference cue.",
          "The share rose more among articles without a close match at another outlet.")
  entry <- data.table(fig = id, version = ver, hr = paste(hr, collapse = " "), en = paste(en, collapse = " "))
  rec[[id]] <<- entry
  # The explicit authoring option writes only this chart's table and caption.
  if (isTRUE(get0("write_chart", ifnotfound = FALSE))) {
    fwrite(x, file.path("tables", paste0(id, ".csv")), eol = "\n")
    caps <- fread("figures/captions.csv", encoding = "UTF-8")
    if (!id %in% caps$fig) {
      fwrite(entry, "figures/captions.csv", append = TRUE, eol = "\n")
    }
  }
  expected <- read(id)
  for (field in c("start", "end", "date")) expected[, (field) := as.Date(get(field))]
  check("F05.1 source values", identical(names(expected), names(x)) &&
        isTRUE(all.equal(as.data.frame(x), as.data.frame(expected), check.attributes = FALSE, tolerance = 1e-10)))
  check("F05.1 captions", identical(as.data.frame(entry), as.data.frame(
    fread("figures/captions.csv", encoding = "UTF-8")[fig == id])))
  if (draw) {
    guides <- as.Date(diary[applies == "web", date])
    years <- x[group == "matched"]
    colours <- c(matched = "#405E79", unmatched = green)
    for (lang in c("hr", "en")) {
      tr <- function(h, e) if (lang == "hr") h else e
      pct <- function(v) paste0(formatC(v, digits = 2L, format = "f", decimal.mark = tr(",", ".")), tr(" %", "%"))
      label <- c(matched = tr("S bliskim parom", "Close match"),
                 unmatched = tr("Bez bliskog para", "No close match"))
      year_lab <- as.character(years$year)
      year_lab[length(year_lab)] <- tr("2026.\ndo 29. 11.", "2026\nthrough 29 Nov")
      p <- ggplot(x, aes(date, value, colour = group, group = group)) +
        geom_vline(xintercept = guides, colour = "#B1A89D", linewidth = .38) +
        geom_line(linewidth = 1.15) +
        geom_point(aes(shape = group), size = 3.2) +
        geom_label(fill = "white", label.padding = grid::unit(.08, "lines"), linewidth = 0,
                   data = x[group == "unmatched"], aes(label = pct(value)),
                  nudge_y = .65, size = 4.25, family = "sans") +
        geom_label(fill = "white", label.padding = grid::unit(.08, "lines"), linewidth = 0,
                   data = x[group == "matched"], aes(label = pct(value)),
                  nudge_y = -.65, size = 4.25, family = "sans") +
        geom_label(fill = "white", label.padding = grid::unit(.08, "lines"), linewidth = 0,
                   data = x[year == max(year)], aes(label = label[group]),
                  nudge_x = 200, hjust = 0, size = 4.6, fontface = "bold", family = "sans") +
        scale_colour_manual(values = colours, guide = "none") +
        scale_shape_manual(values = c(matched = 15, unmatched = 16), guide = "none") +
        scale_x_date(breaks = years$date, labels = year_lab, expand = expansion(mult = c(.01, 0)),
                     limits = c(min(x$start), max(x$end) + 508)) +
        scale_y_continuous(limits = c(0, 10), breaks = seq(0, 10, by = 2),
                           expand = expansion(mult = c(0, .02)), labels = function(v) paste0(v, tr(" %", "%"))) +
        labs(x = NULL, y = NULL,
             title = tr("Gdje naslovi češće upućuju na nastavak?", "Where do headlines point ahead more often?"),
             subtitle = tr("Par na drugom portalu   /   barem 90 % sličnosti teksta   /   do dva kalendarska dana",
                           "Cross-outlet match   /   at least 90% body similarity   /   within two calendar days"),
             caption = paste0(paste(tr(hr, en), collapse = "\n"), "\n",
                              id, "   /   ", ver, "   /   ", tr("Tablica", "Table"), "   ", id, ".csv")) +
        theme_minimal(base_size = 14, base_family = "sans") +
        theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
              panel.grid.major.y = element_line(colour = "#E0E7E4"),
              axis.text.x = element_text(size = 12, colour = ink, margin = margin(t = 7)),
              axis.text.y = element_text(size = 12, colour = ink),
              plot.title = element_text(size = 18, face = "bold", colour = ink, margin = margin(b = 6)),
              plot.subtitle = element_text(size = 12.5, colour = "#385450", margin = margin(b = 11)),
              plot.caption = element_text(hjust = 0, lineheight = 1.2, size = 11.5,
                                          colour = "#385450", margin = margin(t = 10)),
              plot.margin = margin(16, 25, 14, 18), plot.title.position = "plot", plot.caption.position = "plot")
      base <- file.path(out, paste0(id, "-", lang))
      ggsave(paste0(base, ".png"), p, width = 9, height = 5.2, dpi = 205, bg = "white")
      ggsave(paste0(base, ".svg"), p, width = 9, height = 5.2, bg = "white")
    }
  }
})
