# Cross-outlet similarity on pre-cleaned FULL_TEXT. One row per article.
# No title field is read. See docs/methodology/matching.md for the prefix proof.
.match_empty <- function() {
  data.table::data.table(i = integer(), j = integer(), sim = numeric(), exact = logical())
}

.match_windows <- function(text) {
  w <- stringi::stri_split_fixed(text, " ", omit_empty = TRUE)[[1L]]
  if (length(w) < 5L) return(character())
  k <- seq_len(length(w) - 4L)
  unique(stringi::stri_join(w[k], w[k + 1L], w[k + 2L], w[k + 3L], w[k + 4L], sep = " "))
}

# Use the same word IDs for the two bodies. Each sequence gets an exact code
# in base n. Above 1500 words use four rounds of adjacent-pair coding instead
# so all intermediate integers remain exactly representable in a double.
.match_score <- function(left, right) {
  word <- c(left, right)
  id <- as.double(match(word, word))
  n <- length(id)
  n1 <- length(left) - 4L
  n2 <- length(right) - 4L
  k <- c(seq_len(n1), length(left) + seq_len(n2))
  if (n <= 1500L) {
    vals <- ((((id[k]*n+id[k+1L])*n+id[k+2L])*n+id[k+3L])*n+id[k+4L])
  } else {
    stopifnot(n <= 90000000L)
    for (r in 1:4) {
      pair <- id[-length(id)]*n + id[-1L]
      id <- as.double(match(pair, pair))
    }
    vals <- id[k]
  }
  a <- unique(vals[seq_len(n1)])
  b <- unique(vals[n1 + seq_len(n2)])
  common <- sum(a %in% b)
  common / (length(a) + length(b) - common)
}

.match_candidates <- function(a, threshold, max_days, conn) {
  if (is.null(conn)) {
    conn <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
    on.exit(DBI::dbDisconnect(conn, shutdown = TRUE))
    DBI::dbExecute(conn, "SET threads = 4")
    DBI::dbExecute(conn, "SET memory_limit = '2GB'")
  }
  duckdb::duckdb_register(conn, "match_article_input", a)
  on.exit(duckdb::duckdb_unregister(conn, "match_article_input"), add = TRUE, after = FALSE)
  period <- if (is.finite(max_days)) sprintf(" AND abs(a.day-b.day) <= %.0f", floor(max_days)) else ""
  condition <- paste0("a.v=b.v AND a.id<b.id AND a.house<>b.house AND a.sizes <= b.win/",threshold," + 1e-8 AND b.sizes <= a.win/",threshold," + 1e-8", period)
  # Include a tiny upward tolerance here only. Exact verification uses the
  # requested threshold unchanged. A collision can only loosen the filter.
  sql <- sprintf("
    WITH words AS (
      SELECT id, day, house, string_split(body, ' ') AS x
      FROM match_article_input
    ), hashes AS (
      SELECT id, day, house,
        length(x)-4 as win, floor((length(x)-4) * %.17g + 1e-8)::INTEGER AS allowance,
        list_transform(range(1, length(x)-3), k ->
          hash(x[k], x[k+1], x[k+2], x[k+3], x[k+4])) AS vals
      FROM words WHERE length(x) >= 5
    ), pref AS (
      SELECT id, day, house, allowance, win, length(list_distinct(vals)) as sizes,
        list_slice(list_sort(list_distinct(vals)), 1, allowance+12) AS prefix
      FROM hashes
    ), s AS MATERIALIZED (
      SELECT id, day, house, sizes, win, greatest(1, length(prefix)-allowance)::INTEGER AS slack,
             unnest(prefix) AS v
      FROM pref
    ), frequent AS (
      SELECT v FROM s GROUP BY v HAVING count(*) > 128
    ), loss AS (
      SELECT id, count(*)::INTEGER AS missed
      FROM s SEMI JOIN frequent USING (v) GROUP BY id
    ), limited AS (
      SELECT s.*, coalesce(missed,0) lost
      FROM s ANTI JOIN frequent USING(v) LEFT JOIN loss USING(id)
    ), fallback AS (
      SELECT s.* FROM s JOIN loss USING(id) WHERE missed >= slack
    )
    SELECT a.id AS i, b.id AS j FROM limited a JOIN limited b ON %s
      GROUP BY ALL HAVING count(*) >= min(least(a.slack,b.slack)-least(a.lost,b.lost))
    UNION
    SELECT a.id AS i, b.id AS j FROM fallback a JOIN fallback b ON %s
      GROUP BY ALL HAVING count(*) >= min(least(a.slack,b.slack))",
    1 - threshold, condition, condition)
  data.table::as.data.table(DBI::dbGetQuery(conn, sql))
}

match_articles <- function(d, threshold = 0.85, max_days = 2L, exhaustive = FALSE, conn = NULL,
                           clean_spaces = TRUE) {
  stopifnot(is.data.frame(d), all(c("outlet", "day", "body") %in% names(d)),
            is.character(d$body), is.numeric(threshold), length(threshold) == 1L,
            threshold > 0, threshold <= 1, is.numeric(max_days), length(max_days) == 1L,
            max_days >= 0, is.logical(exhaustive), length(exhaustive) == 1L)
  n <- nrow(d)
  if (n < 2L) return(.match_empty())
  body <- enc2utf8(d$body)
  house <- match(d$outlet, unique(d$outlet))
  day <- as.integer(d$day)
  at <- which(!is.na(d$outlet) & !is.na(day) & !is.na(body) & nzchar(body))
  if (length(at) < 2L) return(.match_empty())
  # Make whitespace semantics identical in screening and verification.
  if (clean_spaces) {
    body[at] <- stringi::stri_trim_both(stringi::stri_replace_all_regex(body[at], "\\s+", " "))
  }
  if (exhaustive) {
    # Independent exhaustive audit for small subsets, one left endpoint at a time.
    windows <- lapply(body[at], .match_windows)
    sizes <- lengths(windows)
    result <- lapply(seq_len(length(at)-1L), function(ii) {
      if (!sizes[ii]) return(NULL)
      i <- at[ii]
      jj <- seq.int(ii+1L, length(at))
      jj <- jj[sizes[jj] > 0L & house[at[jj]] != house[i] & abs(day[at[jj]]-day[i]) <= max_days]
      if (!length(jj)) return(NULL)
      sim <- vapply(jj, function(k) {
        common <- length(intersect(windows[[ii]], windows[[k]]))
        common / (sizes[ii] + sizes[k] - common)
      }, numeric(1L))
      j <- at[jj[sim >= threshold]]
      if (!length(j)) return(NULL)
      data.table::data.table(i=i, j=j, sim=sim[sim >= threshold], exact=body[i]==body[j])
    })
    z <- data.table::rbindlist(result)
    if (!nrow(z)) return(.match_empty())
    return(z)
  }
  a <- data.frame(id=at, body=body[at], day=day[at], house=house[at])
  z <- .match_candidates(a, threshold, max_days, conn)
  if (!nrow(z)) return(.match_empty())
  eq <- body[z$i] == body[z$j]
  sim <- rep(1, nrow(z))
  work <- which(!eq)
  if (length(work)) {
    articles <- unique(c(z$i[work], z$j[work]))
    L <- match(z$i[work], articles)
    R <- match(z$j[work], articles)
    words <- stringi::stri_split_fixed(body[articles], " ")
    sim[work] <- vapply(seq_along(work), function(k) {
      .match_score(words[[L[k]]], words[[R[k]]])
    }, numeric(1L))
  }
  keep <- which(sim >= threshold)
  out <- data.table::data.table(i=z$i[keep], j=z$j[keep], sim=sim[keep], exact=eq[keep])
  data.table::setorder(out, i, j)
  out[]
}

# Deterministic test fixtures. No archive access and no report output.
match_selftest <- function() {
  v <- paste0("w", seq_len(1800L))
  base <- paste(v[1:21], collapse = " ")
  long <- paste(v[1:1600], collapse = " ")
  acc <- "a b c d \u010d e"
  f <- data.frame(
    outlet = c(1L, 2L, 1L, 2L, 3L, 4L, 3L, 5L, 6L, 2L, 1L, 1L, 2L, 2L),
    day = c(0L, 2L, 1L, 5L, 0L, 0L, 0L, 0L, 2L, 1L, 1L, 1L, 1L, 1L),
    body = c(base, paste(base,"x y z"), base, base, long, paste(long,"y"),
             "a a a a a", "a a a a a a", NA, "", "a b c d", acc, acc, paste(acc,"x"))
  )
  conn <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(conn, shutdown = TRUE))
  compare <- function(d, t, days) {
    quick <- match_articles(d, t, days, conn = conn)
    all_pairs <- match_articles(d, t, days, exhaustive = TRUE)
    stopifnot(isTRUE(all.equal(quick, all_pairs, tolerance = 0)))
    quick
  }
  z <- compare(f, 0.85, 2L)
  stopifnot(any(z$i == 1L & z$j == 2L & z$sim == 0.85),
            !any(z$i == 1L & z$j %in% 3:4),
            any(z$i == 7L & z$j == 8L & z$sim == 1 & !z$exact))
  compare(f, 1, Inf)
  compare(f, 0.5, 0L)
  # Force common-prefix fallback and compare it to brute force.
  common <- data.frame(outlet = rep(1:4, 33L), day = 0L, body = rep(base, 132L))
  compare(common, 0.90, Inf)
  invisible(TRUE)
}
