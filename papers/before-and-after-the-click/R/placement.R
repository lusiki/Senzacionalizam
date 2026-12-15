# Version 2. All inputs are aggregate tables from the original analysis.
suppressPackageStartupMessages(library(data.table))
tab=function(s)fread(file.path("tables",paste0(s,".csv")), na.strings="NA")
publish=function(x,s)fwrite(x,file.path("tables",paste0(s,".csv")),eol="\n",na="NA")
p=tab("primary")
q=tab("secondary")
d=tab("denominator")
f=tab("flow")
m=tab("forms-common")
# Four mutually exclusive first locations. All shares refer to the full group.
loc=function(sample,topic,window,N,cells,H,C,ever){
  stopifnot(length(H)==2L,length(C)==2L,length(ever)==2L,all(C>=H),all(ever+1e-8>=C),
     all(ever<=100+1e-8),all(H>=0),all(ever>H))
  x=data.table(sample,topic,window,N,cells,cue=c(TRUE,FALSE),headline=H,
     opening=C-H,later=pmax(0,ever-C),absent=pmax(0,100-ever))
  x[,silent:=100-headline]
  x[,c("open_if_silent","later_if_silent","absent_if_silent"):=
       .(100*opening/silent,100*later/silent,100*absent/silent)]
  x[,open_if_silent_present:=100*opening/(opening+later)]
  x
}
two=function(s,k) {u=s[outcome==k];stopifnot(nrow(u)==1L);c(u$cue_pct,u$other_pct)}
out=list()
for(t in c("all","pensions","work","taxes")){
 s=d[topic==t]
 out[[length(out)+1]]=loc("fixed",t,100L,s$articles[1],s$cells[1],
   two(s,"H_screened"),two(s,"C_screened"),two(s,"body_share")+two(s,"title_alone"))
}
for(nm in c("primary","pensions","work","taxes","screened","raw","single","multiple",
            "short","medium","long","group_weight")){
 s=rbindlist(list(p,q,tab("group-weight")))[spec==nm]
 t=if(nm%in%c("pensions","work","taxes"))nm else "all"
 sample=if(nm%in%c("primary","pensions","work","taxes"))"body" else nm
 for(k in c(25L,50L,100L,150L,200L)){
  out[[length(out)+1]]=loc(sample,t,k,s$kept_cue[1]+s$kept_other[1],s$cells[1],
   two(s,"headline"),two(s,paste0("either",k)),100-two(s,"neither"))
 }
}
for(i in c("exact","evo","other")){
 v=m[match(c(i,"none"),form)]
 out[[length(out)+1]]=loc(paste0("form_",i),"all",100L,sum(m$articles),v$cells[1],
  v$headline,v$either100,c(100,100))
}
# Unweighted counts for an editorial review. Late = body-only, first match past 100.
u=f[,.(articles=sum(articles),headline=sum(both+only_title),early=sum(body100-joint100),
       late=sum(only_body-body100+joint100),absent=sum(neither)),cue][order(-cue)]
stopifnot(all(u[,articles==headline+early+late+absent]))
u[,silent:=articles-headline]
u[,c("share_screened","share_early","share_late","share_body_only"):=
      .(100*articles/sum(articles),100*early/sum(early),100*late/sum(late),100*(early+late)/sum(early+late))]
u[,c("early_rate","late_rate"):=.(100*early/articles,100*late/articles)]
out[[length(out)+1]]=loc("unweighted","all",100L,sum(u$articles),NA_integer_,
   100*u$headline/u$articles,100*(u$headline+u$early)/u$articles,100-100*u$absent/u$articles)
x=rbindlist(out)
stopifnot(!anyDuplicated(x,by=c("sample","topic","window","cue")))
# For a population with body amounts, opening = silent * early among silent.
# For the full screen, opening among silent = body hit among silent * early among such hits.
components=x[,{
 stopifnot(.N==2L,cue[1],!cue[2])
 broad=sample[1]%in%c("fixed","screened","unweighted")
 pool=if(broad)open_if_silent+later_if_silent else silent
 rate=open_if_silent_present
 y=if(broad)open_if_silent else opening
 stopifnot(max(abs(y-pool*rate/100))<1e-8)
 .(target=if(broad)"opening_if_silent" else "opening",
   cue_pool=pool[1],other_pool=pool[2],cue_rate=rate[1],other_rate=rate[2],
   gap=y[1]-y[2],pool_pp=(pool[1]-pool[2])*mean(rate)/100,
   rate_pp=(rate[1]-rate[2])*mean(pool)/100)
},by=.(sample,topic,window)]
stopifnot(max(abs(components[,gap-pool_pp-rate_pp]))<1e-8)
publish(x,"first-mention")
publish(components,"components")
publish(u,"review")
print(x[topic=="all"&window==100L&sample%in%c("body","fixed","screened","unweighted"),.(sample,cue,headline,opening,later,absent,open_if_silent,later_if_silent,absent_if_silent)])
print(components[window==100L & (sample%in%c("body","fixed","screened","unweighted","single","raw","form_exact"))])
print(u)
# Recombine disjoint topic cells with their original pooled article counts.
cuts=c("headline","either25","either50","either100","either150","either200")
z=p[spec%in%c("work","pensions","taxes") & outcome%in%cuts]
z[,n:=kept_cue+kept_other]
J=rbindlist(lapply(c("none","work","pensions","taxes"),function(omit){
 a=z[spec!=omit,.(articles=sum(n),cells=sum(cells),gap=weighted.mean(gap,n)),outcome]
 a[,excluded:=omit]
 a[match(cuts,outcome)]
}))
stopifnot(max(abs(J[excluded=="none",gap]-p[spec=="primary"][match(cuts,outcome),gap]))<1e-8)
publish(J,"omit-topic")
print(J[excluded=="work"])
