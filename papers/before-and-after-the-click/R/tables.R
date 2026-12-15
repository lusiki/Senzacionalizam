invisible(Sys.setlocale("LC_CTYPE","English_United States.utf8"))
suppressPackageStartupMessages(library(data.table))
dir.create("tex",showWarnings=FALSE)
read=function(n)fread(file.path("tables",paste0(n,".csv")),encoding="UTF-8",na.strings="NA")
P=read("primary");Q=read("secondary");G=read("group-weight")
A=rbindlist(list(P,Q,G),use.names=TRUE)
stopifnot(!anyDuplicated(A[,.(spec,outcome)]))
num=function(x)formatC(x,format="f",digits=2)
dif=function(x)paste0("$",sprintf("%+.2f",x),"$")
count=function(x)formatC(x,big.mark=",",format="d")
line=function(...)paste0(paste(...,sep=" & ")," \\\\")
output=function(n,v) writeLines(v,paste0("tex/",n,".tex"),useBytes=TRUE)
F=read("flow")[,lapply(.SD,sum),cue,.SDcols=3:10][order(-cue)]
stopifnot(all(F[,articles==both+only_title+only_body+neither]))
out=list()
for(j in 1:2){
 v=F[j]
 out[[j]]=line(c("With cue","Without cue")[j],count(v$both),count(v$only_body),count(v$only_title),count(v$neither),count(v$articles))
}
output("flow",unlist(out))
cmp=function(n,sel,titles){
 x=A[spec==sel]
 v=c("headline","body100","either100")
 x=x[match(v,outcome)]
 output(n,line(titles,num(x$cue_pct),num(x$other_pct),dif(x$gap),paste0("[",dif(x$omit_min),", ",dif(x$omit_max),"]")))
}
cmp("core","primary",c("Headline","First 100 body words","Either location"))
tab=function(n,sel,titles){
 stopifnot(length(sel)==length(titles))
 t=dcast(A[spec%in%sel&outcome%in%c("headline","body100","either100","first_quarter")],
   spec+kept_cue+kept_other+cells+outlets~outcome,value.var="gap")[match(sel,spec)]
 stopifnot(!anyNA(t))
 output(n,line(titles,count(t$kept_cue+t$kept_other),count(t$cells),dif(t$headline),dif(t$body100),dif(t$either100)))
}
tab("checks",c("primary","min1","min10","stable","calendar","drop_flagged","drop_april24","group_weight",
               "short","medium","long","body200","body_lead","body_whole","unstripped"),
 c("Primary comparison","At least one per group","At least ten per group","Stable outlet panel","Same end date each year",
 "Omit flagged 2022 days","Omit April 2024","Equal weight per story group","50--149 words","150--299 words",
 "300 or more words","At least 200 words","Topic from opening alone","Topic from whole body","Retain repeated title"))
tab("money",c("raw","hrk","eur","raw_2022","raw_after22","single","multiple","repeat_first","repeat_single"),
 c("Punctuation preserved","First match in kuna","First match in euros","2022","2023 through 2026","One distinct amount","Several distinct amounts","Repeat first amount","Repeat sole amount"))
tab("phrases",c("exact","evo","other"),c("\\emph{Evo koliko}","Other \\emph{evo}","Remaining cues"))
tab("years",paste0("omit",2022:2026),paste("Omit",2022:2026))
D=read("denominator")[topic=="all"]
sel=c("body_share","H_screened","H_conditional","C_screened","C_conditional")
s=D[match(sel,outcome)]
output("decomp",line(c("Body, anywhere","Headline","Headline","Headline or opening","Headline or opening"),c("All","All","Body amount","All","Body amount"),num(s$cue_pct),num(s$other_pct),dif(s$gap)))
z=read("pairs")[threshold!="identical"]
output("pairs",line(ifelse(z$test=="single_value","Same amount","Any amount"),ifelse(z$threshold=="0.9","90\\%","95\\%"),count(z$pairs),count(z$groups),count(z$discordant_groups),dif(z$group_pp)))
L=read("first-mention")
U=read("components")
g=U[sample=="body"&topic=="all"]
output("increments",line(count(g$window),num(g$cue_rate),num(g$other_rate),dif(g$pool_pp),dif(g$rate_pp),dif(g$gap)))
z=L[window==100 & topic=="all" & sample%in%c("fixed","screened","unweighted")]
z=z[order(match(sample,c("fixed","screened","unweighted")),-cue)]
output("silent",line(rep(c("Fixed weights","Broader weights","Unweighted"),each=2),
  rep(c("Cue","No cue"),3),num(z$open_if_silent),num(z$later_if_silent),num(z$absent_if_silent)))
j=read("omit-topic")
m=dcast(P[spec%in%c("work","pensions","taxes") & outcome%in%c("headline","either25","either50","either100","either200")],
  spec+kept_cue+kept_other~outcome,value.var="gap")[match(c("work","pensions","taxes"),spec)]
m[,n:=kept_cue+kept_other]
m=rbind(m[,.(n,headline,either25,either50,either100,either200)],dcast(j[excluded=="work"],articles~outcome,
 value.var="gap")[,.(n=articles,headline,either25,either50,either100,either200)])
output("topic",line(c("Work","Pensions","Taxes and benefits","Excluding work"),count(m$n),dif(m$headline),dif(m$either25),dif(m$either50),dif(m$either100),dif(m$either200)))
r=read("review")
vals=rbind(r[,.(articles,headline,early,late,absent)],r[,lapply(.SD,sum),.SDcols=c("articles","headline","early","late","absent")])
output("review",line(c("With cue","Without cue","Total"),count(vals$headline),count(vals$early),count(vals$late),count(vals$absent),count(vals$articles)))
