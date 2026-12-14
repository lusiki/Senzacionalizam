# Follow-up in the restricted workspace only. Agency coverage is known before
# the pair comparison. Absolute coverage is rounded for release.
source("R/frame.R",encoding="UTF-8")
source("R/match.R",encoding="UTF-8")
put=function(a,n)fwrite(a,file.path("tables",paste0(n,".csv")),eol="\n")
d=readRDS(cp("extension.rds"))
ag=fread(cp("agency-monitor.csv"))
monitor=ag[,.(days_nearest_ten=10*round(sum(days)/10),
              articles_nearest_thousand=1000*round(sum(articles)/1000)),year][order(year)]
put(monitor,"agency-coverage")
o=fread(cp("opening-candidates.csv"),encoding="UTF-8")
# Generic word fragments selected after excluding names and referential labels.
release=c("foto","video","od","drama","evo","zašto","tko","u","na","za","i","zbog","iz","danas",
          "tko je","više od","evo što","drama u","foto pogledajte","foto video","teška nesreća",
          "u subotu","jeste li","još jedan","danas je","hoće li","sve je","ovo su")
o=o[opening%in%release]
stopifnot(nrow(o)==length(release))
put(o,"opening-shifts")
# Compare a fixed sample with an exhaustive search, including known close and intermediate pairs.
mp=cp("matches",paste0("band-",seq_along(batch),".rds"))
first=readRDS(mp[1])
sample_ids=unique(c(head(first[sim>=.9,a],20),head(first[sim>=.9,b],20),
                    head(first[sim<.9,a],20),head(first[sim<.9,b],20)))
x=rbind(readRDS(work(1)),readRDS(work(2)))[row%in%sample_ids|row%in%head(row,100)]
brute=match_articles(x,.6,exhaustive=TRUE)
fast=match_articles(x,.6)
setorder(brute,i,j);setorder(fast,i,j)
stopifnot(isTRUE(all.equal(fast,brute)))
put(data.table(articles=nrow(x),fast=nrow(fast),brute=nrow(brute),
               band=sum(fast$sim<.9),same=TRUE),"band-audit")
if(!all(file.exists(mp)))stop("Incomplete body match search")
p=rbindlist(lapply(mp,readRDS))
p[,i:=match(a,d$row)]
p[,j:=match(b,d$row)]
p=p[!is.na(i)&!is.na(j)]
stopifnot(!anyDuplicated(p,by=c("i","j")),all(d$outlet[p$i]!=d$outlet[p$j]),
          all(abs(d$day[p$i]-d$day[p$j])<=2),all(p$sim>=.60))
agp=p[sim>=.9 & xor(d$agency_flag[i],d$agency_flag[j])]
agp[,wire:=fifelse(d$agency_flag[i],i,j)]
agp[,news:=fifelse(d$agency_flag[i],j,i)]
agp[,earlier:=d$ts[wire]<d$ts[news]]
agp[,year:=d$year[news]]
# Each outlet article counts once, paired to its closest earlier observation.
agp[,stamp:=d$ts[wire]]
setorder(agp,news,-sim,-stamp,wire)
wa=unique(agp[earlier==TRUE],by="news")
wa[,period:=fifelse(year<2025,"2022-24","2025-26")]
w=wa[,.(articles=.N,outlets=uniqueN(d$outlet[news]),
        cue_news_only=sum(!d$cue[wire]&d$cue[news]),cue_wire_only=sum(d$cue[wire]&!d$cue[news]),
        digit_news_only=sum(!d$digit[wire]&d$digit[news]),digit_wire_only=sum(d$digit[wire]&!d$digit[news])),
        period][order(period)]
stopifnot(all(w$outlets>=10),all(w$articles>0))
put(w,"agency-pairs")
p=p[!d$agency_flag[i]&!d$agency_flag[j]]
stopifnot(sum(p$sim>=.9)==1315951L,sum(p$sim>=.85)==2241185L)
p[,year:=pmin(d$year[i],d$year[j])]
p[,band:=fifelse(sim>=.9,"close","intermediate")]
put(p[,.(pairs=.N,cued_endpoints=sum(d$cue[i])+sum(d$cue[j]),cue_diff=sum(d$cue[i]!=d$cue[j])),.(year,band)][order(year,band)][,endpoint_pct:=100*cued_endpoints/(2*pairs)],"band-pairs")
d[,middle:=FALSE];d[,close:=FALSE]
d[p[sim>=.9,unique(c(i,j))],close:=TRUE]
d[p[sim<.9,unique(c(i,j))],middle:=TRUE]
d[,class:=fifelse(close,"close",fifelse(middle,"intermediate_only","below_or_none"))]
cols=c("evo_wh","evo_other","provjerite","pogledajte","other_invite","dem_noun","dem_other")
one=function(z)z[,c(list(articles=.N,cues=sum(cue),cue_pct=100*mean(cue)),lapply(.SD,sum)),by=.(year,class),.SDcols=cols]
bands=rbind(one(d[agency_flag==FALSE]),one(d[middle==TRUE][,class:="intermediate_any"]))
setorder(bands,year,class)
a=fread("tables/matched-coverage.csv")[order(year)]
stopifnot(identical(bands[class=="close",articles],a$matched),identical(bands[class=="close",cues],a$cue_matched))
put(bands,"band-articles")
saveRDS(unique(p[sim>=.85,c(a,b)]),cp("review-exclusions.rds"))
