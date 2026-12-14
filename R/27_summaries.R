# Aggregate the form, vocabulary, concentration and reading checks inside
# the external workspace. Copy only reviewed, anonymous outputs for publication.
source("R/frame.R",encoding="UTF-8")
source("R/22_weights.R",encoding="UTF-8")
setDTthreads(3)
ks=readRDS(cp("kept.rds"))
stopifnot(length(ks)==length(batch))
if(!file.exists(cp("agency.rds"))){
 z=connect(2)
 sql=paste0("SELECT * FROM read_csv_auto(",q(cp("work","x*.csv")),",header=true,columns={'row':'INTEGER',dt:'DATE',outlet:'VARCHAR',ts:'BIGINT',uk:'VARCHAR',good:'BOOLEAN',listing:'BOOLEAN',has_title:'BOOLEAN',has_text:'BOOLEAN'})")
 dbExecute(z,paste("create view coverage as",sql))
 ag=dbGetQuery(z,paste0('select arg_min("row",struct_pack(s:=ts,r:="row")) as id from coverage where good AND outlet=',q(agency),' group by uk'))$id
 saveRDS(split(ag,ag%/%1000000L),cp("agency.rds"))
 dbDisconnect(z,shutdown=TRUE)
}
ag=readRDS(cp("agency.rds"))
d=rbindlist(lapply(seq_along(batch), function(k) {
 x=readRDS(work(k,"form"))
 x[row%in%c(ks[[as.character(k)]],ag[[as.character(k)]])]
}))
d[,date:=as.IDate(day,origin="1970-01-01")]
d[,year:=year(date)]
d[,agency_flag:=outlet==agency]
stopifnot(!anyDuplicated(d$row))
# Count coverage before comparing the two source classes. Coarsen agency-only
# totals in any release. Retain dated monitoring details only in this workspace.
a=d[agency_flag==TRUE,.(days=uniqueN(day),articles=.N),.(year,month=month(date))]
fwrite(a,cp("agency-monitor.csv"))
saveRDS(d,cp("extension.rds"),compress=FALSE)
d=d[agency_flag==FALSE]
panel=d[,.N,by=.(outlet,year)][,.(ok=.N==5&&min(N)>=100),by=outlet][ok==TRUE,outlet]
d[,stable:=outlet%in%panel]
by_site=function(x)x[,.(articles=.N,cues=sum(cue)),by=.(outlet,year,stable)]
write_weights(outlet_weights(by_site(d),by_site(d[format(date,"%m-%d")<="11-29"])))
annual=fread("tables/annual.csv")[order(year)]
code=c("evo_wh","evo_other","provjerite","pogledajte","other_invite","dem_noun","dem_other")
d[,n_forms:=rowSums(.SD),.SDcols=code]
stopifnot(all(d$cue==(d$n_forms>0)))
d[,check_or_look:=provjerite|pogledajte]
d[,overlap:=n_forms>=2]
d[,length_group:=fifelse(words>=150,"150+","50-149")]
d[,scope:=roster$scope[match(outlet,roster$outlet)]]
fn=function(dat,by)dat[,c(list(articles=.N,cues=sum(cue)),lapply(.SD,sum)),by=by,.SDcols=c(code,"overlap","check_or_look")]
yy=fn(d,"year")[order(year)]
stopifnot(identical(yy$articles,annual$articles),identical(yy$cues,annual$cues),
 all(yy$evo_wh+yy$evo_other==annual$evo),all(yy$dem_noun+yy$dem_other==annual$demonstrative))
put=function(a,n)fwrite(a,file.path("tables",paste0(n,".csv")),eol="\n")
put(yy,"forms-year")
for(dim in c("length_group","topic","scope")){
 u=fn(d,c("year",dim))
 setorderv(u,c("year",dim))
 put(u,paste0("forms-",sub("_group","",dim)))
}
# Openings. Screening happens after counting and before public output.
v=lapply(seq_along(batch),function(k)readRDS(work(k,"vocab")))
sigs=vapply(v,"[[",character(1),"sig")
ref=fread("validation/input-hashes.csv")
stopifnot(identical(sigs,ref$sha256))
y=rbindlist(lapply(v,"[[","data"))
stopifnot(nrow(y)==sum(annual[year%in%c(2022,2026),articles]))
openings=function(w) {
 u=y[,.(n=.N,outlets=uniqueN(outlet)),by=c("year",w)]
 setnames(u,w,"opening")
 u=u[!is.na(opening)&!grepl("[0-9]",opening)&n>=500&outlets>=10]
 z=merge(u[year==2022,.(opening,n22=n,sites22=outlets)],u[year==2026,.(opening,n26=n,sites26=outlets)],by="opening")
 z[,tokens:=if(w=="first")1L else 2L]
 z[,pct22:=100*n22/annual[year==2022,articles]]
 z[,pct26:=100*n26/annual[year==2026,articles]]
 z[,change_pp:=pct26-pct22]
 z[order(-change_pp)]
}
o=rbind(openings("first"),openings("two"))
fwrite(o,cp("opening-candidates.csv"),bom=TRUE)
message("Forms and vocabulary reconciled against ",length(sigs)," retained-article batches")
