source("R/frame.R")
ks=readRDS(cp("kept.rds"))
con=connect(4)
b=rbindlist(lapply(cp(paste0("fb",2022:2026,".rds")),readRDS))
b[,pid:=.I]
setkey(b,day)
z=rbindlist(lapply(seq_along(batch),function(k){
 d=readRDS(work(k))
 d=d[row%in%ks[[k]]&stri_length(head)>=35&outlet%in%b$outlet,.(outlet,day,head=paste0(" ",head," "),row)]
 f=b[day>=min(d$day)-1 & day<=max(d$day)+1,.(outlet,day,h=paste0(" ",h," "),pid)]
 duckdb_register(con,"webs",d)
 duckdb_register(con,"posts",f)
 p=as.data.table(dbGetQuery(con,"select pid,w.\"row\" as id from (select pid,outlet,h,unnest([day-1,day,day+1]) as day from posts) p join webs w using(day,outlet) where contains(p.h,w.head)"))
 duckdb_unregister(con,"webs");duckdb_unregister(con,"posts")
 if(k%%20==0)message(k," ",Sys.time())
 p
}))
w=z[!duplicated(pid)&!duplicated(pid,fromLast=T)]
f=b[w,on="pid"]
f[,c("h","prefix"):=NULL]
setnames(f,"id","row")
setorder(f,ts,pid)
f=unique(f,by="row")
fwrite(data.table(posts=nrow(b),pages=uniqueN(b$page),candidates=nrow(z),unambiguous=nrow(w),articles=nrow(f)),"tables/any-linkage.csv")
saveRDS(f,cp("any.rds"),compress=FALSE)
dbDisconnect(con,shutdown=TRUE)