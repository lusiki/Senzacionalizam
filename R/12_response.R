source("R/config.R")
alt="any"%in%commandArgs(TRUE)
input=if(alt)"any.rds" else "linked.rds"
fileout=function(f)file.path("tables",paste0(if(alt)"any-" else "",f,".csv"))
stopifnot(file.exists(cp(input)),file.exists(cp("all.rds")),file.exists("tables/annual.csv"),file.exists(cp("screen.rds")))

d=readRDS(cp("all.rds"))
linked=readRDS(cp(input))
linked[,opening:=cue]
linked[,cue:=d$cue[match(row,d$row)]]
linked[,topic:=d$topic[match(row,d$row)]]
linked[,affect:=d$affect[match(row,d$row)]]
linked[,m:=substr(dt,1,7)]
linked[,yr:=substr(dt,1,4)]
linked[,block:=as.integer(format(as.POSIXct(ts,origin="1970-01-01",tz="Europe/Zagreb"),"%H"))%/%6L]
stopifnot(!anyNA(linked$cue),!anyDuplicated(linked$row))
b=readRDS(cp("screen.rds"))
b[,m:=substr(dt,1,7)]
b[,yr:=substr(dt,1,4)]
b[,block:=as.integer(format(as.POSIXct(ts,origin="1970-01-01",tz="Europe/Zagreb"),"%H"))%/%6L]
# Within each page-month-topic, give each flagged item one equally weighted comparison.
calc=function(x,flag="cue",source="linked",timing=FALSE){
 h=c("page","m","yr","topic")
 if(timing)h=c(h,"block")
 out=rbindlist(lapply(c("likes","ncomments","shares"),function(col){
  r=x[,.(y=as.numeric(get(col)),a=get(flag),page,m,yr,topic,block)][!is.na(y)&y>=0]
  pairs=r[,.(n=.N,avg=mean(y),med=median(y),positive=mean(y>0)),by=c(h,"a")]
  z=merge(pairs[a==TRUE],pairs[a==FALSE],by=h,suffixes=c("1","0"))
  fun=function(z)z[,.(cells=.N,pages=uniqueN(page),yes=sum(n1),no=sum(n0),flagged=weighted.mean(avg1,n1),comparison=weighted.mean(avg0,n1),pos_flagged=weighted.mean(positive1,n1),pos_comparison=weighted.mean(positive0,n1),higher_median=sum(med1>med0),lower_median=sum(med1<med0)),yr]
  v=fun(z)
  z[,yr:="all"]
  v=rbind(v,fun(z));v[,outcome:=col]
  v
 }))
 out[,c("sample","flag","time_block"):=list(source,flag,timing)]
 out
}
ans=rbindlist(list(calc(linked),calc(linked,timing=T),calc(linked,"affect"),calc(b,source="post")))
fwrite(ans,fileout("response"))
fwrite(linked[,.(articles=.N,headline_cue=sum(cue),post_cue=sum(opening),both=sum(cue&opening),n_likes=sum(!is.na(likes)),n_comments=sum(!is.na(ncomments)),n_shares=sum(!is.na(shares))),.(page,yr)],fileout("linked-coverage"))
if(alt) {
  y=fread(fileout("linked-coverage"))
  years=y[,lapply(.SD,sum),by=yr,.SDcols=setdiff(names(y),c("page","yr"))][order(yr)]
  fwrite(years,"tables/linked-years.csv")
}
print(ans[yr=="all"])
stopifnot(file.exists(cp("groups.rds")))

g=readRDS(cp("groups.rds"))
linked[,story:=g$story[match(row,g$row)]]
w=rbindlist(lapply(c("likes","ncomments","shares"),function(col){
 x=linked[!is.na(get(col)),.(page,m,story,cue,y=as.numeric(get(col)))]
 x[,pct:=(frank(y,ties.method="average")-.5)/.N,.(page,m)]
 x=x[!is.na(story)]
 a=x[,.(y=mean(pct)),.(story,cue)]
 j=merge(a[cue==TRUE],a[cue==FALSE],by="story")
 j[,.(outcome=col,stories=.N,flagged=mean(y.x),comparison=mean(y.y),higher=sum(y.x>y.y),lower=sum(y.x<y.y))]
}))
# Page exclusions in the linked forward-reference contrasts
leave=rbindlist(lapply(c("likes","ncomments","shares"),function(col){
 j=linked[!is.na(get(col)),.(av=mean(as.numeric(get(col))),n=.N),.(page,m,topic,cue)]
 s=merge(j[cue==TRUE],j[cue==FALSE],by=c("page","m","topic"))
 s[,delta:=av.x-av.y]
 h=s[,.(w=sum(n.x),total=sum(delta*n.x)),page]
 h[,away:=(sum(total)-total)/(sum(w)-w)]
 h[,.(outcome=col,min_without_page=min(away),max_without_page=max(away),max_weight=max(w)/sum(w))]
}))
fwrite(leave,fileout("page-exclusion"))
print(w)
fwrite(w,fileout("response-stories"))
