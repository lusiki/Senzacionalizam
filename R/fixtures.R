# Synthetic tokens exercise word boundaries, overlapping cues, topic priority,
# punctuation, Croatian diacritics and the first body position of a detail.
suppressPackageStartupMessages({
  library(data.table)
  library(stringi)
})
source(file.path(root, "R/features.R"), encoding = "UTF-8")
fixture <- data.table(
  head = c("evo pogledajte", "evolucija", "ovaj grad", "prognoza vremena šibenik"),
  title = c("Evo, pogledajte!", "Evolucija?", "Ovaj grad", "Prognoza vremena Šibenik"),
  body = c("mirovina iznosi 50 eura", "sport", "povlači se mlijeko mirovina", "šibenik")
)
result <- measure(fixture)
stopifnot(
  identical(result$cue, c(TRUE, FALSE, TRUE, FALSE)),
  result$evo[1] && result$look[1],
  result$bang[1] && result$question[2],
  identical(result$topic, c("pensions", "other", "recall", "weather")),
  identical(result$pos, c(3L, NA_integer_, 3L, 1L)),
  identical(result$named, c(FALSE, FALSE, FALSE, TRUE))
)
