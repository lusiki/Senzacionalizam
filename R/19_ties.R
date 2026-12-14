source("R/frame.R")
ks=readRDS(cp("kept.rds"))
# Compare the executed within-file tie order to a deterministic text sort.
u=rbindlist(lapply(seq_along(ks),function(k){
 d=readRDS(work(k))
 f=readRDS(work(k,"flags"))
 d[,selected:=row%in%ks[[k]]]
 d[,cue:=f$cue]
 dup=d[duplicated(d,by=c("uk","ts"))|duplicated(d,by=c("uk","ts"),fromLast=T)]
 if(!nrow(dup))return(NULL)
 setorder(dup,ts,uk,head,body,likes,ncomments,shares,na.last=TRUE)
 a=dup[selected==TRUE]
 y=unique(dup,by=c("uk","ts"))
 j=y[a,on=c("uk","ts"),.(uk,ts,orig=i.row,alt=row,old=i.cue,new=cue,diff=(head!=i.head | body!=i.body))]
 j[,batch:=k]
 j
}))
saveRDS(u[,.(batch,uk,ts,orig)],cp("reviewed-ties.rds"))
fwrite(u[,.(ties=.N,changed_text=sum(diff),cue_switches=sum(old!=new),delta_cues=sum(new)-sum(old),removed_cues=sum(old))],"validation/tie-order.csv")
print(fread("validation/tie-order.csv"))