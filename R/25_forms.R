# Run in the external workspace after the article batches exist.
source("R/frame.R",encoding="UTF-8")
source("R/features.R",encoding="UTF-8")
setDTthreads(1)
wh <- "(?:što|šta|tko|koji|koja|koje|koji[hm]|kojem|kojoj|koju|kojeg|koga|kome|čiji|čija|čije|kako|koliko|kolika|koliki|kolike|kada|kad|gdje|kud|kuda|kamo|odakle|zašto|čime|zbog čega)"
noun <- strsplit(rx$pattern[3],"|ovo je",fixed=TRUE)[[1]][1]
for(k in chunks()){
 file=work(k,"form")
 if(file.exists(file))next
 stopifnot(file.exists(work(k)))
 d=readRDS(work(k))
 m=flags(d$head,d$title)
 e=hit(d$head,paste("evo",wh))
 n=hit(d$head,noun)
 f=data.table(row=d$row,day=d$day,outlet=d$outlet,ts=d$ts,words=d$words,topic=topic(paste(d$head,stri_sub(d$body,1,350))),
   cue=m$cue,digit=m$digit,evo_wh=e,evo_other=m$evo & !e,
   provjerite=hit(d$head,"provjerite"),pogledajte=hit(d$head,"pogledajte"),
   other_invite=hit(d$head,"pogledaj|doznajte|saznajte"),
   dem_noun=n,dem_other=m$demonstrative & !n)
 stopifnot(all(f[,cue==(evo_wh|evo_other|provjerite|pogledajte|other_invite|dem_noun|dem_other)]))
 f[,amount_gap:=FALSE]
 j=f[topic%in%c("pensions","taxes") & cue==TRUE,which=TRUE]
 f$amount_gap[j]=hit(d$body[j],rx$pattern[10]) & !hit(d$head[j],rx$pattern[10])
 saveRDS(f,paste0(file,".tmp"),compress=FALSE)
 stopifnot(file.rename(paste0(file,".tmp"),file))
 message(k," ",Sys.time())
}
