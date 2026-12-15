source("R/setup.R",encoding="UTF-8")
ks=readRDS(cp("kept.rds"))
ref=fread(file.path(up,"validation","input-hashes.csv"))
for(k in chunks()) {
 if(file.exists(work(k,"check")))next
 d=readRDS(work(k))[row%in%ks[[k]]]
 a=d[,.(uk,ts,head,body,likes,ncomments,shares)]
 setorder(a,uk)
 hh=digest(as.list(a),algo="sha256",serializeVersion=2)
 stopifnot(hh==ref$sha256[k],nrow(d)==ref$articles[k],as.character(ref$start[k])==batch[[k]][1])
 d[,year:=as.integer(substr(dt,1,4))]
 d[,cue:=hit(head,rx$pattern[1])|hit(head,rx$pattern[2])|hit(head,rx$pattern[3])]
 counts=d[,.(n=.N,cues=sum(cue)),by=.(outlet,year)]
 d=d[screen%in%topics]
 hits=measure(d)
 stopifnot(all(hits$topic==d$screen),all(hits$cue==d$cue))
 z=cbind(d[,.(row,day,outlet,year,words)],hits[,.(cue,topic,detail,pos,named)])
 save_atomic(list(hash=hh,counts=counts,money=z),work(k,"check"))
 message(k," ",Sys.time())
}
