source("R/frame.R")
con=connect(2)
reference=Sys.getenv("SENS_TIES","")
if(nzchar(reference))ref=readRDS(reference)
duckdb_register(con,"hosts",hosts)
for(k in chunks()){
 if(file.exists(work(k)))next
 paths=rawpath(batch[[k]])
 stopifnot(all(file.exists(paths)))
 sql=paste0("SELECT outlet,host,substr(filename,-18,10) AS dt, ts, replace(title,chr(0),' ') AS title, replace(body,chr(0),' ') AS body, likes, ncomments,shares,md5(regexp_replace(regexp_replace(url,'^https?://(www\\.)?',''),'[/?#]*([?#].*)?$','')) AS uk,
 regexp_matches(regexp_replace(url,'^https?://[^/]+/?',''),'^($|[?#]|(tag|tagovi|tags|autor|autori|author|category|rubrika|pretraga|search|page|stranica|osmrtnice|oglasi)(/|$))') AS listing
 FROM ",scanfiles(paths)," JOIN hosts USING(host) WHERE type='web'")
 d=as.data.table(dbGetQuery(con,sql))
 d[,day:=as.integer(as.Date(dt))]
 stopifnot(!anyNA(d$day))
 d[,head:=clean(title)]
 d[,body:=strip(body,head)]
 d[,words:=fifelse(nzchar(body),stri_count_fixed(body," ")+1L,0L)]
 d[,good:=!is.na(body)&words>=50&!is.na(head)&stri_length(head)>=10&!listing]
 d[,priority:=1L]
 if(nzchar(reference)){
   d[ref,on=.(uk,ts),desired:=i.signature]
   d[!is.na(desired)&good==TRUE,priority:=as.integer(tie_hash(head,body,likes,ncomments,shares)!=desired)]
   d[,desired:=NULL]
 }
 setorder(d,ts,uk,priority,head,body,likes,ncomments,shares,na.last=TRUE)
 d[,priority:=NULL]
 d[,row:=k*1000000L+.I]
 stopifnot(nrow(d)<1e6)
 setorder(d,ts,uk,head,na.last=TRUE)
 fwrite(d[,.(row,dt,outlet,ts,uk,good,listing,has_title=!is.na(head)&stri_length(head)>=10,has_text=!is.na(body)&words>=50)],work(k,"csv"))
 d=d[good==TRUE]
 saveRDS(d,work(k),compress=FALSE)
 message(k," ",nrow(d)," ",Sys.time())
}
dbDisconnect(con,shutdown=T)
