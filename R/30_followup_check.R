# Aggregate checks for the follow-up. Executed from docs/ by R/20_check.R.
local({
  yearly=tab("forms-year")[order(year)]
  a=tab("annual")[order(year)]
  fields=c("articles","cues","evo_wh","evo_other","provjerite","pogledajte","other_invite",
    "dem_noun","dem_other","overlap","check_or_look")
  eq=function(v,w)length(v)==length(w)&&all(abs(v-w)<1e-9)
  check("Annual form totals and original union",
    eq(yearly$articles,a$articles)&&eq(yearly$cues,a$cues)&&
    eq(yearly$evo_wh+yearly$evo_other,a$evo)&&
    eq(yearly$dem_noun+yearly$dem_other,a$demonstrative)&&
    all(yearly$check_or_look<=yearly$provjerite+yearly$pogledajte)&
    all(yearly$check_or_look<=a$look))
  for(n in c("length","topic","scope","match")){
    f=if(n=="match")tab("band-articles")[class!="intermediate_any"] else tab(paste0("forms-",n))
    if(n=="match")fields=setdiff(fields,c("overlap","check_or_look"))
    y=f[,lapply(.SD,sum),by=year,.SDcols=fields][order(year)]
    check(paste("Form counts by",n),all(vapply(fields,function(i)eq(yearly[[i]],y[[i]]),logical(1))))
    check(paste("Cue denominators by",n),all(f$cues<=f$articles)&&all(f$cues>=0))
  }
  b=tab("band-articles")
  m=tab("matched-coverage")[order(year)]
  c=b[class=="close"][order(year)]
  check("Close matches agree with original counts",eq(c$articles,m$matched)&&eq(c$cues,m$cue_matched))
  other=b[class=="intermediate_only"][order(year)]
  anyband=b[class=="intermediate_any"][order(year)]
  check("Intermediate endpoints and overlap",all(other$articles<=anyband$articles)&
      all(anyband$articles-other$articles<=c$articles)&all(other$cues<=anyband$cues)&
      all(anyband$cues-other$cues<=c$cues)&all(abs(b$cue_pct-100*b$cues/b$articles)<1e-9))
  p=tab("band-pairs")
  check("Direct pairs",eq(p$endpoint_pct,100*p$cued_endpoints/(2*p$pairs))&&sum(p[band=="close",pairs])==tab("similarity")[threshold=="0.9",pairs]&&
     all(p$cue_diff<=p$pairs)&all(p$cued_endpoints<=2*p$pairs))
  check("Band exhaustive check",tab("band-audit")[,same&&fast==brute&&band>0&&band<fast])
  w=tab("agency-pairs")
  check("Earlier reference comparison",all(w$outlets>=10)&
    all(w$digit_news_only+w$digit_wire_only<=w$articles)&all(w$cue_news_only+w$cue_wire_only<=w$articles))
  u=tab("opening-shifts")
  check("Common opening disclosure screen",all(pmin(u$n22,u$n26)>=500)&all(pmin(u$sites22,u$sites26)>=10)&
      all(!grepl("[0-9]",u$opening))&!anyDuplicated(u$opening)&
      eq(u$pct22,100*u$n22/a$articles[1])&eq(u$pct26,100*u$n26/a$articles[5])&eq(u$change_pp,u$pct26-u$pct22))
  q=tab("money-queue")
  check("Proposed reading queue",nrow(q)==10L&&setequal(q$topic,c("taxes","pensions"))&&
    all(q$selected==20)&all(q$screened>=q$selected)&!anyDuplicated(q,by=c("year","topic")))
})
