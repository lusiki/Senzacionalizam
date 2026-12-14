source("R/frame.R")
source("R/features.R")
con=connect(4)
stopifnot(all(file.exists(rawpath(dates))),all(file.exists(cp("extra",paste0(dates,".parquet")))))
allfiles=scanfiles(c(rawpath(dates),cp("extra",paste0(dates,".parquet"))))
u=as.data.table(dbGetQuery(con,paste0("SELECT type,substr(filename,-18,10) AS dt, count(*) AS total,
 count(body) as bodies, count(*) FILTER(WHERE type='comment' AND body='hit') hits FROM ",allfiles," group by type, dt")))
setorder(u,dt,type)
fwrite(u[type!="comment",.(dt,type,total,bodies)],"tables/coverage.csv")
v=u[type=="comment",.(days=.N,total=sum(total),readable=sum(bodies),hits=sum(hits)),.(year=substr(dt,1,4))]
fwrite(v,"tables/comments.csv")
print(v)
stopifnot(sum(u[type=="web"]$total)==28377395)
freadpg=page_map$page
pageout=page_map$outlet
for(y in 2022:2026){
 p=dates[substr(dates,1,4)==y]
 x=as.data.table(dbGetQuery(con,paste0("SELECT host AS page,ts,substr(filename,-18,10) AS dt,replace(body,chr(0),' ') AS post,likes,ncomments,shares FROM ",scanfiles(c(rawpath(p),cp("extra",paste0(p,".parquet"))))," WHERE type='facebook'")))
 x[,outlet:=pageout[match(page,freadpg)]]
 x[,day:=as.integer(as.Date(dt))]
 x[,h:=clean(stri_sub(post,1,350))]
 x=x[!is.na(h)&stri_length(h)>=10]
 x[,topic:=topic(h)]
 x[,cue:=flags(h,h)$cue]
 x[,prefix:=stri_sub(h,1,35)]
 x[,post:=NULL]
 saveRDS(x,cp(paste0("fb",y,".rds")),compress=FALSE)
 print(y)
}
dbDisconnect(con,shutdown=T)