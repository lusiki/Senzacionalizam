source("R/frame.R")
source("R/match.R")
con=connect(3)
duckdb_register(con,"hosts",pilot_hosts)
paths=rawpath(dates[dates>="2025-10-06"&dates<="2025-10-12"])
a=as.data.table(dbGetQuery(con,paste0("SELECT outlet,title,body,ts,url,substr(filename,-18,10) AS dt FROM ",scanfiles(paths)," JOIN hosts USING(host) WHERE type='web'")))
n=nrow(a)
a[,head:=clean(title)]
a[,body:=strip(body,head)]
a[,day:=as.integer(as.Date(dt))]
a[,words:=stri_count_fixed(body," ")+1L]
a[,uk:=sub("/+$","",sub("[?#].*","",sub("^https?://(www\\.)?","",url)))]
setorder(a,ts,uk,head)
a=unique(a[words>=50&!is.na(body)&!is.na(head)&stri_length(head)>=10],by="uk")
p=match_articles(a,.85,Inf,conn=con)
p[,different:=a$head[i]!=a$head[j]]
r=rbindlist(lapply(c(.85,.90,.95,1),function(t)p[if(t==1)exact else sim>=t,.(web_records=n,eligible=nrow(a),outlets=uniqueN(a$outlet),threshold=t,pairs=.N,different=sum(different),articles=uniqueN(c(i,j)))]))
print(r);fwrite(r,"tables/pilot.csv")
# Include matched and unmatched anchors for a nontrivial independent all-pairs check.
s=unique(c(p$i[1:80],p$j[1:80],seq_len(140)))
x=a[s]
z1=match_articles(x,.85,Inf,conn=con)
z2=match_articles(x,.85,Inf,TRUE)
stopifnot(isTRUE(all.equal(z1,z2,check.attributes=FALSE)))
fwrite(data.table(n=nrow(x),fast=nrow(z1),brute=nrow(z2),same=TRUE),"validation/recall.csv")
dbDisconnect(con,shutdown=TRUE)