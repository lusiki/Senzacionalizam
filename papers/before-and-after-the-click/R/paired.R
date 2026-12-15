source("R/setup.R",encoding="UTF-8")
d=readRDS(cp("money.rds"))
eligible=function(th){
 p=readRDS(cp(paste0("graph-",th,".rds")))
 p[,i:=match(a,d$row)]
 p[,j:=match(b,d$row)]
 stopifnot(!anyNA(p$i),!anyNA(p$j),all(d$outlet[p$i]!=d$outlet[p$j]))
 p=p[d$topic[i]==d$topic[j]]
 ns=nrow(p)
 p=p[d$cue[i]!=d$cue[j]]
 nc=nrow(p)
 p[,ci:=fifelse(d$cue[i],i,j)]
 p[,ni:=fifelse(d$cue[i],j,i)]
 z=p[!d$bad[i]&!d$bad[j]&d$distinct[i]==1L&d$distinct[j]==1L&d$first[i]==d$first[j]]
 evalpairs=function(a,flag,type) {
   if(!nrow(a))return(data.table(threshold=th,test=type,same_topic=ns,mixed_cue=nc,pairs=0L,groups=0L))
   a=copy(a)
   a[,c("u","v"):=.(flag[ci],flag[ni])]
   a[,score:=as.numeric(u)-as.numeric(v)]
   g=a[,.(delta=mean(score),disagree=any(score!=0)),component]
   outlets=unique(c(d$outlet[a$ci],d$outlet[a$ni]))
   leave=vapply(outlets,function(o){
      m=a[d$outlet[ci]!=o&d$outlet[ni]!=o,.(delta=mean(score)),component]
      if(nrow(m))100*mean(m$delta) else NA_real_
   },numeric(1))
   data.table(threshold=th,test=type,same_topic=ns,mixed_cue=nc,pairs=nrow(a),groups=nrow(g),articles=uniqueN(c(a$ci,a$ni)),
    outlets=length(outlets),cue_only=sum(a$score==1),other_only=sum(a$score== -1),both=sum(a$u&a$v),neither=sum(!a$u&!a$v),
    discordant_groups=sum(g$disagree),group_pp=100*mean(g$delta),pair_pp=100*mean(a$score),
    omit_min=if(any(is.finite(leave)))min(leave,na.rm=TRUE) else NA_real_,omit_max=if(any(is.finite(leave)))max(leave,na.rm=TRUE) else NA_real_)
 }
 rbindlist(list(evalpairs(z,d$matched,"single_value"),evalpairs(p[!is.na(d$pos[i])&!is.na(d$pos[j])],d$named,"any_amount")),fill=TRUE)
}
x=rbindlist(lapply(c("0.9","0.95","identical"),eligible),fill=TRUE)
print(x)
# Suppress very thin subsets. No outlet, article, date, amount or component IDs leave the analysis.
thin=which(x$outlets<5|x$groups<10|is.na(x$outlets))
if(length(thin))for(nm in setdiff(names(x),c("threshold","test","pairs","same_topic","mixed_cue")))set(x,i=thin,j=nm,value=NA)
fwrite(x,"tables/pairs.csv",eol="\n",na="NA")
