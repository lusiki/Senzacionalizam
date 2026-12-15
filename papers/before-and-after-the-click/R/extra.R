source("R/setup.R",encoding="UTF-8")
source("R/money.R",encoding="UTF-8")
stopifnot(file.exists(cp("baseline.rds")),test_parser())
ks=readRDS(cp("kept.rds"))
pat=rx[name=="amount",pattern]
position=function(body){
 z=regexpr(bounds(pat),body,perl=TRUE)
 a=which(z>0)
 p=rep(NA_integer_,length(z))
 p[a]=stri_count_fixed(stri_sub(body[a],1,z[a])," ")+1L
 p
}
bodytopic=function(x){
 t=rep("other",length(x))
 # All three money screens are within the first four, after recall.
 stopifnot(setequal(tx$topic[1:4],c("recall",topics)))
 for(j in 1:4){
    idx=which(t=="other")
    t[idx[hit(x[idx],tx$pattern[j])]]=tx$topic[j]
 }
 t
}
for(k in chunks()){
 if(file.exists(work(k,"extra")))next
 d=readRDS(work(k))[row%in%ks[[k]]]
 d[,lead:=bodytopic(stri_sub(body,1,350))]
 d[,whole:=bodytopic(body)]
 flow=d[,.(n=.N),.(main=screen%in%topics,short=lead%in%topics,full=whole%in%topics)]
 u=d[screen%in%topics | lead%in%topics | whole%in%topics]
 u[,cue:=hit(head,rx$pattern[1])|hit(head,rx$pattern[2])|hit(head,rx$pattern[3])]
 u[,form:=fifelse(hit(head,"evo koliko"),"exact",fifelse(hit(head,"evo"),"evo",fifelse(cue,"other","none")))]
 u[,named:=hit(head,pat)]
 u[,pos:=position(body)]
 u[,year:=as.integer(substr(dt,1,4))]
 small=u[,.(row,day,outlet,year,words,topic=screen,lead,whole,cue,form,named,pos)]
 w=u[screen%in%topics]
 txt=strip_original(w$original,w$head,w$body)
 a=moneyparse(txt$text); b=moneyparse(w$title)
 matchval=!is.na(a$key)&!is.na(b$allkeys)&stri_detect_fixed(b$allkeys,paste0("|",a$key,"|"))
 stopifnot(!anyNA(matchval),all(is.na(a$pos)|a$pos<=w$words))
 z=data.table(row=w$row,removed=txt$removed,unstripped=position(txt$unstripped),
              rawpos=a$pos,rawtitle=!is.na(b$pos),matched=matchval,
              first=a$key,unit=a$unit,distinct=a$distinct,bad=a$ambig|b$ambig)
 save_atomic(list(small=small,raw=z,flow=flow),work(k,"extra"))
 message(k," ",Sys.time())
}
