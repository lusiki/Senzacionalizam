source("R/frame.R")
ks=readRDS(cp("kept.rds"))
stopifnot(all(file.exists(work(seq_along(ks),"flags"))))

d=rbindlist(lapply(seq_along(ks), function(k)readRDS(work(k,"flags"))[row%in%ks[[k]]]))
stopifnot(nrow(d)==sum(lengths(ks)),!anyDuplicated(d$row))
d[,date:=as.IDate(day,origin="1970-01-01")]
d[,year:=year(date)]
d[,mo:=format(date,"%Y-%m")]
d[,scope:=roster$scope[match(outlet,roster$outlet)]]
stable=d[,.N,.(outlet,year)][,.(ok=.N==5&&min(N)>=100),outlet][ok==TRUE]$outlet
d[,stable:=outlet%in%stable]
saveRDS(d,cp("all.rds"),compress=FALSE)
put=function(x,name)fwrite(x,paste0("tables/",name,".csv"))
common=function(d,by){
 d[,.(articles=.N,outlets=uniqueN(outlet),cues=sum(cue),affect=sum(affect),extreme=sum(extreme),conflict=sum(conflict),urgent=sum(urgent),hedged=sum(hedge),body_hedge_only=sum(weak&!hedge),lead_hedged=sum(weak),question=sum(question),bang=sum(bang),capitals=sum(caps),numbers=sum(digit),evo=sum(evo),look=sum(look),demonstrative=sum(demonstrative),mean_words=mean(length_words),cue_pct=100*mean(cue)),by=by]
}
put(common(d,"year"),"annual")
put(common(d,"mo"),"monthly")
put(common(d,c("outlet","scope","stable")),"publishers")
put(common(d,c("outlet","year","stable")),"publisher-years")
put(common(d,"scope"),"scope")
put(common(d,"topic"),"topics")
put(common(d,c("topic","year")),"topic-years")
put(common(d[stable==TRUE&format(date,"%m-%d")<="11-29"],"year"),"balanced")
put(common(d[words>=150],"year"),"longer")
put(d[,.(articles=.N,present=sum(!is.na(likes)&!is.na(ncomments)&!is.na(shares)),any_positive=sum(likes>0|ncomments>0|shares>0,na.rm=T)),mo],"web-monitor")
put(d[,.(articles=.N,with_detail=sum(!is.na(pos)),in_title=sum(!is.na(pos)&named),body_only=sum(!is.na(pos)&!named),median_word=median(as.numeric(pos[!named]),na.rm=TRUE),after100=sum(pos>100&!named,na.rm=TRUE)),.(topic,detail,cue)],"details-cue")
put(d[,.(articles=.N,with_detail=sum(!is.na(pos)),in_title=sum(!is.na(pos)&named),body_only=sum(!is.na(pos)&!named),median_word=median(as.numeric(pos[!named]),na.rm=TRUE),after100=sum(pos>100&!named,na.rm=TRUE)),.(topic,detail)],"details")
# Daily volume relative to the median day for that outlet in that calendar month
v=d[,.(n=.N,hits=sum(cue)),.(date,outlet,mo)]
v[,high:=n>median(n),.(outlet,mo)]
v=v[,.(articles=sum(n),cues=sum(hits)),.(outlet,mo,high)]
v[,compare:=.N==2,.(outlet,mo)]
put(v[compare==TRUE,.(cells=.N,n=sum(articles),cues=sum(cues),equal_cell_rate=mean(cues/articles)),high],"volume")
put(d[stable==TRUE,.(n=.N,hits=sum(cue)),.(outlet,year)][,.(outlets=.N,mean_pct=mean(100*hits/n),median_pct=median(100*hits/n)),year],"equal-site")
# Concentrated coverage in the largest seven-day weather windows per year
weather=d[,.(n=.N,a=sum(topic=="weather"),h=sum(cue&topic=="weather")),date]
setorder(weather,date)
weather[,yr:=year(date)]
weather[,total:=frollsum(a,7),yr]
top=weather[!is.na(total),.(end=date[which.max(total)]),yr]
weather[,peak:=date<=top$end[match(yr,top$yr)]&date>top$end[match(yr,top$yr)]-7]
put(weather[,.(weather_articles=sum(a),cues=sum(h),peak_end=top$end[match(yr[1],top$yr)]),.(yr,peak)],"weather-weeks")
put(d[,.(outlets=uniqueN(outlet),outlets_evo=uniqueN(outlet[evo]),outlets_look=uniqueN(outlet[look]),outlets_deictic=uniqueN(outlet[demonstrative])),year],"spread")
bad=as.IDate(c("2022-01-05","2022-02-03","2022-02-24","2022-03-21","2022-04-04","2022-06-23","2022-08-09"))
put(common(d[year==2022&!date%in%bad],"year"),"without-flagged")
print(fread("tables/annual.csv"))
