source("R/frame.R")
source("R/match.R")
con=connect(2)
for(k in chunks()){
 out=cp("matches",paste0(k,".rds"))
 if(file.exists(out))next
 ks=if(k<length(batch)) k:(k+1L) else k
 stopifnot(all(file.exists(work(ks))))

 x=readRDS(work(k))
 end=max(x$day)
 if(length(ks)>1)x=rbind(x,readRDS(work(k+1))[day<=end+2])
 x=x[outlet!=agency,.(row,day,outlet,body)]
 p=match_articles(x,conn=con)
 p=p[x$day[i]<=end & pmin(x$day[i],x$day[j])<=end]
 p[,c("a","b"):=.(x$row[i],x$row[j])]
 saveRDS(p[,.(a,b,sim,exact)],out,compress=FALSE)
 message(k," ",nrow(x)," ",nrow(p)," ",Sys.time())
}
dbDisconnect(con,shutdown=TRUE)
