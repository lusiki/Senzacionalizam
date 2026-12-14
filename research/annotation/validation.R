# Base R. Local paths are supplied by the research team. No raw text is required.
dimensions <- c("emotion", "withhold", "exaggerate", "urgency", "certainty",
                "mismatch", "conflict", "curiosity", "emphasis")

load_local <- function(path) {
  read.csv(path, colClasses = "character", na.strings = character(),
           fileEncoding = "UTF-8-BOM", stringsAsFactors = FALSE)
}

check_columns <- function(x, cols) {
  stopifnot(is.data.frame(x), nrow(x) > 0, all(cols %in% names(x)),
            all(vapply(x[cols], function(z) !anyNA(z) && all(nzchar(trimws(z))), logical(1))))
}

check_manifest <- function(x) {
  check_columns(x, c("item_id", "story_id", "partition", "year", "topic"))
  stopifnot(!anyDuplicated(x$item_id), all(x$partition %in% c("development", "validation")))
  if (anyDuplicated(unique(x[c("story_id", "partition")])$story_id))
    stop("At least one story is in both partitions.")
}

# Each input covers all and only the selected items, one row per item and dimension.
ordered_labels <- function(x, ids, dims, reference = TRUE) {
  check_columns(x, c("item_id", "dimension", "label"))
  stopifnot(all(x$dimension %in% dims), !anyDuplicated(x[c("item_id", "dimension")]),
            nrow(x) == length(ids) * length(dims), setequal(x$item_id, ids))
  if (reference) {
    check_columns(x, "reason")
    stopifnot(all(x$label %in% c("0", "1", "U")))
  } else stopifnot(all(x$label %in% c("0", "1", "U")))
  lapply(setNames(dims, dims), function(d) {
    z <- x[x$dimension == d, ]
    as.character(z$label[match(ids, z$item_id)])
  })
}

agreement <- function(manifest, coder_a, coder_b, partition = "validation") {
  check_manifest(manifest)
  ids <- manifest$item_id[manifest$partition == partition]
  a <- ordered_labels(coder_a, ids, dimensions)
  b <- ordered_labels(coder_b, ids, dimensions)
  do.call(rbind, lapply(dimensions, function(d) {
    k <- c("0", "1", "U")
    t <- table(factor(a[[d]], levels = k), factor(b[[d]], levels = k))
    # Agreement on binary calls excludes U. Also disclose the full 3 by 3 table.
    h <- t[1:2, 1:2]
    n <- sum(h)
    observed <- safe_div(sum(diag(h)), n)
    chance <- safe_div(sum(rowSums(h) * colSums(h)), n^2)
    data.frame(dimension = d, a = rep(k, times = 3), b = rep(k, each = 3),
               count = as.vector(t), comparable = n, agreement = observed,
               both_positive_agreement = safe_div(2 * h[2,2], sum(h[2,]) + sum(h[,2])),
               kappa = safe_div(observed - chance, 1 - chance))
  }))
}

safe_div <- function(x,y) if (is.finite(y) && y > 0) x / y else NA_real_

# Third reader receives only item IDs and dimensions in dispute, never prior votes.
resolve_votes <- function(manifest, coder_a, coder_b, third = NULL, partition = "validation") {
  check_manifest(manifest)
  ids <- manifest$item_id[manifest$partition == partition]
  a <- unlist(ordered_labels(coder_a, ids, dimensions), use.names = FALSE)
  b <- unlist(ordered_labels(coder_b, ids, dimensions), use.names = FALSE)
  grid <- expand.grid(item_id = ids, dimension = dimensions, stringsAsFactors = FALSE)
  review <- a != b | a == "U"
  tasks <- grid[review, , drop = FALSE]
  if (is.null(third)) return(tasks)
  grid$label <- a
  grid$reason <- "agreement"
  if (!nrow(tasks) && !nrow(third)) return(grid)
  check_columns(third, c("item_id", "dimension", "label", "reason"))
  stopifnot(nrow(third) == nrow(tasks), all(third$label %in% c("0","1","U")),
            !anyDuplicated(third[c("item_id","dimension")]))
  tasks$ix <- which(review)
  z <- merge(tasks, third[c("item_id","dimension","label","reason")],
             by = c("item_id","dimension"))
  stopifnot(nrow(z) == nrow(tasks))
  resolved <- z$label != "U" & (z$label == a[z$ix] | z$label == b[z$ix])
  grid$label[z$ix] <- ifelse(resolved, as.character(z$label), "U")
  grid$reason[z$ix] <- ifelse(resolved, as.character(z$reason), "unresolved")
  grid
}

rates <- function(z) {
  tp <- z[[1]]
  fp <- z[[2]]
  tn <- z[[3]]
  fn <- z[[4]]
  abstain_pos <- z[[5]]
  abstain_neg <- z[[6]]
  c(precision = safe_div(tp, tp + fp), sensitivity = safe_div(tp, tp + fn + abstain_pos),
    specificity = safe_div(tn, tn + fp + abstain_neg),
    coverage = safe_div(tp + fp + tn + fn, sum(z)))
}

validate <- function(manifest, reference, predictions, B = 2000L, seed = 1L) {
  check_manifest(manifest)
  stopifnot(length(B) == 1L, is.finite(B), B >= 100, B == as.integer(B))
  m <- subset(manifest, partition == "validation")
  gold <- ordered_labels(reference, m$item_id, dimensions)
  dims <- intersect(dimensions, unique(predictions$dimension))
  pred <- ordered_labels(predictions, m$item_id, dims, FALSE)
  set.seed(seed)
  do.call(rbind, lapply(dims, function(d) {
    r <- gold[[d]]
    p <- pred[[d]]
    z <- cbind(tp = r=="1" & p=="1", fp = r=="0" & p=="1",
               tn = r=="0" & p=="0", fn = r=="1" & p=="0",
               abstain_pos = r=="1" & p=="U", abstain_neg = r=="0" & p=="U")
    cluster <- rowsum(1L*z, group = m$story_id, reorder = FALSE)
    n <- nrow(cluster)
    counts <- colSums(cluster)
    point <- rates(counts)
    sims <- replicate(B, rates(colSums(cluster[sample.int(n, n, replace = TRUE), , drop = FALSE])))
    ci <- t(apply(sims, 1L, function(v) {
      # Do not present an all-success or all-failure bootstrap as certainty.
      if (n < 2L || sum(is.finite(v)) < .95 * B || length(unique(v[is.finite(v)])) < 2L)
        return(c(NA_real_, NA_real_))
      quantile(v, c(.025, .975), na.rm = TRUE, names = FALSE)
    }))
    data.frame(dimension = d, items = nrow(m), stories = n, unresolved = sum(r == "U"),
               as.data.frame(as.list(counts)), metric = names(point), estimate = unname(point),
               low = ci[,1], high = ci[,2], valid_draws = rowSums(is.finite(sims)),
               draws = B, seed = seed, row.names = NULL)
  }))
}

if (identical(commandArgs(TRUE), "--selftest")) {
  m <- data.frame(item_id = letters[1:8], story_id = rep(1:4, each=2L),
                  partition = "validation", year = "test", topic = "test")
  a <- expand.grid(item_id = m$item_id, dimension = dimensions, stringsAsFactors = FALSE)
  a$label <- rep(c("1","1","0","0","1","0","U","U"), length(dimensions))
  a$reason <- "synthetic"
  b <- a
  b$label <- rep(c("1","0","0","1","U","U","1","U"), length(dimensions))
  g <- agreement(m, a, b)
  stopifnot(all(g$agreement == .5), all(g$kappa == 0), sum(g$count) == nrow(a))
  t <- resolve_votes(m, a, b)
  t$label <- "1"
  t$reason <- "synthetic"
  u <- resolve_votes(m, a, b, t)
  stopifnot(sum(u$label == "U") == 2L * length(dimensions), nrow(u) == nrow(a))
  v <- validate(m, a, subset(b, dimension == "withhold"), B = 100L)
  stopifnot(all.equal(v$estimate, c(.5, 1/3, 1/3, 2/3)), all(v$unresolved == 2L))
  m$partition[1] <- "development"
  stopifnot(inherits(try(check_manifest(m), silent = TRUE), "try-error"))
  cat("OK: synthetic agreement, abstentions, intervals and story isolation.\n")
}
