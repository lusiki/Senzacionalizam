# Both paths calculate the plot data. Only --figures creates images.
if (draw) suppressPackageStartupMessages(library(ggplot2))
read=function(x)fread(paste0("tables/",x,".csv"),encoding="UTF-8")
audit=fread("validation/figure-audit.csv")
ver=yaml::read_yaml("validation/version.yml")$version
diary=fread("validation/diary.csv",encoding="UTF-8")
ink="#142D32";green="#00685F";red="#A33823"
stopifnot(nzchar(ver),all(audit$verdict=="can_measure"|nzchar(audit$fallback)))
rec=list()
fig_save=function(id,d,hr,en,caphr,capen,trend=FALSE,unit="%"){
 stopifnot(id%in%audit$fig_id,length(caphr)==2,length(capen)==2,nrow(d)>0,all(is.finite(d$value)))
 d[,version:=ver]
 expected=read(id)
 if ("date" %in% names(expected)) expected[,date:=as.Date(date)]
 check(paste(id, "source values"), identical(names(d), names(expected)) && isTRUE(all.equal(
   as.data.frame(d), as.data.frame(expected), check.attributes=FALSE, tolerance=1e-10
 )))
 rec[[id]]<<-data.table(fig=id,version=ver,hr=paste(caphr,collapse=" "),en=paste(capen,collapse=" "))
 if(!draw) return(invisible(NULL))
 for(l in c("hr","en")){
  tr=function(a,b)if(l=="hr")a else b
  cap=tr(caphr,capen)
  lab=function(x)formatC(x,digits=if(unit=="words")1 else 2,format="f",decimal.mark=tr(",","."))
  if(trend){
   marks=diary[applies=="web"]$date
   stopifnot(length(marks)>0)
   g=ggplot(d,aes(date,value))+geom_vline(xintercept=as.Date(marks),colour="#B1A89D",linewidth=.45)+
    geom_line(linewidth=1.1,colour=green)+geom_point(size=1.4,colour=green)+
    scale_x_date(breaks=as.Date(paste0(2022:2026,"-01-01")),date_labels="%Y",expand=expansion(mult=c(.02,.02)))+
    scale_y_continuous(limits=c(0,ceiling(max(d$value))),labels=function(x)paste0(x,"%"))
  }else{
   txt=d[[l]]
   g=ggplot(d,aes(x=value,y=factor(.data[[l]],levels=rev(txt))))+
    geom_col(width=.54,fill=green)+
    geom_text(aes(label=paste0(lab(value),if(unit=="%")"%" else "")),hjust=-.13,family="sans",size=4.4,colour=ink)+
    scale_x_continuous(limits=c(0,max(d$value)*1.24),expand=c(0,0))
  }
  g=g+labs(title=tr(hr,en),x=NULL,y=NULL,
   caption=paste0(paste(cap,collapse="\n"),"\n",id,"   /   ",ver,"   /   ",tr("Tablica","Table"),"   ",id,".csv"))+
   theme_minimal(base_size=14,base_family="sans")+
   theme(panel.grid.minor=element_blank(),panel.grid.major=if(trend)element_line(colour="#E0E7E4") else element_blank(),
    axis.text.x=if(trend)element_text(size=12,colour=ink) else element_blank(),axis.text.y=element_text(size=13,colour=ink),
    plot.title=element_text(size=18,face="bold",colour=ink,margin=margin(b=12)),
    plot.caption=element_text(hjust=0,lineheight=1.2,size=11.5,colour="#385450",margin=margin(t=13)),
    plot.margin=margin(16,25,14,18),plot.title.position="plot",plot.caption.position="plot")
  path=file.path(out,paste0(id,"-",l))
  ggsave(paste0(path,".png"),g,width=9,height=if(nrow(d)<5)4.2 else 5.2,dpi=205,bg="white")
  ggsave(paste0(path,".svg"),g,width=9,height=if(nrow(d)<5)4.2 else 5.2,bg="white")
 }
}
m=read("monthly")
fig_save("F01.1",m[,.(date=as.Date(paste0(mo,"-01")),articles,cues,value=cue_pct)],
 "Koliko često naslov upućuje na nastavak?","How often does the headline point ahead?",
 c("Crta pokazuje mjesečni udio naslova s barem jednim od odabranih izraza.","Udio je u nepotpunom studenome 2026. viši nego na početku razdoblja."),
 c("The line shows the monthly share of headlines with a forward-reference cue.","The partial final month of November 2026 finished above the starting level."),TRUE)
a=read("annual")
sel=c("numbers","bang","cues","question","extreme","affect","conflict","urgent")
f=data.table(hr=c("Brojka","Uskličnik","Upućivanje na nastavak","Upitnik","Krajnost","Emocionalna riječ","Sukob","Hitnost"),en=c("Digit","Exclamation mark","Forward reference","Question mark","Extreme expression","Affect word","Conflict","Urgency"),n=colSums(a[,..sel]),articles=sum(a$articles))
fig_save("F01.2",f[,value:=100*n/articles],"Što se vidi već u naslovu","Features visible in the headline",
 c("Stupci pokazuju udjele naslova s pojedinim obilježjem.","Upućivanje na nastavak i upitnik pojavljuju se gotovo jednako često."),
 c("Bars show the share of headlines containing each feature.","Forward references and question marks were almost equally common."))
s=read("similarity");b=s[threshold=="0.9"]
z=data.table(hr=c("Različite riječi","Brojka","Upućivanje na nastavak","Upitnik","Emocionalna riječ","Hitnost"),en=c("Wording","Digit","Forward reference","Question mark","Affect word","Urgency"),n=unlist(b[,.(wording_stories,number_stories,cue_stories,question_stories,affect_stories,urgent_stories)]),stories=b$stories)
fig_save("F02.1",z[,value:=100*n/stories],"Sličan tekst, što se mijenja u naslovu?","Similar articles, different headlines",
 c("Svaki skup s barem jednom razlikom u obilježju broji se jedanput.","Razlike u riječima bile su češće od razlika u uporabi emocionalno obojenih riječi."),
 c("Each group counts once if its headlines differ on the indicated feature.","Differences in wording far outnumbered changes in the affect marker."))
s[,hr:=c("Prag od 85%","Prag od 90%","Prag od 95%","Jednak tekst")]
s[,en:=c("85% threshold","90% threshold","95% threshold","Identical body")]
fig_save("F02.2",s[,.(hr,en,stories,cue_stories,value=100*cue_stories/stories)],"Što ostaje uz stroži kriterij?","What survives a stricter match?",
 c("Udio skupova u kojima se naslovi razlikuju po upućivanju na nastavak ovisi o pragu.","Razlika je najrjeđa kad se pročišćeni tekstovi potpuno podudaraju."),
 c("Bars show the share of groups differing on forward reference at each match rule.","The smallest share occurred with identical normalised bodies."))
u=read("topics")[match(c("recall","weather","pensions","health","entertainment","politics","traffic"),topic)]
u[,hr:=c("Povlačenje proizvoda","Vrijeme","Mirovine","Zdravlje","Zabava","Politika","Promet")]
u[,en:=c("Recall","Weather","Pensions","Health","Entertainment","Politics","Traffic")]
fig_save("F03.1",u[,.(hr,en,articles,cues,value=cue_pct)],"O kojoj je temi riječ?","Where do forward references appear?",
 c("Stupci prikazuju udio naslova koji upućuju na nastavak po računalno određenoj temi.","Udio je među prikazanim skupinama najveći kod povlačenja proizvoda."),
 c("Bars show cue prevalence in selected keyword screens.","The recall screen had the highest share among these groups."))
v=read("details")[match(c("pensions","recall","traffic","weather"),topic)]
v[,hr:=c("Mirovine · iznos","Povlačenje · vrsta proizvoda","Promet · mjesto","Vrijeme · mjesto")]
v[,en:=c("Pensions · amount","Recall · product category","Traffic · place","Weather · place")]
fig_save("F03.2",v[,.(hr,en,body_only,value=median_word)],"Na kojoj se riječi pojavljuje podatak?","How far into the article is the first match?",
 c("Prikazan je medijan položaja prve riječi tražene vrste kad je u naslovu nema.","Izraz za iznos kod mirovina javlja se kasnije od naziva mjesta kod vremena."),
 c("Bars show median first word position when the title lacks a term of that kind.","The pension amount marker came later than the weather location marker."),unit="words")
o=read("scope")[match(c("national","entertainment","regional","specialist"),scope)]
o[,hr:=c("Nacionalni","Zabavni","Regionalni i lokalni","Specijalizirani")]
o[,en:=c("National","Entertainment","Regional and local","Specialist")]
fig_save("F04.1",o[,.(hr,en,articles,cues,value=cue_pct)],"Razlike među skupinama portala","Differences across publisher groups",
 c("Svaki članak jednako pridonosi udjelu naslova koji upućuju na nastavak.","Najveći je udio zabilježen na nacionalnim portalima."),
 c("Each article contributes equally to its group’s forward-reference rate.","National outlets had the highest observed share."))
w=rbindlist(lapply(c("response","any-response"),function(n)read(n)[yr=="all"&sample=="linked"&flag=="cue"&time_block==FALSE&outcome=="shares"]))
j=data.table(hr=c("Početak · s izrazom","Početak · bez izraza","Prvih 350 znakova · s izrazom","Prvih 350 znakova · bez izraza"),en=c("Opening · cue","Opening · no cue","First 350 characters · cue","First 350 characters · no cue"),value=as.vector(rbind(w$flagged,w$comparison)),n=as.vector(rbind(w$yes,w$no)))
fig_save("F04.2",j,"Dijeljenja na Facebooku po objavi","Facebook shares per post",
 c("Prosjeci uzimaju u obzir stranicu, mjesec i temu, uz dva načina povezivanja.","Skupina s izrazom ima više dijeljenja samo uz podudaranje na početku."),
 c("Means account for page, month and topic under two linkage rules.","The cue group had more shares only under the opening rule."),unit="count")
source(file.path(root,"R/23_chart.R"),encoding="UTF-8")
published=fread("figures/captions.csv",encoding="UTF-8")
check("Figure captions and versions",identical(as.data.frame(rbindlist(rec)),as.data.frame(published)))
