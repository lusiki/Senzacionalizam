# Proposed reader study. Base R only. Keep the allocation and seed off the public site.
balanced_schedule <- function(stories, blocks_per_story, seed) {
  stopifnot(is.character(stories), length(stories) > 0L, all(nzchar(stories)),
            !anyNA(stories), !anyDuplicated(stories), length(blocks_per_story) == 1L,
            is.finite(blocks_per_story), blocks_per_story >= 1L,
            blocks_per_story == as.integer(blocks_per_story))
  set.seed(seed)
  ids <- rep(stories, each = blocks_per_story)
  ids <- ids[sample.int(length(ids))]
  n <- length(ids)
  data.frame(slot = seq_len(3L*n), block = rep(seq_len(n), each = 3L),
             story = rep(ids, each = 3L),
             arm = unlist(replicate(n, sample(c("A","B","C")), simplify = FALSE)))
}

# Approximate enrollment under independent binary responses and maximum variance.
# delta is the minimum detectable absolute risk difference on the 0 to 1 scale.
plan_size <- function(story_count, delta, loss, alpha = .05, power = .80) {
  stopifnot(length(story_count) == 1L, story_count > 0, story_count == as.integer(story_count),
            length(delta) == 1L, delta > 0, delta < 1, loss >= 0, loss < 1,
            alpha > 0, alpha < 1, power > .5, power < 1)
  n <- .5 * (qnorm(1 - alpha/2) + qnorm(power))^2 / (delta^2)
  b <- ceiling(n / ((1-loss) * story_count))
  data.frame(blocks_per_story = b, slots_per_arm = story_count*b,
             total_slots = 3*story_count*b)
}

paired_openings <- function(x) {
  required <- c("slot", "block", "story", "arm", "open", "missing")
  stopifnot(is.data.frame(x), nrow(x) > 0L, all(required %in% names(x)),
            !anyNA(x[required]), !anyDuplicated(x$slot), all(x$open %in% 0:1),
            all(x$missing %in% 0:1), all(x$arm %in% c("A", "B", "C")),
            all(x$open + x$missing <= 1L), !anyDuplicated(x[c("block", "arm")]),
            all(table(x$block) == 3L), !anyDuplicated(unique(x[c("block","story")])$block),
            length(unique(as.integer(table(x$story)))) == 1L)
  b <- subset(x, arm == "B")
  c_arm <- subset(x, arm == "C")
  c_arm <- c_arm[match(b$block, c_arm$block), ]
  d <- c_arm$open - b$open
  # Conditional on article set. Estimate within-story variance of block contrasts.
  ns <- table(b$story)
  half <- NA_real_
  if (all(ns > 1L)) {
    se <- sqrt(sum(tapply(d, b$story, var) / as.numeric(ns))) / length(ns)
    if (is.finite(se) && se > 0)
      half <- qt(.975, min(ns) - 1L) * se
  }
  k <- sum(d != 0L)
  p <- if (k) binom.test(sum(d > 0L), k, p=.5)$p.value else 1
  data.frame(blocks = length(d), observed_difference = mean(d),
             low = max(-1, mean(d) - half), high = min(1, mean(d) + half),
             discordant = k, randomization_p = p,
             missing_lower = mean(d - b$missing), missing_upper = mean(d + c_arm$missing))
}

if (identical(commandArgs(TRUE), "--selftest")) {
  p <- plan_size(3, .1, .05)
  stopifnot(p$total_slots %% 9 == 0)
  t <- balanced_schedule(c("s1", "s2"), 2, 1)
  stopifnot(all(table(t$block, t$arm) == 1L))
  t$open <- as.integer(t$arm == "C" & t$block != 1L)
  t$missing <- as.integer(t$arm == "B" & t$block == 1L)
  z <- paired_openings(t)
  stopifnot(z$observed_difference == .75, z$missing_lower == .5, all.equal(z$randomization_p,.25))
  stopifnot(inherits(try(paired_openings(t[-1L,]), silent = TRUE), "try-error"))
  cat("OK: synthetic blocked allocation, contrasts, missingness and partial-block guard.\n")
}
