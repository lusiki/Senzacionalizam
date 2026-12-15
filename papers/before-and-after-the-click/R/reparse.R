source("R/setup.R",encoding="UTF-8")
source("R/parser.R",encoding="UTF-8")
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
for(k in chunks()){
 if(file.exists(work(k,"parsed")))next
 w=readRDS(work(k))[row%in%ks[[k]]&screen%in%topics]
 txt=strip_original(w$original,w$head,w$body)
 a=moneyparse(txt$text); b=moneyparse(w$title)
 matchval=!is.na(a$key)&!is.na(b$allkeys)&stri_detect_fixed(b$allkeys,paste0("|",a$key,"|"))
 stopifnot(!anyNA(matchval),all(is.na(a$pos)|a$pos<=w$words))
 z=data.table(row=w$row,removed=txt$removed,unstripped=position(txt$unstripped),
              rawpos=a$pos,rawtitle=!is.na(b$pos),matched=matchval,
              first=a$key,unit=a$unit,distinct=a$distinct,bad=a$ambig|b$ambig)
 save_atomic(z,work(k,"parsed"))
 message(k," ",Sys.time())
}
