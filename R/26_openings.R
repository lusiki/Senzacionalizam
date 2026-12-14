# External workspace. Retain the protected candidate file for disclosure review.
source("R/frame.R",encoding="UTF-8")
setDTthreads(1)
ks=readRDS(cp("kept.rds"))
for(k in chunks()){
 file=work(k,"vocab")
 if(file.exists(file))next
 d=readRDS(work(k))[row%in%ks[[as.character(k)]]]
 x=d[,.(uk,ts,head,body,likes,ncomments,shares)]
 setorder(x,uk)
 sig=digest(as.list(x),algo="sha256",serializeVersion=2)
 d[,year:=as.integer(substr(dt,1,4))]
 d=d[year%in%c(2022,2026)]
 y=d[,.(year,outlet,first=sub(" .*","",head),two=sub("^([^ ]+ [^ ]+).*","\\1",head))]
 y[!grepl(" ",two,fixed=TRUE),two:=NA_character_]
 saveRDS(list(sig=sig,articles=nrow(x),data=y),file,compress=FALSE)
 message(k," ",Sys.time())
}
