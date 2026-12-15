# Proposed article analysis. No file reads, network access, or row exports.
# Source in an authorised R session with a reconciled HR-7bae13c276 feature table.
# All outputs are for internal review before disclosure. No automatic publication.
# These functions use base R. See README.md for checks outside the functions.

# One row per outlet/topic/year/cue stratum. Each outcome is a success COUNT.
compare_counts <- function(a, outcomes, minimum=5L) {
  key <- c("outlet","topic","year")
  stopifnot(all(c(key,"cue","N",outcomes) %in% names(a)), is.logical(a$cue),
            minimum>=1L,length(outcomes)>0L,!anyDuplicated(outcomes),
            !anyNA(a[c(key,"cue","N",outcomes)]), !anyDuplicated(a[c(key,"cue")]),
            all(a$N>0),all(a$N==floor(a$N)),all(vapply(a[outcomes],function(y)
              all(y>=0 & y<=a$N & y==floor(y)),logical(1))))
  c1 <- a[a$cue,,drop=FALSE]
  c0 <- a[!a$cue,,drop=FALSE]
  b <- merge(c1,c0,by=key,suffixes=c(".cue",".other"))
  b <- b[b$N.cue>=minimum & b$N.other>=minimum,,drop=FALSE]
  cover <- data.frame(minimum=minimum, cells=nrow(b),outlets=length(unique(b$outlet)),
                      cue_n=sum(c1$N),other_n=sum(c0$N),
                      cue_kept=sum(b$N.cue),other_kept=sum(b$N.other))
  if (!nrow(b)) return(list(coverage=cover, estimates=NULL))
  w <- b$N.cue+b$N.other
  out <- do.call(rbind,lapply(outcomes,function(k) {
    u <- 100*b[[paste0(k,".cue")]]/b$N.cue
    v <- 100*b[[paste0(k,".other")]]/b$N.other
    # The stratum key includes outlet. Omitting a whole outlet cannot change
    # eligibility of the remaining cells. Renormalise their common weights.
    sw <- tapply(w,b$outlet,sum)
    sdif <- tapply(w*(u-v),b$outlet,sum)
    idx <- sw>0 & sw<sum(w) & !is.na(sw)
    loo <- if(any(idx)) (sum(w*(u-v))-sdif[idx])/(sum(w)-sw[idx]) else NA_real_
    data.frame(outcome=k,full_pp=100*(sum(c1[[k]])/sum(c1$N)-sum(c0[[k]])/sum(c0$N)),
               retained_pp=weighted.mean(u,b$N.cue)-weighted.mean(v,b$N.other),
               cue_pct=weighted.mean(u,w),other_pct=weighted.mean(v,w),
               common_pp=weighted.mean(u-v,w),equal_outlet_pp=mean((sdif/sw)[sw>0],na.rm=TRUE),
               omit_min_pp=min(loo),omit_max_pp=max(loo))
  }))
  list(coverage=cover,estimates=out)
}

# d = already reconciled, URL-deduplicated features from R/10_counts.R.
# Subsets such as a single year may be passed separately. pos is 1-based.
amount_analysis <- function(d,minimum=5L) {
  keys <- c("outlet","topic","year","cue")
  f <- c("row",keys,"detail","named","pos","words")
  stopifnot(all(f %in% names(d)))
  d <- as.data.frame(d)
  d <- d[d$topic %in% c("work","taxes","pensions"),f,drop=FALSE]
  stopifnot(nrow(d)>0, !anyNA(d[setdiff(f,"pos")]),!anyDuplicated(d$row),
            is.logical(d$cue),is.logical(d$named),all(d$detail=="amount"),
            all(is.na(d$pos) | (d$pos>0 & d$pos<=d$words & d$pos==floor(d$pos))))
  d$body <- !is.na(d$pos)
  d$headline <- d$named
  d$both <- d$headline & d$body
  d$only_title <- d$headline & !d$body
  d$only_body <- !d$headline & d$body
  d$neither <- !d$headline & !d$body
  d$N <- 1L
  for (k in c(25L,50L,100L,150L,200L)) {
    early <- d$body & d$pos<=k
    d[[paste0("body",k)]] <- early
    d[[paste0("either",k)]] <- d$headline | early
  }
  d$first_quarter <- d$body & (d$pos/d$words<=.25)
  vars <- c("headline","body","both","only_title","only_body","neither",
            paste0("body",c(25,50,100,150,200)),paste0("either",c(25,50,100,150,200)),
            "first_quarter")
  summarise <- function(t) {
    if(!nrow(t)) return(NULL)
    x <- aggregate(t[c("N",vars)],t[keys],sum)
    stopifnot(all(x$both+x$only_title+x$only_body+x$neither==x$N))
    compare_counts(x,vars,minimum)
  }
  list(flow=aggregate(d[c("N","both","only_title","only_body","neither")],
                      d[c("topic","cue")],sum),
       conditional=summarise(d[d$body,,drop=FALSE]),all_screened=summarise(d))
}
