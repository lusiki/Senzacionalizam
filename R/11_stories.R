source("R/frame.R")
mp=cp("matches",paste0(seq_along(batch),".rds"))
stopifnot(all(file.exists(mp)),file.exists("tables/without-flagged.csv"))

d=readRDS(cp("all.rds"))
p=rbindlist(lapply(mp,readRDS))
p[,i:=match(a,d$row)]
p[,j:=match(b,d$row)]
p=p[!is.na(i)&!is.na(j)]
stopifnot(!anyDuplicated(p,by=c("i","j")),all(d$outlet[p$i]!=d$outlet[p$j]),all(abs(d$day[p$i]-d$day[p$j])<=2))
p[,wording:=d$hh[i]!=d$hh[j]]
for(flag in c("cue","affect","extreme","conflict","urgent","question","hedge","digit"))p[,(flag):=d[[flag]][i]!=d[[flag]][j]]
# Connected components only for equal-story weighting. No new links imputed.
group=function(a,b){
 u=unique(c(a,b));l=match(a,u);r=match(b,u)
 g=seq_along(u)
 repeat{
   hi=pmax(g[l],g[r]);lo=pmin(g[l],g[r]);ix=hi!=lo
   if(!any(ix))break
   g[hi[ix]]=lo[ix]
   while(any(g!=g[g]))g=g[g]
 }
 u[g[l]]
}
summ=function(z,label){
 z[,story:=group(i,j)]
 st=z[,.(pairs=.N,wording=any(wording),cue=any(cue),affect=any(affect),strong=any(extreme),conflict=any(conflict),urgent=any(urgent),question=any(question),hedge=any(hedge),digit=any(digit),cue_rate=mean(cue)),story]
 z[,.(threshold=label,pairs=.N,articles=uniqueN(c(i,j)),wording_pairs=sum(wording),cue_pairs=sum(cue),affect_pairs=sum(affect),stories=nrow(st),wording_stories=sum(st$wording),cue_stories=sum(st$cue),affect_stories=sum(st$affect),extreme_stories=sum(st$strong),conflict_stories=sum(st$conflict),urgent_stories=sum(st$urgent),question_stories=sum(st$question),hedge_stories=sum(st$hedge),number_stories=sum(st$digit),equal_story_pair_cue=mean(st$cue_rate),max_pairs=max(st$pairs))]
}
a=rbindlist(lapply(c(.85,.90,.95,1),function(t)summ(p[if(t==1)exact else sim>=t],if(t==1)"identical" else as.character(t))))
print(a);fwrite(a,"tables/similarity.csv")
z=p[sim>=.9];z[,story:=group(i,j)]
u=unique(rbind(z[,.(id=i,story)],z[,.(id=j,story)]))
stopifnot(!anyDuplicated(u$id))
u[,c("year","topic","scope","cue","affect","hh","outlet","words"):=d[id,.(year,topic,scope,cue,affect,hh,outlet,words)]]
u[,long:=words>=150]
s=u[,.(n=.N,year=min(year),topic=if(uniqueN(topic)==1)topic[1] else "mixed",wording=uniqueN(hh)>1,cue=any(cue)&!all(cue),affect=any(affect)&!all(affect),long=all(long)),story]
for(by in c("year","topic","long"))fwrite(s[,.(stories=.N,wording=sum(wording),cues=sum(cue),affects=sum(affect)),by=by],paste0("tables/stories-",by,".csv"))
nr=u[scope%in%c("national","regional"),.(pct=mean(cue),aff=mean(affect)),.(story,scope)]
nr=nr[,if(.N==2).(national=pct[scope=="national"],regional=pct[scope=="regional"],aff_n=aff[scope=="national"],aff_r=aff[scope=="regional"]),story]
fwrite(nr[,.(stories=.N,national=mean(national),regional=mean(regional),n_higher=sum(national>regional),r_higher=sum(regional>national),national_affect=mean(aff_n),regional_affect=mean(aff_r))],"tables/same-story-geography.csv")
fwrite(d[,.(articles=.N,matched=sum(.I%in%u$id),cue_articles=sum(cue),cue_matched=sum(cue&.I%in%u$id)),year],"tables/matched-coverage.csv")
saveRDS(u[,.(row=d$row[id],story=d$row[story])],cp("groups.rds"),compress=FALSE)
# Wider 0.85 grouping protects the reading split from near duplicates.
p[,story:=group(i,j)]
j=unique(rbind(p[,.(id=i,story)],p[,.(id=j,story)]))
d[,grp:=row]
d[j$id,grp:=d$row[j$story]]
set.seed(20261214)
setorder(d,year,topic,day,hh,outlet)
strata=d[,.(eligible=.N),.(year,topic)]
strata[,quota:=4000L%/%.N+as.integer(seq_len(.N)<=4000L%%.N)]
d[strata,on=.(year,topic),quota:=i.quota]
a=d[, .SD[sample.int(.N,min(.N,quota[1]))],by=.(year,topic),.SDcols=c("row","grp","quota","day","hh","outlet")]
stopifnot(nrow(a)==4000)
g=sample(unique(a$grp));a[,partition:=ifelse(grp%in%head(g,round(.25*length(g))),"validation","development")]
a[,item_id:=sprintf("A%05d",sample(.N))]
a[,story_id:=sprintf("G%05d",match(grp,g))]
fwrite(merge(strata,a[,.(selected=.N,validation=sum(partition=="validation")),.(year,topic)]),"tables/annotation.csv")
fwrite(a[,.(item_id,story_id,partition,year,topic)],cp("sample.csv"))
# Retain the query key only in the local working directory to recover unmodified bodies.
saveRDS(a,cp("sample.rds"))
