source("R/config.R")
r <- map("roster.csv")
roster <- r[, .(outlet = unlist(strsplit(outlets, " ", fixed = TRUE))), by = scope]
agency <- roster[scope == "agency", outlet]
hosts <- map("hosts.csv")[, .(outlet, host)]
pilot_hosts <- map("pilot.csv")[, .(outlet, host)]
stopifnot(length(agency) == 1L, !anyDuplicated(roster$outlet),
          !anyDuplicated(hosts$host), setequal(hosts$outlet, roster$outlet),
          all(page_map$outlet %in% roster$outlet), !anyDuplicated(pilot_hosts$host),
          all(pilot_hosts$outlet %in% roster$outlet))
clean=function(x)stri_trim_both(stri_replace_all_regex(stri_trans_tolower(x,locale="hr"),"[^\\p{L}0-9]+"," "))
strip=function(x,t) {b=clean(x);z=which(stri_startswith_fixed(paste0(b," "),paste0(t," "))); b[z]=stri_sub(b[z],stri_length(t[z])+2L);b}
batch=split(dates,ceiling(seq_along(dates)/5))
work=function(k,ext="rds")cp("work",sprintf("x%03d.%s",k,ext))
chunks=function() {a=as.integer(commandArgs(TRUE));if(length(a)<2)seq_along(batch) else seq(a[1],length(batch),by=a[2])}
tie_hash=function(head,body,likes,ncomments,shares){
 v=enc2utf8(paste(head,body,likes,ncomments,shares,sep="\n"))
 unname(vapply(v,digest,character(1),algo="sha256",serialize=FALSE))
}
scanfiles=function(paths)paste0("read_parquet([",paste(q(paths),collapse=","),"],filename=true)")
