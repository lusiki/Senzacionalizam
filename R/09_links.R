source("R/frame.R")
ks=readRDS(cp("kept.rds"))
fb=paste0("fb",2022:2026,".rds")
stopifnot(all(file.exists(cp(fb))))

b=rbindlist(lapply(cp(fb),readRDS))
b[,pid:=.I]
setkey(b,day)
z=rbindlist(lapply(seq_along(batch),function(k){
 d=readRDS(work(k))
 d=d[row%in%ks[[k]]&stri_length(head)>=35,.(outlet,day,head,row,prefix=stri_sub(head,1,35))]
 f=b[day>=min(d$day)-1 & day<=max(d$day)+1,.(outlet,fday=day,h,pid,prefix)]
 y=merge(f,d,by=c("outlet","prefix"),allow.cartesian=T)
 y[abs(day-fday)<=1&stri_startswith_fixed(paste0(h," "),paste0(head," ")),.(row,pid)]
}))
w=z[!duplicated(pid)&!duplicated(pid,fromLast=T)]
f=b[w,on="pid"]
f[,c("h","prefix"):=NULL]
setorder(f,ts,pid)
f=unique(f,by="row")
fwrite(data.table(posts=nrow(b),pages=uniqueN(b$page),candidates=nrow(z),unambiguous=nrow(w),articles=nrow(f)),"tables/fb-linkage.csv")
fwrite(b[,.(posts=.N,usable_likes=sum(!is.na(likes)),usable_comments=sum(!is.na(ncomments)),usable_shares=sum(!is.na(shares)),cue_posts=sum(cue)),.(page,year=substr(dt,1,4))],"tables/facebook-pages.csv")
saveRDS(f,cp("linked.rds"),compress=FALSE)
# Separate full Facebook-post screening for sensitivity to the exact-headline restriction
b[,c("h","prefix"):=NULL]
saveRDS(b,cp("screen.rds"),compress=FALSE)
