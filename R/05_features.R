source("R/frame.R")
source("R/features.R")
con=connect(2)
for(k in chunks()){
 if(file.exists(work(k,"flags")))next
 stopifnot(file.exists(work(k)))

 d=readRDS(work(k))
 m=measure(d)
 duckdb_register(con,"heads",data.frame(i=seq_len(nrow(d)),head=d$head))
 m[,hh:=dbGetQuery(con,"select md5(head) AS hh from heads order by i")$hh]
 duckdb_unregister(con,"heads")
 w=cbind(d[,.(row,day,outlet,ts,words,likes,ncomments,shares)],m)
 saveRDS(w,work(k,"flags"),compress=FALSE)
 message(k," ",Sys.time())
}
dbDisconnect(con,shutdown=TRUE)
