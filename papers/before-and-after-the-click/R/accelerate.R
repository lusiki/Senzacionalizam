source("R/setup.R",encoding="UTF-8")
source("R/match_fast.R",encoding="UTF-8")
con=connect(1)
for(k in c(chunks()[chunks()>80],rev(chunks()[chunks()<=80]))) {
 if(file.exists(work(k,"edges"))) next
 ids=if(k<length(batch)) k:(k+1L) else k
 t=Sys.time()
 while(!all(file.exists(work(ids)))) {
   if(as.numeric(difftime(Sys.time(),t,units="mins"))>15)stop("Missing extraction batch")
   Sys.sleep(2)
 }
 x=readRDS(work(k))[,.(row,day,outlet,body)]
 end=max(x$day)
 if(length(ids)>1)x=rbind(x,readRDS(work(k+1))[day<=end+2,.(row,day,outlet,body)])
 x=x[outlet!=roster[scope=="agency",outlet][1]]
 p=match_articles(x,.90,conn=con,clean_spaces=FALSE)
 p=p[pmin(x$day[i],x$day[j])<=end]
 p=p[,.(a=x$row[i],b=x$row[j],sim,exact)]
 if(!file.exists(work(k,"edges"))) {
  saveRDS(p,work(k,"f.tmp"),compress=FALSE)
  if(!file.exists(work(k,"edges")))stopifnot(file.rename(work(k,"f.tmp"),work(k,"edges")))
 }
 message(k," ",Sys.time())
}
dbDisconnect(con,shutdown=TRUE)
