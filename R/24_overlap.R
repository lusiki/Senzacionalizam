# Restricted inputs only. Use inside the external workspace.
source("R/frame.R")
source("R/match.R")
setDTthreads(1)
con=connect(1)
for(k in chunks()){
 file=cp("matches",paste0("band-",k,".rds"))
 if(file.exists(file))next
 ks=if(k<length(batch)) k:(k+1L) else k
 stopifnot(all(file.exists(work(ks))))
 x=readRDS(work(k))
 end=max(x$day)
 if(length(ks)>1)x=rbind(x,readRDS(work(k+1))[day<=end+2])
 x=x[,.(row,day,outlet,body)]
 p=match_articles(x,threshold=.60,conn=con,clean_spaces=FALSE)
 p=p[pmin(x$day[i],x$day[j])<=end]
 p[,c("a","b"):=.(x$row[i],x$row[j])]
 saveRDS(p[,.(a,b,sim)],paste0(file,".tmp"),compress=FALSE)
 stopifnot(file.rename(paste0(file,".tmp"),file))
 message(k," ",nrow(x)," ",nrow(p)," ",Sys.time())
}
dbDisconnect(con,shutdown=TRUE)
