source("R/config.R")
con=connect(2)
args=as.integer(commandArgs(TRUE))
if(!length(args))args=c(1,1)
extra=length(args)>2
base=page_map[batch=="base",page]
dir.create(cp("extra"),showWarnings=FALSE)
ps=paste(q(if(extra)setdiff(pages,base) else base),collapse=",")
order=unique(c(which(dates>="2025-10-06"&dates<="2025-10-12"),seq(1,length(dates),by=60),seq_along(dates)))
for(k in seq(args[1],length(order),by=args[2])){
 i=order[k]; day=dates[i]; dest=if(extra)cp("extra",paste0(day,".parquet")) else rawpath(day)
 if(file.exists(dest))next
 tmp=paste0(dest,".tmp")
 sql=paste0("COPY (
 WITH a AS (SELECT type, url, insertTime, title, fullText, likeCount, commentCount, shareCount,
 CASE WHEN type='web' THEN regexp_replace(lower(regexp_extract(url,'^https?://([^/:?#]+)',1)),'^www\\.','')
 WHEN type='comment' THEN replace(title,'Comment on post on Facebook page ','') ELSE \"from\" END host
 FROM read_json(",q(files[i]),",format='array',columns={type:'VARCHAR',url:'VARCHAR',insertTime:'BIGINT',title:'VARCHAR',fullText:'VARCHAR',likeCount:'BIGINT',commentCount:'BIGINT',shareCount:'BIGINT','from':'VARCHAR'},maximum_object_size=268435456)
 WHERE type IN ('web','facebook','comment'))
 SELECT type,host,CASE WHEN type='web' THEN url END url, CASE WHEN type<>'comment' THEN insertTime END ts, CASE WHEN type='web' THEN title END title,
 CASE WHEN type='comment' THEN CASE WHEN regexp_matches(lower(fullText),'click[ -]?bait|klikbejt|klik[ -]?mamac|mamac za klik|lov na klik|skuplja(te|ju) klik|sramotan naslov|lažan naslov|lažni naslov|obmanjujući naslov') THEN 'hit' WHEN length(trim(fullText))>0 THEN 'readable' END ELSE fullText END body, likeCount likes, commentCount AS ncomments, shareCount shares
 FROM a WHERE ",if(extra)"type <> 'web' AND " else "type='web' OR "," host IN (",ps,")
 ) TO ",q(tmp)," (FORMAT parquet,COMPRESSION snappy,ROW_GROUP_SIZE 4096)")
 tryCatch({dbExecute(con,sql);stopifnot(file.rename(tmp,dest))},error=function(e){message("Error ",day," ",substr(conditionMessage(e),1,200));stop("check source")})
 if(k<=12||k%%20<=args[2])message(k," ",day," ",Sys.time())
}
dbDisconnect(con,shutdown=TRUE)
