# Additional purposive reading set. All row-level outputs stay in the
# protected workspace. This is separate from the original reader split.
source("R/frame.R",encoding="UTF-8")
pool=readRDS(cp("extension.rds"))[agency_flag==FALSE & amount_gap==TRUE]
exclude=readRDS(cp("review-exclusions.rds"))
stopifnot(is.numeric(exclude))
old=readRDS(cp("sample.rds"))
stopifnot(nrow(old)==4000)
# Exclude every article with a cross-outlet link >=.85. Also exclude old
# reading items by outlet and day, avoiding dependence on tie ordering.
pool=pool[!row%in%exclude]
pool=pool[!old,on=.(outlet,day)]
stopifnot(all(pool$topic%in%c("pensions","taxes")),all(pool$cue))
setorder(pool,year,topic,day,outlet,row)
set.seed(20261214)
a=pool[,.(row=sample(row,20L),eligible=.N),by=.(year,topic)]
stopifnot(nrow(a)==200L,!anyDuplicated(a$row))
a[,item_id:=sprintf("M%03d",sample(.N))]
a[,batch:=row%/%1000000L]
q=rbindlist(lapply(unique(a$batch),function(k)readRDS(work(k))[row%in%a$row,.(row,uk,ts,signature=tie_hash(head,body,likes,ncomments,shares))]))
q=merge(q,a,by="row")[order(item_id)]
stopifnot(nrow(q)==200L,!anyNA(q),!anyDuplicated(q$row))
# Retain a roster for authorised retrieval of originals, not a coding file.
saveRDS(q[,.(item_id,row,batch,year,topic,uk,ts,signature)],cp("money-queue.rds"))
fwrite(q[,.(screened=eligible[1],selected=.N),.(year,topic)][order(year,topic)],
       file.path("tables","money-queue.csv"),eol="\n")
