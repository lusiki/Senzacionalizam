source("R/setup.R",encoding="UTF-8")
con=connect(1)
setDTthreads(1)
ref=readRDS(ties)
duckdb_register(con,"hosts",hosts)
load_day=function(day) {
 sql=paste0("WITH web AS (SELECT regexp_replace(lower(regexp_extract(url,'^https?://([^/:?#]+)',1)),'^www\\.','') AS host, url, insertTime ts, title, fullText AS body, likeCount likes, commentCount AS ncomments, shareCount shares
 FROM read_json(",q(files[match(day,dates)]),",format='array',columns={type:'VARCHAR',url:'VARCHAR',insertTime:'BIGINT',title:'VARCHAR',fullText:'VARCHAR',likeCount:'BIGINT',commentCount:'BIGINT',shareCount:'BIGINT'},maximum_object_size=268435456)
 WHERE type='web')
 SELECT outlet,",q(day)," AS dt,ts,replace(title,chr(0),' ') AS title,replace(body,chr(0),' ') AS body,likes,ncomments,shares,
 md5(regexp_replace(regexp_replace(url,'^https?://(www\\.)?',''),'[/?#]*([?#].*)?$','')) AS uk,
 regexp_matches(regexp_replace(url,'^https?://[^/]+/?',''),'^($|[?#]|(tag|tagovi|tags|autor|autori|author|category|rubrika|pretraga|search|page|stranica|osmrtnice|oglasi)(/|$))') AS listing
 FROM web JOIN hosts USING(host)")
 as.data.table(dbGetQuery(con,sql))
}
for(k in chunks()){
 if(file.exists(work(k)))next
 d=rbindlist(lapply(batch[[k]],load_day))
 d[,day:=as.integer(as.Date(dt))]
 d[,head:=clean(title)]
 d[,original:=body]
 d[,body:=strip(body,head)]
 d[,words:=fifelse(nzchar(body),stri_count_fixed(body," ")+1L,0L)]
 d[,good:=!is.na(body)&words>=50&!is.na(head)&stri_length(head)>=10&!listing]
 d[,priority:=1L]
 d[ref,on=.(uk,ts),desired:=i.signature]
 d[!is.na(desired)&good==TRUE,priority:=as.integer(tie_hash(head,body,likes,ncomments,shares)!=desired)]
 d[,desired:=NULL]
 setorder(d,ts,uk,priority,head,body,likes,ncomments,shares,na.last=TRUE)
 d[,row:=k*1000000L+.I]
 d=d[good==TRUE]
 fwrite(d[,.(row,ts,uk,agency=outlet==agency_outlet)],work(k,"csv"))
 d[,screen:=topic(paste(head,stri_sub(body,1,350)))]
 d[!(screen %in% topics),original:=NA_character_]
 d[,c("priority","good","listing"):=NULL]
 saveRDS(d,paste0(work(k),".tmp"),compress=FALSE)
 stopifnot(file.rename(paste0(work(k),".tmp"),work(k)))
 message(k," ",nrow(d)," ",Sys.time())
}
dbDisconnect(con,shutdown=TRUE)
