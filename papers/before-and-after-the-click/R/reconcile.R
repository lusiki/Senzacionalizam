source("R/setup.R",encoding="UTF-8")
m=lapply(work(seq_along(batch),"check"),readRDS)
h=vapply(m,function(x)x$hash,character(1))
stopifnot(identical(unname(h),fread(file.path(up,"validation","input-hashes.csv"))$sha256))
cnt=rbindlist(lapply(m,function(x)x$counts))[,.(articles=sum(n),cues=sum(cues)),by=.(outlet,year)]
aa=cnt[,.(articles=sum(articles),cues=sum(cues),outlets=.N),year][order(year)]
annual=fread(file.path(repo,"docs/tables/annual.csv"))
stopifnot(all(aa==annual[,names(aa),with=FALSE]))
stable=cnt[,.(ok=.N==5&&min(articles)>=100),outlet][ok==TRUE,outlet]
stopifnot(length(stable)==99)
d=rbindlist(lapply(m,function(x)x$money))
stopifnot(!anyDuplicated(d$row),all(d$detail=="amount"))
obs=d[,.(articles=.N,with_detail=sum(!is.na(pos)),in_title=sum(!is.na(pos)&named),body_only=sum(!is.na(pos)&!named),median_word=median(as.numeric(pos[!named]),na.rm=TRUE),after100=sum(pos>100&!named,na.rm=TRUE)),by=.(topic,cue)][order(topic,cue)]
ref=fread(file.path(repo,"docs/tables/details-cue.csv"))[detail=="amount"][order(topic,cue)]
stopifnot(nrow(obs)==6L,all(obs==ref[,names(obs),with=FALSE]))
v=paste0("HR-7bae13c276-M",substr(digest(list(h,digest(file="analysis-record.csv",algo="sha256")),algo="sha256",serializeVersion=2),1,8))
fwrite(obs,"tables/reconciliation.csv")
writeLines(c(paste("version:",v),"source: HR-7bae13c276",paste("matched_batch_hashes:",length(h)),paste("urls:",sum(cnt$articles)),paste("stable_outlets:",length(stable)),paste("selected_articles:",nrow(d))),"version.yml")
save_atomic(stable,cp("stable.rds"))
save_atomic(d,cp("baseline.rds"))
message("Batch hashes, annual and six study rows verified. ",v)
