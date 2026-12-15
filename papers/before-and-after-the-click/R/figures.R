invisible(Sys.setlocale("LC_CTYPE","English_United States.utf8"))
suppressPackageStartupMessages({library(ggplot2);library(data.table)})
dir.create("figures",showWarnings=FALSE)
dir.create("tex",showWarnings=FALSE)
audit=fread("figure-audit.csv")
ver=yaml::read_yaml("version.yml")$version
caps=list()
ink="#182B38"; blue="#155876"; rust="#9C3E21"
# Standalone adapter of the study's fig_save. The article typesets the
# caption outside the vector panel. The separate reading copies include it.
fig_save=function(id,frame,en,hr,draw,h){
 stopifnot(length(en)==2L,length(hr)==2L,nrow(frame)>0,nzchar(ver),
           audit[fig_id==id,.N]==1L,audit[fig_id==id,verdict]=="can_measure",
           !audit[fig_id==id,is_trend])
 frame[,version:=ver]
 path=file.path("tables",paste0(id,".csv"))
 fwrite(frame,path,eol="\n")
 data=fread(path,encoding="UTF-8")
 stopifnot(isTRUE(all.equal(frame,data,tolerance=1e-10,check.attributes=FALSE)))
 caps[[id]]<<-data.table(id=id,version=ver,en=paste(en,collapse=" "),hr=paste(hr,collapse=" "))
 for(l in c("en","hr")){
  tr=function(a,b)if(l=="en")a else b
  d=copy(data)
  fmt=function(x,sign=FALSE){
   z=sprintf(if(sign)"%+.2f" else "%.2f",x)
   if(l=="hr")z=chartr(".",",",z)
   sub("^-","−",z)
  }
  g=draw(d,tr,fmt)+theme_minimal(base_size=10,base_family="Arial")+
   theme(axis.title=element_blank(),axis.text.y=element_text(size=10,colour=ink,hjust=1),
         axis.text.x=element_text(size=8.5,colour="#344c60"),panel.grid.minor=element_blank(),
         panel.grid.major.y=element_blank(),panel.grid.major.x=element_line(colour="#DBE1E3",linewidth=.3),
         plot.title=element_text(size=10,face="bold",colour=ink,margin=margin(b=7)),plot.title.position="plot",
         plot.caption.position="plot",plot.caption=element_text(size=7.6,colour="#425865",hjust=0,lineheight=1.15),
         plot.margin=margin(3,5,3,3))
  stamp=paste0(id,"    /    ",ver,"    /    ",tr("Table","Tablica")," ",id,".csv")
  base=file.path("figures",paste0(id,"-",l))
  cap=tr(en,hr)
  ggsave(paste0(base,".pdf"),g+labs(caption=stamp),device=cairo_pdf,width=6.38,height=h,bg="white")
  ggsave(paste0(base,".png"),g+labs(caption=paste(c(strwrap(paste(cap,collapse=" "),width=102),stamp),collapse="\n")),width=6.38,height=h+.85,dpi=240,bg="white")
  if(l=="en")writeLines(paste0("\\caption{",paste(cap,collapse=" "),"}"),file.path("tex",paste0(id,".tex")),useBytes=TRUE)
 }
}
p=fread("tables/primary.csv")[spec=="primary"]
ids=c("headline",paste0("either",c(25,50,100,150,200)))
f=p[match(ids,outcome),.(outcome,cells,kept_cue,kept_other,cue_pct,other_pct,gap)]
f[,en:=c("Headline only",paste("Headline +",c(25,50,100,150,200),"words"))]
f[,hr:=c("Samo naslov",paste("Naslov i",c(25,50,100,150,200),"riječi"))]
fig_save("F01.1",f,
 c("Bars show differences in shares for 78,211 articles with a body amount, using each of the 522 cells' total article count as its weight for both headline types.",
   "Articles with a cue mentioned an amount less often in the headline alone and more often at every cutoff that included the opening text."),
 c("Stupci prikazuju razlike u udjelima za 78 211 članaka s iznosom u tekstu, pri čemu je svaka od 522 skupine za obje vrste naslova dobila ponder razmjeran ukupnom broju članaka u skupini.",
   "U člancima s najavom iznos se rjeđe spominjao u samom naslovu, a češće kad smo naslovu pridružili bilo koji od promatranih dijelova teksta."),
 function(d,tr,fmt){
  d[,label:=factor(tr(en,hr),levels=rev(tr(en,hr)))]
  d[,v:=fmt(gap,TRUE)]
  ggplot(d,aes(gap,label))+geom_col(aes(fill=ifelse(gap<0,rust,blue)),width=.59)+scale_fill_identity()+
   geom_vline(xintercept=0,linewidth=.37,colour=ink)+
   geom_text(aes(x=gap+ifelse(gap>0,.32,-.32),label=v,hjust=ifelse(gap>0,0,1)),colour=ink,size=3.25,family="Arial")+
   scale_x_continuous(limits=c(-9,11.3),breaks=c(-8,-4,0,4,8),expand=c(0,0))+
   labs(title=tr("With cue minus without cue, percentage points","S najavom minus bez najave, u postotnim bodovima"))
 },2.27)
m=fread("tables/forms-common.csv")
m=m[match(c("exact","evo","other","none"),form)]
m[,en:=c("Evo koliko","Other evo","Other cue","No cue")]
m[,hr:=c("Evo koliko","Ostali naslovi s riječju „evo”","Ostale najave","Bez najave")]
fig_save("F01.2",m,
 c("Each pair of markers shows standardised shares for one of four headline types across 109 cells covering 36,030 articles with an amount in the body.",
   "Articles with “evo koliko” ranked lowest for mentions in the headline alone and highest when the first 100 words were included."),
 c("Svaki par oznaka prikazuje standardizirane udjele za jednu od četiriju vrsta naslova u 109 skupina koje obuhvaćaju ukupno 36 030 članaka s iznosom u tekstu.",
   "U člancima s izrazom „evo koliko” iznos se najrjeđe spominjao u samom naslovu, a najčešće kad smo uključili i prvih 100 riječi teksta."),
 function(d,tr,fmt){
  d[,label:=factor(tr(en,hr),levels=rev(tr(en,hr)))]
  ggplot(d,aes(y=label))+
   geom_segment(aes(x=headline,xend=either100,yend=label),colour="#94A4AE",linewidth=.55)+
   geom_point(aes(x=headline),shape=15,size=2.9,colour=rust)+geom_point(aes(x=either100),size=2.8,colour=blue)+
   geom_text(aes(x=headline+1.6,label=fmt(headline)),vjust=-.72,hjust=0,size=3.05,colour=rust,family="Arial")+
   geom_text(aes(x=either100-1.6,label=fmt(either100)),vjust=-.72,hjust=1,size=3.05,colour=blue,family="Arial")+
   scale_x_continuous(limits=c(0,70),breaks=seq(0,70,10),expand=c(.01,0))+
   scale_y_discrete(expand=expansion(add=c(.38,.82)))+
   labs(title=tr("Headline (%)                                        Headline or first 100 words (%)",
                 "Naslov (%)                                              Naslov ili prvih 100 riječi (%)"))
 },2.04)
a=fread("tables/first-mention.csv",na.strings="NA")
a=a[sample=="body"&topic!="all"&window==100,.(topic,N,cells,cue,headline,opening,later)]
a=a[order(match(topic,c("work","pensions","taxes")),-cue)]
a[,y:=c(8,7,5,4,2,1)]
a[,en:=rep(c("Work","Pensions","Taxes and benefits"),each=2)]
a[,hr:=rep(c("Rad","Mirovine","Porezi i naknade"),each=2)]
fig_save("F01.3",a,
 c("The bars show the first mention of an amount in 78,211 articles with a body amount, using the same weights for both headline types within each topic.",
   "Counting the headline and first 100 words, the gap between articles with and without a cue was largest for work and smallest for taxes and benefits."),
 c("Stupci pokazuju gdje se prvi put spominje novčani iznos u 78 211 članaka koji ga navode u tekstu, uz iste pondere za obje vrste naslova unutar svake teme.",
   "Kad se računaju naslov i prvih 100 riječi teksta, razlika između članaka s najavom i bez nje najveća je u vijestima o radu, a najmanja u vijestima o porezima i naknadama."),
 function(d,tr,fmt){
   lab=function(x)chartr(".",tr(".",","),sprintf("%.1f",x))
   d[,total:=headline+opening]
   d[,status:=ifelse(cue,tr("With cue","S najavom"),tr("No cue","Bez najave"))]
   d[,topiclab:=tr(en,hr)]
   top=data.table(x=c(6.5,34,78),txt=tr(c("Headline","Words 1–100","After word 100"),
                                            c("Naslov","Prvih 100 riječi","Nakon 100. riječi")))
   ggplot(d,aes(y=y))+
    geom_rect(aes(xmin=0,xmax=headline,ymin=y-.407,ymax=y+.407),fill=rust)+
    geom_rect(aes(xmin=headline,xmax=total,ymin=y-.407,ymax=y+.407),fill=blue)+
    geom_rect(aes(xmin=total,xmax=100,ymin=y-.407,ymax=y+.407),fill="#D9E3E8")+
    geom_text(aes(x=headline/2,label=lab(headline)),size=3.15,family="Arial",colour="white")+
    geom_text(aes(x=headline+opening/2,label=lab(opening)),size=3.15,family="Arial",colour="white")+
    geom_text(aes(x=(total+100)/2,label=lab(later)),size=3.15,family="Arial",colour=ink)+
    geom_text(aes(x=-2,label=status),hjust=1,family="Arial",size=3.1,colour=ink)+
    geom_text(data=d[cue==TRUE],aes(x=-35,y=y+.80,label=topiclab),hjust=0,fontface="bold",family="Arial",size=3.3,colour=ink)+
    geom_text(data=top,aes(x=x,y=9.30,label=txt),family="Arial",fontface="bold",size=3.15,
              colour=c(rust,blue,ink))+
    scale_y_continuous(breaks=NULL,limits=c(.45,9.92),expand=c(0,0))+
    scale_x_continuous(breaks=NULL,limits=c(-35,100),expand=c(0,0))+
    labs(title=tr("First mention of an amount (% of articles)","Prvi spomen iznosa (udio članaka u %)"))
 },3.24)
fwrite(rbindlist(caps),"figures/captions.csv",eol="\n")
