source("R/frame.R")
source("R/features.R")
z=dbConnect(duckdb(),dbdir=Sys.getenv("SENS_LEGACY"),read_only=TRUE)
dbExecute(z,"SET threads=3")
dbExecute(z,"SET memory_limit='4GB'")
duckdb_register(z,"hosts",hosts)
a=rbindlist(lapply(1:12,function(m){
 sql=paste0("SELECT outlet,title,body,url,datetime FROM (SELECT regexp_replace(lower(regexp_extract(url,'^https?://([^/:?#]+)',1)),'^www\\.','') host,replace(title,chr(0),' ') title,replace(full_text,chr(0),' ') body, url,datetime FROM media_data_all WHERE source_type='web' AND datetime>='2021-01-01' AND datetime<'2022-01-01' AND month(datetime)=",m,") JOIN hosts USING(host) WHERE outlet<>",q(agency))
 d=as.data.table(dbGetQuery(z,sql))
 setnames(d,tolower(names(d)))
 d[,uk:=sub("/+$","",sub("[?#].*","",sub("^https?://(www\\.)?","",url)))]
 d=d[!grepl("^($|(tag|tagovi|tags|autor|autori|author|category|rubrika|pretraga|search|page|stranica|osmrtnice|oglasi)(/|$))",sub("^[^/]+/?","",uk))]
 d[,head:=clean(title)];d[,body:=strip(body,head)]
 d=d[!is.na(head)&stri_length(head)>=10&!is.na(body)&stri_count_fixed(body," ")>=49]
 d[,cue:=flags(head,title)$cue]
 print(c(m,nrow(d)))
 d[,.(datetime,outlet,uk,cue)]
}))
setorder(a,datetime,uk)
a=unique(a,by="uk")
fwrite(a[,.(articles=.N,outlets=uniqueN(outlet),cues=sum(cue)),.(month=substr(datetime,1,7))],"tables/legacy.csv")
dbDisconnect(z,shutdown=T)
