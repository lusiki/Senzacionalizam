source("R/comparison.R",encoding="UTF-8")
setDTthreads(3)
getbase=function(){
 d=readRDS(cp("baseline.rds"))
 d[,date:=as.IDate(day,origin="1970-01-01")]
 d[,wt:=1]
 d
}
features=function(z){
 d=z[,.(outlet,topic,year,cue,wt,words,pos,named)]
 d[,body:=!is.na(pos)]
 d[,headline:=named]
 d[,both:=body&headline]
 d[,only_title:=!body&headline]
 d[,only_body:=body&!headline]
 d[,neither:=!body&!headline]
 for(k in c(25L,50L,100L,150L,200L)){
  p=d$body&d$pos<=k
  d[,(paste0("body",k)):=p]
  d[,(paste0("either",k)):=p|headline]
 }
 d[,first_quarter:=body&pos/words<=.25]
 d[,joint100:=body100&headline]
 d[,earlyonly:=body100&!headline]
 d
}
# Common weights. Counts determine support even in the grouped sensitivity.
fit=function(z,label,minimum=5L,all=FALSE,weighted=FALSE){
 d=features(if(all)z else z[!is.na(pos)])
 if(!nrow(d))stop("empty input ",label)
 v=setdiff(names(d),c("outlet","topic","year","cue","wt","words","pos","named"))
 a=d[,c(list(N=.N,W=sum(wt)),lapply(.SD,function(y)sum(y*wt))),by=.(outlet,topic,year,cue),.SDcols=v]
 raw=a[,lapply(.SD,sum),cue,.SDcols=c("N","W",v)]
 b=merge(a[cue==TRUE],a[cue==FALSE],by=c("outlet","topic","year"),suffixes=c(".y",".n"))
 b=b[N.y>=minimum&N.n>=minimum]
 cover=data.table(spec=label,minimum=minimum,universe=if(all)"screened" else "body",
   cue_n=raw[cue==TRUE,N],other_n=raw[cue==FALSE,N],kept_cue=sum(b$N.y),kept_other=sum(b$N.n),
   cells=nrow(b),outlets=uniqueN(b$outlet))
 if(!nrow(b))return(cover)
 w=b$W.y+b$W.n
 results=rbindlist(lapply(v,function(k){
   u=100*b[[paste0(k,".y")]]/b$W.y
   t=100*b[[paste0(k,".n")]]/b$W.n
   sw=tapply(w,b$outlet,sum)
   g=tapply(w*(u-t),b$outlet,sum)
   loo=if(length(sw)>1)(sum(g)-g)/(sum(sw)-sw) else NA_real_
   data.table(outcome=k,full_cue=100*raw[cue==TRUE,get(k)/W],full_other=100*raw[cue==FALSE,get(k)/W],
    retained_cue=weighted.mean(u,b$W.y),retained_other=weighted.mean(t,b$W.n),
    cue_pct=weighted.mean(u,w),other_pct=weighted.mean(t,w),gap=weighted.mean(u-t,w),
    equal_outlet=mean(g/sw),omit_min=min(loo),omit_max=max(loo))
 }))
 results[,full_gap:=full_cue-full_other]
 results[,retained_gap:=retained_cue-retained_other]
 stopifnot(abs(results[outcome=="either100",gap]-results[outcome=="headline",gap]-results[outcome=="earlyonly",gap])<1e-8)
 if(!weighted){
   ref=compare_counts(as.data.frame(a),v,minimum)$estimates
   stopifnot(max(abs(ref$common_pp-results$gap))<1e-8)
 }
 cbind(cover[rep(1L,nrow(results))],results)
}
savefit=function(lst,name){
 s=rbindlist(lst,fill=TRUE)
 s[cells==0L,c("cue_n","other_n"):=.(NA_integer_,NA_integer_)]
 fwrite(s,file.path("tables",paste0(name,".csv")),eol="\n",na="NA")
 invisible(s)
}
