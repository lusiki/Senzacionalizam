source("R/setup.R",encoding="UTF-8")
source("R/estimate.R",encoding="UTF-8")
d=getbase()
z=features(d)
flow=z[,.(articles=.N,both=sum(both),only_title=sum(only_title),only_body=sum(only_body),neither=sum(neither),
           by100=sum(either100),body100=sum(body100),joint100=sum(joint100)),.(topic,cue)][order(topic,cue)]
stopifnot(all(flow[,articles==both+only_title+only_body+neither]))
fwrite(flow,"tables/flow.csv",eol="\n")
checks=list(fit(d,"primary"),fit(d,"screened",all=TRUE),fit(d,"min1",1),fit(d,"min10",10))
for(t in topics)checks[[t]]=fit(d[topic==t],t)
for(y in 2022:2026){
 checks[[paste0("omit",y)]]=fit(d[year!=y],paste0("omit",y))
 checks[[paste0("year",y)]]=fit(d[year==y],paste0("year",y))
}
checks$short=fit(d[words<150],"short")
checks$medium=fit(d[words>=150&words<300],"medium")
checks$long=fit(d[words>=300],"long")
checks$body200=fit(d[words>=200],"body200")
checks$calendar=fit(d[format(date,"%m-%d")<="11-29"],"calendar")
bad=as.IDate(c("2022-01-05","2022-02-03","2022-02-24","2022-03-21","2022-04-04","2022-06-23","2022-08-09"))
checks$flagged=fit(d[!date%in%bad],"drop_flagged")
checks$apr=fit(d[format(date,"%Y-%m")!="2024-04"],"drop_april24")
stable=readRDS(cp("stable.rds"))
checks$stable=fit(d[outlet%in%stable],"stable")
out=savefit(checks,"primary")
# Independent application of the original base-R prototype to both universes.
ref=amount_analysis(d)
for(j in c("primary","screened")){
 v=if(j=="primary")ref$conditional else ref$all_screened
 r=out[spec==j][match(v$estimates$outcome,outcome)]
 stopifnot(max(abs(r$gap-v$estimates$common_pp))<1e-8,all(r$cells==v$coverage$cells),
  all(r$kept_cue==v$coverage$cue_kept),all(r$kept_other==v$coverage$other_kept))
}
print(out[spec=="primary"&outcome%in%c("headline","body100","either100")])
capture.output(sessionInfo(),file="session.txt")
