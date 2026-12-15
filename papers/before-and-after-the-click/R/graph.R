source("R/setup.R",encoding="UTF-8")
source("R/estimate.R",encoding="UTF-8")
source("R/match_fast.R",encoding="UTF-8")
stopifnot(match_selftest())
ks=unlist(readRDS(cp("kept.rds")),use.names=FALSE)
p=rbindlist(lapply(work(seq_along(batch),"edges"),readRDS))
p=p[a%in%ks & b%in%ks]
stopifnot(all(p$a<p$b),!anyDuplicated(p,by=c("a","b")),min(p$sim)>=.9)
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
d=getbase()
ref=fread(file.path(repo,"docs/tables/similarity.csv"))
audit=list()
for(th in c("0.9","0.95","identical")){
 q=if(th=="identical")copy(p[exact==TRUE]) else copy(p[sim>=as.numeric(th)])
 q[,component:=group(a,b)]
 members=unique(rbind(q[,.(row=a,component)],q[,.(row=b,component)]))
 stopifnot(!anyDuplicated(members$row))
 n=data.table(threshold=th,articles=nrow(members),pairs=nrow(q),stories=uniqueN(q$component))
 stopifnot(all(n==ref[threshold==th,names(n),with=FALSE]))
 audit[[th]]=n
 if(th=="0.9"){
   d[members,on="row",component:=i.component]
   d[is.na(component),component:=row]
   d[,wt:=1/.N,component]
   # Reallocate one unit per group across eligible body-positive members only.
   d[!is.na(pos),wt:=1/.N,component]
   s=fit(d,"group_weight",weighted=TRUE)
   fwrite(s,"tables/group-weight.csv",eol="\n")
 }
 q=q[a%in%d$row&b%in%d$row]
 save_atomic(q,cp(paste0("graph-",th,".rds")))
}
a=rbindlist(audit)
print(a)
fwrite(a,"tables/graph.csv",eol="\n")
