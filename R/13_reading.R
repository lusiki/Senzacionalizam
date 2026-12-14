source("R/frame.R")
a=readRDS(cp("sample.rds"))
stopifnot(nrow(a)==4000,uniqueN(a$item_id)==4000,a[,all(uniqueN(partition)==1),story_id][,all(V1)])
ids=rbindlist(lapply(unique(a$row%/%1000000L),function(k)fread(work(k,"csv"),select=c("row","uk","ts"))[row%in%a$row]))
a=merge(a,ids,by="row")
z=connect(5)
duckdb_register(z,"items",a[,.(item_id,uk,ts)])
sql=paste0("SELECT item_id,replace(title,chr(0),' ') AS headline,replace(body,chr(0),' ') AS body FROM (SELECT md5(regexp_replace(regexp_replace(url,'^https?://(www\\.)?',''),'[/?#]*([?#].*)?$','')) AS uk,ts,title,body FROM ",scanfiles(rawpath(unique(as.character(as.IDate(a$day,origin="1970-01-01")))))," WHERE type='web') JOIN items USING(uk,ts)")
d=as.data.table(dbGetQuery(z,sql))
d[,head:=clean(headline)]
duckdb_register(z,"headings",d[,.(item_id,head,i=.I)])
h=dbGetQuery(z,"select item_id,md5(head) AS hh from headings order by i")
d=d[h$hh==a$hh[match(h$item_id,a$item_id)]]
d=d[stri_count_fixed(strip(body,head)," ")>=49]
d=unique(d,by=c("item_id","headline","body"))
if(anyDuplicated(d$item_id)){
 dup=unique(d$item_id[duplicated(d$item_id)])
 bridge=rbindlist(lapply(unique(a[item_id%in%dup]$row%/%1000000L),function(k)readRDS(work(k))[row%in%a$row,.(row,title,clean_body=body)]))
 sel=merge(a,bridge,by="row")
 cand=d[item_id%in%dup]
 cand=cand[strip(body,head)==sel$clean_body[match(item_id,sel$item_id)] & headline==sel$title[match(item_id,sel$item_id)]]
 setorder(cand,item_id,body)
 d=rbind(d[!item_id%in%dup],unique(cand,by="item_id"))
}
stopifnot(uniqueN(d$item_id)==4000,!anyDuplicated(d$item_id))
set.seed(20261214)
for(r in 1:2){
 v=d[sample(.N)]
 fwrite(v[,.(item_id,headline)],cp(paste0("reader",r,"-pass1.csv")),bom=T,quote=T)
 fwrite(v[,.(item_id,headline,body)],cp(paste0("reader",r,"-pass2.csv")),bom=T,quote=T)
}
fwrite(a[,.(articles=.N,groups=uniqueN(story_id)),partition],"validation/reading.csv")
dbDisconnect(z,shutdown=T)
