source("R/frame.R")
z=connect(3)
a=rbindlist(lapply(seq_along(batch),function(k){
 d=readRDS(work(k))
 f=readRDS(work(k,"flags"))
 duckdb_register(z,"heads",data.frame(idx=seq_len(nrow(d)),heading=d$head))
 zz=dbGetQuery(z,"select md5(heading) as hh from heads order by idx")
 duckdb_unregister(z,"heads")
 stopifnot(identical(d$row,f$row),identical(f$hh,zz$hh))
 tied=d[duplicated(d,by=c("uk","ts"))|duplicated(d,by=c("uk","ts"),fromLast=T)]
 dd=tied[,.(variants=uniqueN(head),bodies=uniqueN(body)),.(uk,ts)]
 data.table(batch=k,checked=nrow(d),wrong_hash=sum(f$hh!=zz$hh),tied=nrow(dd),changed_title=sum(dd$variants>1),changed_body=sum(dd$bodies>1))
}))
print(colSums(a));fwrite(a,"validation/keys.csv")
dbDisconnect(z,shutdown=T)