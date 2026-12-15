# Alternative definition on original strings. Measure the first recognised
# numeral's start in the same letter/digit tokenisation as the base analysis.
# Keys encode absolute magnitude and currency. No exchange rate conversion.
moneyparse=function(text) {
  x=stri_trans_tolower(stri_replace_all_regex(text,"[\\p{Z}\\s]+"," "),locale="hr")
  num="([0-9]+(?:(?:[.,]| (?=[0-9]{3}(?![0-9])))[0-9]+)*)"
  scale="(?: *(tisuć[\\p{L}]*|milijun[\\p{L}]*|milijard[\\p{L}]*))?"
  cur=" *(eur(?:a|o|ima|om|e|u)?|kun(?:a|e|u|ama|i|om)|kn|€)(?![\\p{L}0-9])"
  pat=paste0("(?<![\\p{L}0-9])(?<![0-9][.,])(?:",num,scale,cur,"|€ *",num,scale,"(?![\\p{L}0-9]))")
  ms=stri_match_all_regex(x,pat,omit_no_match=TRUE)
  ix=rep.int(seq_along(x),vapply(ms,nrow,integer(1)))
  z=data.table(pos=rep(NA_integer_,length(x)),firstkey=NA_character_,allkeys=NA_character_,distinct=0L,ambig=FALSE,unit=NA_character_)
  setnames(z,"firstkey","key");if(!length(ix))return(z)
  m=do.call(rbind,ms)
  at=unlist(lapply(stri_locate_all_regex(x,pat,omit_no_match=TRUE),function(u) u[,1L]),use.names=FALSE)
  number=ifelse(is.na(m[,2]),m[,5],m[,2])
  unit=ifelse(!is.na(m[,4])&grepl("^k",m[,4]),"HRK","EUR")
  m[is.na(m[,3]),3]=m[is.na(m[,3]),6]
  factor=ifelse(grepl("^milijard",m[,3]),1e9,ifelse(grepl("^milijun",m[,3]),1e6,ifelse(grepl("^tisu",m[,3]),1e3,1)))
  eu=grepl("^(?:[0-9]+|[0-9]{1,3}(?:[.][0-9]{3})+|[0-9]{1,3}(?: [0-9]{3})+)(?:,[0-9]{1,2})?$",number,perl=T)
  simple=grepl("^[0-9]+[.][0-9]{1,2}$",number)
  normalized=ifelse(eu,sub(",",".",gsub("[. ]","",number)),ifelse(simple,number,NA_character_))
  cents=round(as.numeric(normalized)*factor*100)
  bad=is.na(cents)|cents>2^53
  key=ifelse(bad,NA_character_,paste0(unit,sprintf("%.0f",cents)))
  u=data.table(i=ix,start=at,keyval=key,bad=bad,currency=unit)
  before=stri_sub(x[ix],pmax(1L,at-20L),at-1L)
  u[,uncertain:=stri_detect_regex(before,"(?:[-–—−]|[0-9] +do) *$")]
  b=u[,.(ambig=any(bad|uncertain)),i]
  z$ambig[b$i]=b$ambig
  v=u[!bad]
  if(nrow(v)){
    f=v[!duplicated(i)]
    pre=stri_sub(x[f$i],1L,f$start-1L)
    z$pos[f$i]=stri_count_regex(pre,"[\\p{L}0-9]+")+1L
    z$key[f$i]=f$keyval
    z$unit[f$i]=f$currency
    a=v[,.(d=uniqueN(keyval),keys=paste0("|",paste(unique(keyval),collapse="|"),"|")),i]
    z$distinct[a$i]=a$d
    z$allkeys[a$i]=a$keys
  }
  z
}
strip_original=function(orig,head,body) {
  # Use the same token prefix as the baseline. Subsequent symbols survive.
  b=clean(orig)
  idx=which(b!=body)
  if(length(idx)){
    n=stri_count_fixed(head[idx]," ")+1L
    ends=stri_locate_all_regex(orig[idx],"[\\p{L}0-9]+")
    end=mapply(function(a,j) a[j,2L],ends,n)
    orig[idx]=stri_sub(orig[idx],end+1L)
  }
  stopifnot(all(clean(orig)==body))
  list(text=orig,removed=b!=body,unstripped=b)
}
test_parser=function() {
 x=moneyparse(c("a 1.234,56 eura","b 1 234,56 EUR","a 1234.56 €","a €1234,56","mil 1,5 milijuna kuna","a 100,000 eura","nema","a 0,25 kn i 12,5 kuna","1.234 eura","a 5 € i 5 EUR"))
 stopifnot(all(x$key[1:4]=="EUR123456"),all(x$pos[1:4]==2L),
           x$key[5]=="HRK150000000",x$ambig[6],is.na(x$key[6]),x$distinct[7]==0L,
           x$key[8]=="HRK25",x$distinct[8]==2L,x$key[9]=="EUR123400",x$distinct[10]==1L)
 z=moneyparse(c("€5 milijuna","50–100 eura","−20 kn"))
 stopifnot(z$key[1]=="EUR500000000",all(z$ambig[2:3]))
 invisible(TRUE)
}
