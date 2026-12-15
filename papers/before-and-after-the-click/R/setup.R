invisible(Sys.setlocale("LC_CTYPE","English_United States.utf8"))
options(encoding="UTF-8",warn=1)
suppressPackageStartupMessages({library(DBI);library(duckdb);library(data.table);library(stringi);library(digest)})
setDTthreads(1)
root=normalizePath(".",winslash="/")
up=Sys.getenv("PLACEMENT_INPUTS")
repo=Sys.getenv("PLACEMENT_CODE")
cache=Sys.getenv("PLACEMENT_WORK")
archive=Sys.getenv("DETERM_TEACHING_ARCHIVE")
ties=Sys.getenv("PLACEMENT_TIES")
needed=c("PLACEMENT_INPUTS","PLACEMENT_CODE","PLACEMENT_WORK","DETERM_TEACHING_ARCHIVE","PLACEMENT_TIES","PLACEMENT_HOSTS")
missing_env=needed[!nzchar(Sys.getenv(needed))]
if(length(missing_env))stop("Restricted inputs required. See README. Missing ",paste(missing_env,collapse=", "))
stopifnot(!any(grepl("(^|[/\\\\])private([/\\\\]|$)",c(up,cache,archive,ties,repo,Sys.getenv("PLACEMENT_HOSTS")),ignore.case=T)))
dir.create(cache,recursive=TRUE,showWarnings=FALSE)
stopifnot(!startsWith(tolower(normalizePath(cache,winslash="/")),tolower(root)))
cp=function(...)file.path(cache,...)
q=function(x)paste0("'",gsub("'","''",gsub("\\\\","/",x),fixed=T),"'")
connect=function(threads=1) {
 z=dbConnect(duckdb())
 dbExecute(z,paste("set threads=",threads))
 dbExecute(z,"set memory_limit='2GB'")
 dbExecute(z,"SET preserve_insertion_order=false")
 z
}
dates=as.character(seq(as.Date("2022-01-01"),as.Date("2026-11-29"),by="day"))
files=file.path(archive,paste0("v2-",dates,".json"))
r=fread(file.path(up,"research-plan","roster.csv"),encoding="UTF-8")
roster=r[,.(outlet=unlist(strsplit(outlets," ",fixed=T))),by=scope]
hosts=fread(Sys.getenv("PLACEMENT_HOSTS"),encoding="UTF-8")
agency_outlet=roster[scope=="agency",outlet]
stopifnot(length(agency_outlet)==1L,identical(names(hosts),c("outlet","host")))
stopifnot(!anyDuplicated(hosts$host),all(hosts$outlet%in%roster$outlet))
clean=function(x)stri_trim_both(stri_replace_all_regex(stri_trans_tolower(x,locale="hr"),"[^\\p{L}0-9]+"," "))
strip=function(x,t) {b=clean(x);z=which(stri_startswith_fixed(paste0(b," "),paste0(t," "))); b[z]=stri_sub(b[z],stri_length(t[z])+2L);b}
batch=split(dates,ceiling(seq_along(dates)/5))
work=function(k,ext="rds")cp(sprintf("x%03d.%s",k,ext))
chunks=function() {a=as.integer(commandArgs(TRUE));if(length(a)<2)seq_along(batch) else seq(a[1],length(batch),by=a[2])}
tie_hash=function(head,body,likes,ncomments,shares){
 v=enc2utf8(paste(head,body,likes,ncomments,shares,sep="\n"))
 unname(vapply(v,digest,character(1),algo="sha256",serialize=FALSE))
}
source(file.path(root,"R","features.R"),encoding="UTF-8")
topics=c("pensions","work","taxes")
save_atomic=function(x,p){saveRDS(x,paste0(p,".tmp"),compress=FALSE);stopifnot(file.rename(paste0(p,".tmp"),p))}
