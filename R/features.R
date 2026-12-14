rx=fread("dictionaries/rules.csv",encoding="UTF-8")
tx=fread("dictionaries/topics.csv",encoding="UTF-8")
bounds=function(x)paste0("(?:^| )(?:",x,")(?= |$)")
hit=function(x,p)grepl(bounds(p),x,perl=TRUE)
flags=function(head,title){
 m=as.data.table(setNames(lapply(rx$pattern[1:8],function(p)hit(head,p)),rx$name[1:8]))
 m[,cue:=evo|look|demonstrative]
 m[,question:=stri_detect_fixed(title,"?")]
 m[,bang:=stri_detect_fixed(title,"!")]
 m[,caps:=grepl("\\b[A-ZČĆŠĐŽ]{4,}\\b",title,perl=TRUE)]
 m[,digit:=grepl("[0-9]",head)]
 m
}
topic=function(x){
 t=rep("other",length(x))
 for(i in 1:(nrow(tx)-1)){
  z=which(t=="other")
  t[z[hit(x[z],tx$pattern[i])]]=tx$topic[i]
 }
 t
}
measure=function(d){
 m=flags(d$head,d$title)
 m[,topic:=topic(paste(d$head,stri_sub(d$body,1,350)))]
 m[,detail:=tx$detail[match(topic,tx$topic)]]
 m[,pos:=NA_integer_]
 m[,named:=FALSE]
 for(n in unique(m$detail)){
  idx=which(m$detail==n)
  pat=rx$pattern[match(n,rx$name)]
  # position of first qualifying word in the cleaned article
  a=regexpr(bounds(pat),d$body[idx],perl=T)
  ix=which(a>0)
  m$pos[idx[ix]]=stri_count_fixed(stri_sub(d$body[idx[ix]],1,a[ix])," ")+1L
  m$named[idx]=hit(d$head[idx],pat)
 }
 m[,weak:=hit(stri_sub(d$body,1,350),rx$pattern[8])]
 m[,length_words:=stri_count_fixed(d$head," ")+1L]
 m[,nchar:=stri_length(d$head)]
 m
}