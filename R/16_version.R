# Version covers retained URL hashes, dates and the article evidence (including title & cleaned body).
source("R/frame.R")
setDTthreads(6)
ks=readRDS(cp("kept.rds"))
h=rbindlist(lapply(seq_along(ks),function(k){
 d=readRDS(work(k))[row%in%ks[[k]],.(uk,ts,head,body,likes,ncomments,shares)]
 setorder(d,uk)
 data.table(start=batch[[k]][1],articles=nrow(d),sha256=digest(as.list(d),algo="sha256",serializeVersion=2))
}))
fwrite(h,"validation/input-hashes.csv")
stopifnot(file.exists("tables/any-response.csv"))
a=c(h$sha256,vapply(c("research-plan/design.md",file.path(frame,c("roster.csv","hosts.csv","pilot.csv","pages.csv")),"dictionaries/rules.csv","dictionaries/topics.csv","tables/coverage.csv","tables/comments.csv","tables/legacy.csv","tables/response.csv","tables/any-response.csv"),sha,""))
sig=digest(unname(a),"sha256",serializeVersion=2)
v=paste0("rerun-",substr(sig,1,10))
writeLines(c(paste("version:",v),"dates: 2022-01-01 / 2026-11-29",paste("article_count:",sum(h$articles)),paste("release_sha256:",sig),"status: restricted comparison run"),"validation/version.yml")
writeLines(capture.output(sessionInfo()),"validation/session-info.txt")
print(v)
