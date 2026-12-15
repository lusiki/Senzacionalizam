source("R/setup.R",encoding="UTF-8")
source("R/estimate.R",encoding="UTF-8")
base=getbase()
e=lapply(work(seq_along(batch),"extra"),readRDS)
u=rbindlist(lapply(e,function(q)q$small))
z=rbindlist(lapply(work(seq_along(batch),"parsed"),readRDS))
f=rbindlist(lapply(e,function(q)q$flow))[,.(articles=sum(n)),.(main,short,full)][order(main,short,full)]
stopifnot(sum(f$articles)==7727248,sum(f[main==TRUE,articles])==nrow(base))
fwrite(f,"tables/screen-flow.csv",eol="\n")
u[,wt:=1]
d=merge(u[topic%in%topics],z,by="row")
stopifnot(nrow(d)==nrow(base),!anyDuplicated(d$row))
setorder(base,row)
for(k in c("named","topic","pos","cue","outlet","day","words","row"))stopifnot(identical(base[[k]],d[[k]]))
stopifnot(all(d[form=="none",!cue]),all(d[form!="none",cue]))
a=copy(u[lead%in%topics]);a[,topic:=lead]
b=copy(u[whole%in%topics]);b[,topic:=whole]
lst=list(fit(a,"body_lead"),fit(b,"body_whole"))
for(g in c("exact","evo","other")){
 lst[[g]]=fit(d[form%in%c("none",g)],g)
}
t=d[!is.na(pos),.N,.(outlet,topic,year,form)][,.(keep=.N==4&&min(N)>=5),.(outlet,topic,year)][keep==TRUE]
if(nrow(t)){
  a=d[t,on=.(outlet,topic,year),nomatch=0][!is.na(pos)]
  rates=a[,.(n=.N,H=mean(named),B=mean(pos<=100),C=mean(named|pos<=100)),.(outlet,topic,year,form)]
  rates[,weight:=sum(n),.(outlet,topic,year)]
  out=rates[,.(cells=.N,outlets=uniqueN(outlet),articles=sum(n),headline=100*weighted.mean(H,weight),body100=100*weighted.mean(B,weight),either100=100*weighted.mean(C,weight)),form]
  fwrite(out[order(form)],"tables/forms-common.csv",eol="\n")
}
p=copy(d);p[,pos:=unstripped]
lst$unstripped=fit(p,"unstripped")
lst$no_prefix=fit(d[removed==FALSE],"no_prefix")
r=copy(d);r[,c("pos","named"):=.(rawpos,rawtitle)]
lst$raw=fit(r,"raw")
lst$hrk=fit(r[unit=="HRK"],"hrk")
lst$eur=fit(r[unit=="EUR"],"eur")
lst$after=fit(r[year>2022],"raw_after22")
lst$before=fit(r[year==2022],"raw_2022")
lst$single=fit(r[!bad&distinct==1L],"single")
lst$multi=fit(r[!bad&distinct>1L],"multiple")
rr=copy(r[bad==FALSE]);rr[,named:=matched]
lst$repeat_value=fit(rr,"repeat_first")
lst$strict_single=fit(rr[distinct==1L],"repeat_single")
# C in repeat specifications means the first body magnitude is repeated
# in the headline or appears by the specified cutoff in the body.
savefit(lst,"secondary")
stats=d[,.(n=.N,prefix_removed=sum(removed),base=sum(!is.na(pos)),revised=sum(!is.na(rawpos)),
  old_only=sum(!is.na(pos)&is.na(rawpos)),new_only=sum(is.na(pos)&!is.na(rawpos)),ambiguous=sum(bad),
  single=sum(!bad&distinct==1),multiple=sum(!bad&distinct>1),exact_cue=sum(form=="exact")),cue]
fwrite(stats[order(cue)],"tables/parser.csv",eol="\n")
save_atomic(d[,.(row,topic,cue,outlet,first,bad,distinct,matched,named,pos,year,words)],cp("money.rds"))
message("Reconciled article rows, alternative measures complete.")
