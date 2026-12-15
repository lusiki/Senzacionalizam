# Checks on published aggregates. No archive, environment variables or network required.
suppressPackageStartupMessages(library(data.table))
read_csv=function(n)fread(file.path("tables",paste0(n,".csv")),encoding="UTF-8",na.strings="NA")
same=function(x,y,tol=1e-8){
 stopifnot(length(x)==length(y),all(is.finite(x)),all(is.finite(y)),all(abs(x-y)<tol))
}
ver=yaml::read_yaml("version.yml")
record=fread("analysis-record.csv")
stopifnot(identical(sort(record$File),c("design.md","protocol.md")))
for(i in seq_len(nrow(record)))stopifnot(digest::digest(file=record$File[i],algo="sha256")==tolower(record$Hash[i]))
cat("PASS  Design and protocol hashes. Analysis version",ver$version,"\n")
F=read_csv("flow")
R=read_csv("reconciliation")
stopifnot(nrow(F)==6L,nrow(R)==6L,all(F[,articles==both+only_title+only_body+neither]),
          all(F[,by100==body100+both+only_title-joint100]))
x=merge(F,R,by=c("topic","cue","articles"))
stopifnot(nrow(x)==6L,all(x[,with_detail==both+only_body & both==in_title & only_body==body_only &
               body100-joint100==body_only-after100]))
S=read_csv("screen-flow")
stopifnot(sum(S$articles)==ver$urls,sum(F$articles)==ver$selected_articles,
          S[main==TRUE,sum(articles)]==sum(F$articles),
          S[main==FALSE & full==TRUE,sum(articles)]==672045,
          S[main==TRUE & full==FALSE,sum(articles)]==9547)
P=read_csv("primary")
T=read_csv("secondary")
A=rbindlist(list(P,T,read_csv("group-weight")))
stopifnot(!anyDuplicated(A[,.(spec,outcome)]),all(A[is.na(outcome),cells]==0L))
A=A[!is.na(outcome)]
for(m in c("full","retained"))same(A[[paste0(m,"_gap")]],A[[paste0(m,"_cue")]]-A[[paste0(m,"_other")]])
same(A$gap,A$cue_pct-A$other_pct)
for(s in unique(A$spec)){
 z=A[spec==s]
 stopifnot(nrow(z)==19,all(z$cells>0),all(z$kept_cue<=z$cue_n),all(z$kept_other<=z$other_n))
 for(col in c("cue_pct","other_pct")){
  vals=setNames(z[[col]],z$outcome)
  same(unname(sum(vals[c("both","only_title","only_body","neither")])),100)
  same(vals["either100"],vals["headline"]+vals["body100"]-vals["joint100"])
  same(vals["either100"],vals["headline"]+vals["earlyonly"])
  for(k in c("either","body")){
   v=vals[paste0(k,c(25,50,100,150,200))]
   stopifnot(all(diff(v)> -1e-8),min(v)>=0,max(v)<=100+1e-8)
  }
 }
}
cat("PASS  Six topic rows, sample flow and",uniqueN(A$spec),"supported specifications.\n")
f=F[,.(n=sum(both+only_body),h=sum(both),early=sum(body100),joint=sum(joint100)),cue][order(-cue)]
f[,c("low","high","actual"):=.(100*(early-joint)/n,100*(early-joint+h)/n,100*early/n)]
bound=f[,c(low[1]-high[2],high[1]-low[2],actual[1]-actual[2])]
same(round(bound,2),c(-4.62,27.72,10.17))
p=P[spec=="primary"]
sel=c("headline","body100","either100")
m=p[match(sel,outcome)]
same(m$full_gap[2],bound[3])
same(round(m$gap,2),c(-6.19,9.69,7.65))
stopifnot(all(m$cells==522L),all(m$outlets==72L),all(m$kept_cue+m$kept_other==78211L),
          sum(f$n)==105978,m$omit_max[1]<0,min(m$omit_min[2:3])>0)
D=read_csv("denominator")
for(t in unique(D$topic)){
 d=D[topic==t]
 same(sum(d[startsWith(outcome,"part_"),gap]),d[outcome=="H_screened",gap])
 v=d[match(c("H_conditional","B_conditional","C_conditional"),outcome)]
 subset=P[spec==if(t=="all")"primary" else t]
 same(v$gap,subset[match(sel,outcome),gap])
}
hs=D[topic=="all"&outcome=="H_screened"]
stopifnot(hs$articles==216755L,round(hs$gap,2)==0.23)
cat(sprintf("PASS  Weighted gaps in percentage points. H %+.2f, B100 %+.2f, C100 %+.2f. Same cells, all articles, H %+.2f.\n",m$gap[1],m$gap[2],m$gap[3],hs$gap))
M=read_csv("parser")
stopifnot(all(M[,base-old_only+new_only==revised]),sum(M$revised)==110452,
          sum(M$ambiguous)==15126,sum(M$base)==sum(f$n),sum(M$n)==sum(F$articles))
g=read_csv("graph")
b=read_csv("pairs")
stopifnot(all(b$pairs<=b$mixed_cue),all(b$mixed_cue<=b$same_topic),
          all(b$same_topic<=g$pairs[match(b$threshold,g$threshold)]))
q=b[pairs>0]
stopifnot(all(q[,pairs==cue_only+other_only+both+neither]),all(q$discordant_groups<=q$groups))
same(q$pair_pp,100*(q$cue_only-q$other_only)/q$pairs)
stopifnot(b[test=="single_value"&threshold=="identical",pairs]==0,
          b[test=="single_value"&threshold=="0.9",group_pp]<0,
          b[test=="single_value"&threshold=="0.95",group_pp]>0)
cat("PASS  Parser transitions, pair accounting, direct pair means and matching sensitivity.\n")
a=read_csv("F01.1")
v=read_csv("F01.2")
w=read_csv("forms-common")
stopifnot(all(a$version==ver$version),all(v$version==ver$version),nrow(v)==4,nrow(a)==6,
          sum(v$articles)==36030,all(v$cells==109))
for(k in c("gap","cue_pct","other_pct"))same(a[[k]],p[[k]][match(a$outcome,p$outcome)])
for(k in c("headline","body100","either100"))same(v[[k]],w[[k]][match(v$form,w$form)])
L=read_csv("first-mention")
U=read_csv("components")
J=read_csv("omit-topic")
V=read_csv("review")
Y=read_csv("F01.3")
stopifnot(nrow(Y)==6L,all(Y$version==ver$version),sum(Y[cue==TRUE,N])==78211L,
          all(Y$headline>0),all(Y$opening>0),all(Y$later>0))
for(i in 1:nrow(Y)){
 v=P[spec==Y$topic[i]]
 z=if(Y$cue[i])"cue_pct" else "other_pct"
 same(Y$headline[i],v[outcome=="headline"][[z]])
 same(Y$opening[i],v[outcome=="earlyonly"][[z]])
 same(Y$later[i],100-v[outcome=="either100"][[z]])
}
cat("PASS  All three figure tables, sample counts and versions.\n")
same(L[,headline+opening+later+absent],rep(100,nrow(L)))
same(L[,open_if_silent+later_if_silent+absent_if_silent],rep(100,nrow(L)))
stopifnot(all(L$opening>=0),all(L$later>=0),all(L$absent>=0),
          !anyDuplicated(L,by=c("sample","topic","window","cue")))
for(n in c("body","fixed","screened","unweighted")){
 z=L[sample==n&topic=="all"&window==100][order(-cue)]
 stopifnot(nrow(z)==2L)
 if(n=="fixed"){
   k=D[topic=="all"]
   for(i in 1:2){
    b=k[[c("cue_pct","other_pct")[i]]]
    names(b)=k$outcome
    joint=b["B_screened"]+b["H_screened"]-b["C_screened"]
    same(z$opening[i],b["B_screened"]-joint)
    same(z$absent[i],100-b["body_share"]-b["title_alone"])
   }
 }
 if(n=="body")same(z$opening,c(p[outcome=="earlyonly",cue_pct],p[outcome=="earlyonly",other_pct]))
 if(n=="screened")same(z$opening,unlist(P[spec=="screened"&outcome=="earlyonly",.(cue_pct,other_pct)]))
 if(n=="unweighted")same(z$open_if_silent,100*V$early/V$silent)
}
for(i in seq_len(nrow(U))){
 u=U[i]
 z=L[sample==u$sample&topic==u$topic&window==u$window][order(-cue)]
 stopifnot(nrow(z)==2L)
 y=z$opening
 if(u$target=="opening_if_silent")y=100*y/(100-z$headline)
 same(u$gap,y[1]-y[2])
 same(u$gap,u$pool_pp+u$rate_pp)
 same(c(u$cue_rate,u$other_rate),100*z$opening/(z$opening+z$later))
}
same(round(U[sample=="body"&topic=="all"&window==100,.(pool_pp,rate_pp)] |> unlist(),2),c(2.82,11.02))
same(round(U[sample=="fixed"&topic=="all",.(pool_pp,rate_pp)] |> unlist(),2),c(9.42,5.44))
stopifnot(nrow(J)==24L)
for(i in seq_len(nrow(J))){
 t=J$excluded[i]
 k=J$outcome[i]
 total=p[outcome==k,gap]*78211
 sub=P[spec==t&outcome==k]
 drop=if(t=="none")0 else sub[,gap*(kept_cue+kept_other)]
 same(J$gap[i],(total-drop)/J$articles[i])
}
same(round(J[excluded=="work" & outcome%in%c("either25","either100"),gap],2),c(-2.87,4.57))
same(V$late,R[,.(late=sum(after100)),cue][order(-cue),late])
same(V$early,F[,.(e=sum(by100-both-only_title)),cue][order(-cue),e])
stopifnot(sum(V$articles)==294479,sum(V$late)==51755,sum(V$silent)==274397,
          all(V[,articles==headline+early+late+absent]),round(V[cue==TRUE,share_late],2)==9.97)
cat("PASS  First mentions, both midpoint calculations, topic exclusions and editorial counts.\n")
cat("Scope is aggregate consistency. Raw record and batch validation require authorised inputs.\n")
