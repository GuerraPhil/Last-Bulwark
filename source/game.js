// ====== 布局常量（逻辑分辨率 1170×540 ≈ 19.5:9 手机横屏，美术按 0.75 逻辑像素绘制）======
const W=1170,H=540,HUD_H=30,FIELD_T=30,FIELD_B=486,BAR_T=488,FENCE_X=138,WALL_W=20,SPAWN_X=172,MAX_LV=10,LANE=91;
const AR=(W-FENCE_X)/(960-FENCE_X),GX=[8,68],CS=54,ROWS=6,COLS=2,K=0.9,KT=0.75,SC=K/0.75,Z=1;
const laneY=i=>FIELD_T+45+i*LANE, rowY=r=>FIELD_T+38+r*76, CY=r=>rowY(r)-27;
let ctx=null; // 屏幕绘图上下文，由平台层每帧设置（NanoVG 适配）
let S=1,OX=0,OY=0; // 逻辑→屏幕缩放与偏移，由平台层设置
/** @type {(a:number,b:number)=>number} */
const hyp=(a,b)=>Math.sqrt(a*a+b*b);
/** @type {(a:number,b:number)=>number} */
const rand=(a,b)=>a+Math.random()*(b-a);
/** @type {(v:number,a:number,b:number)=>number} */
const clamp=(v,a,b)=>v<a?a:v>b?b:v;
const FONT='"ZCOOL QingKe HuangYou","PingFang SC","Microsoft YaHei",sans-serif';
const D2R=Math.PI/180;

// ====== 存档 ======
const KEY='last-bulwark-v1';
const DEF=()=>({diff:'normal',seeds:0,tal:{},buffs:{},tp:0,gtal:{},endBest:{},maxL:1,camp:null,st:{},ach:{},achC:{},seen:{},opt:{shake:true,fast:false,sfx:true,bgm:true},battle:null,sign:{n:0,c:0,last:''},nightN:0,chipAd:{n:0,t:-1}});
let SAVE=DEF();
try{const s=PF_storeGet(KEY); if(s){const o=JSON.parse(s);SAVE=Object.assign(DEF(),o);SAVE.opt=Object.assign(DEF().opt,o.opt||{});SAVE.st=o.st||{};SAVE.ach=o.ach||{};SAVE.achC=o.achC||Object.assign({},SAVE.ach);SAVE.seen=o.seen||{};SAVE.sign=Object.assign({n:0,last:''},o.sign||{});if(SAVE.sign.c===undefined)SAVE.sign.c=SAVE.sign.n%7;if(SAVE.tal&&SAVE.tal.mix){const r=SAVE.tal.mix;SAVE.seeds=(SAVE.seeds||0)+7*r*(r+1)/2;SAVE.tal.mix=0;}}}catch(e){}
const persist=()=>{PF_storeSet(KEY,JSON.stringify(SAVE));};
let TUTP=false;
const T=id=>(id==='pumpkin'&&TUTP)?1:(SAVE.tal[id]||0);
let ENDLESS=false,EBUF={};
const B=id=>ENDLESS?(EBUF[id]||0):((SAVE.buffs&&SAVE.buffs[id])||0);
// ====== 音频：音效节流（同名间隔 + 每 0.1 秒最多 8 个）与背景音乐切换 ======
const SFXT={};let SFXW=0,SFXC=0;
function sfx(n,v=1,gap=.06){if(SAVE.opt.sfx===false)return;const t=PF_now()/1000;if(t-SFXW>.1){SFXW=t;SFXC=0;}if(SFXC>=8)return;const l=SFXT[n];if(l!==undefined&&t-l<gap)return;SFXT[n]=t;SFXC++;PF_sfx(n,v*.85);}
let BGMCUR='';
function bgmTick(){let w='';if(SAVE.opt.bgm!==false){if(G&&(state==='play'||state==='paused'||state==='buffing'||state==='adpause')&&!G.over)w=G.enemies.some(e=>e.boss&&!e.dead)?'bgm_boss':'bgm_battle';else w='bgm_menu';}if(w!==BGMCUR){BGMCUR=w;PF_bgm(w,.5);}}
// ====== 全局天赋（天赋点：每次通关获得，难度越高越多；不受重新开始/新游戏影响；每级幅度很小）======
const TP_REW={easy:1,normal:2,hard:3,hell:5};
const GTAL=[
  {id:'g_chick',name:'拾荒者训练',desc:'拾荒者生命和攻击 +1%',max:50},
  {id:'g_goose',name:'盾兵训练',desc:'防暴盾兵生命和攻击 +1%',max:50},
  {id:'g_rabbit',name:'枪手训练',desc:'步枪手生命和攻击 +1%',max:50},
  {id:'g_cow',name:'战车改装',desc:'改装战车生命和攻击 +1%',max:50},
  {id:'g_gun',name:'机枪塔校准',desc:'机枪塔伤害 +1.5%',max:50},
  {id:'g_flame',name:'火焰塔增压',desc:'火焰塔伤害 +1.5%',max:50},
  {id:'g_tesla',name:'电塔扩容',desc:'电塔伤害 +1.5%',max:50},
  {id:'g_missile',name:'导弹塔制导',desc:'导弹塔伤害 +1.5%',max:50},
  {id:'g_prod',name:'征兵效率',desc:'所有营房出兵速度 +1%',max:50},
  {id:'g_skill',name:'技能威力',desc:'三级兵技能、迫击炮、震爆弹、空袭伤害 +2%',max:50},
  {id:'g_fence',name:'壁垒加固',desc:'壁垒耐久上限 +1.5%',max:50},
  {id:'g_gold',name:'物资储备',desc:'每夜开局金币 +3',max:50},
];
const GT=id=>(SAVE.gtal&&SAVE.gtal[id])||0;
// 天赋升级费用逐级递增：每 5 级多 1 点（1~5 级 1 点、6~10 级 2 点……46~50 级 10 点）
const gtCost=r=>1+Math.floor(r/5);
// 通关天赋点：每个难度首次通关给满额，之后重复通关只给一半（向下取整）
const tpClear=d=>{const full=TP_REW[d]||2;return SAVE.clr&&SAVE.clr[d]?Math.floor(full/2):full;};
const END_TP=15;
// 三级兵技能伤害：天赋「技能威力」×避难所「技能训练」
const SKP=()=>(1+.02*GT('g_skill'))*(1+.1*T('sktrain'));
// 迫击炮/震爆弹/地毯轰炸伤害：天赋「技能威力」×避难所「高爆装药」
const ABP=()=>(1+.02*GT('g_skill'))*(1+.1*T('hecharge'));


// ====== 像素工具 ======
function newC(w,h){return PF_newC(w,h);}
function outline(c,n=2,th=1){PF_outline(c,n,th);}
function tint(c,col){return PF_tint(c,col);}
const whiteOf=c=>tint(c,'#ffffff');
// 四肢 / 武器加粗深色描边：先以描边模式（每个色块向外扩 1 像素、统一深色）画一遍，再正常画一遍
// 只加粗内部轮廓：先不带描边画一遍得到剪影，再带描边画一遍，最后把剪影外的描边像素清掉，外轮廓保持原状
let OLM=0,OLSKIP=0,OLUSED=0;const OLC='#0c0a08';
function olw(fn){OLUSED=1;if(OLSKIP)return fn();OLM=1;fn();OLM=0;return fn();}
const OW=f=>(a,b,c,d,e,g,h)=>olw(()=>f(a,b,c,d,e,g,h));
function mk(w,h,ox,oy,fn,ol=true){
  const draw=(skip)=>{const c=newC(w,h),x=c.getContext('2d');
  const p=(col,X,Y,Wd=1,Ht=1)=>{if(Wd<=0||Ht<=0)return;if(OLM){x.fillStyle=OLC;x.fillRect(Math.round(X+ox)-1,Math.round(Y+oy)-1,Math.max(1,Math.round(Wd))+2,Math.max(1,Math.round(Ht))+2);return;}x.fillStyle=col;x.fillRect(Math.round(X+ox),Math.round(Y+oy),Math.max(1,Math.round(Wd)),Math.max(1,Math.round(Ht)));};
  OLSKIP=skip;fn(p,x);OLSKIP=0;return c;};
  OLUSED=0;let c=draw(1);
  if(OLUSED){const c2=draw(0);PF_maskBy(c2,c);PF_free(c);c=c2;}
  if(ol)outline(c); PF_tick(); return c;
}
// ====== 高清细化：EPX 平滑放大 + 色块倒角高光/暗边 + 细纹理（让放大的角色有更多像素细节）======
function epx(src){return PF_epx(src);}
function bevel(c){PF_bevel(c);return c;}
const HIC=new Map();
function hiOf(c,r){let m=HIC.get(c);if(!m){m={};HIC.set(c,m);}if(m[r])return m[r];
  let o=c;for(let k=1;k<r;k*=2)o=epx(o);bevel(o);o.r=(c.r||1)*r;m[r]=o;return o;}
const ln=(p,col,x0,y0,x1,y1,t=2)=>{const n=Math.ceil(Math.max(Math.abs(x1-x0),Math.abs(y1-y0)))||1;for(let i=0;i<=n;i++)p(col,x0+(x1-x0)*i/n-t/2,y0+(y1-y0)*i/n-t/2,t,t);};
const disc=(p,col,cx,cy,r)=>{for(let j=-r;j<=r;j++){const w=Math.round(Math.sqrt(Math.max(0,r*r-j*j)));p(col,cx-w,cy+j,w*2+1,1);}};
function leg(p,x,hip,off,lift,cP,cPs,cB,cBs){
  const foot=44-lift,kneeY=foot-3,span=Math.max(1,kneeY-hip);
  for(let y=hip;y<kneeY;y++){const xx=x+Math.round(off*(y-hip)/span);p(cP,xx,y,4,1);p(cPs,xx,y,1,1);}
  const fx=x+off;p(cB,fx-1,foot-3,7,3);p(cB,fx,foot-4,5,1);p(cBs,fx-1,foot-1,7,1);p(cBs,fx-1,foot-3,1,2);
}
function arm(p,sx,sy,deg,len,c,cs,ch){
  const a=deg*D2R,ex=sx+Math.cos(a)*len,ey=sy+Math.sin(a)*len;
  ln(p,c,sx,sy,ex,ey,3);ln(p,cs,sx+.5,sy+.5,ex+.5,ey+.5,1);p(ch,ex-1.5,ey-1.5,4,4);return{x:ex,y:ey};
}

// ====== 角色（更 Q 版：大头、短身、短腿；人类兵种分 3 级）======
function poly(p,col,pts){let y0=1e9,y1=-1e9;for(const q of pts){y0=Math.min(y0,q[1]);y1=Math.max(y1,q[1]);}
  for(let y=Math.floor(y0);y<=Math.ceil(y1);y++){const xs=[];
    for(let i=0;i<pts.length;i++){const [ax,ay]=pts[i],[bx,by]=pts[(i+1)%pts.length];if((ay<=y+.5&&by>y+.5)||(by<=y+.5&&ay>y+.5))xs.push(ax+(y+.5-ay)*(bx-ax)/(by-ay));}
    xs.sort((a,b)=>a-b);for(let k=0;k+1<xs.length;k+=2){const a=Math.round(xs[k]),b=Math.round(xs[k+1]);if(b>a)p(col,a,y,b-a,1);}}}
// 通用人形：头 15 高、身 11 高、腿 7 高
function hum(p,f,m,i,o){
  const L=m==='atk'?[-1,2,2,1][i]:0,cx=17+L,b=f.bob,sw=f.sw;
  const c={f,m,i,L,cx,b,sw,ty:26+b,th:11-b,hy:9+b,sh:28+b};
  if(o.pre)olw(()=>o.pre(c));
  olw(()=>leg(p,cx-3,37,f.fb-L,f.lb,o.lb[0],o.lb[1],o.lb[2],o.lb[3]));
  olw(()=>leg(p,cx+1,37,f.ff,f.lf,o.lf[0],o.lf[1],o.lf[2],o.lf[3]));
  o.body(c);o.head(c);if(o.post)olw(()=>o.post(c));
  if(m==='cheer'&&o.ca){const w=[0,-1,1,-1][i],hx=cx-10+w,hy=c.hy+[3,1,2,0][i];
    ln(p,'#14100c',cx-4,c.sh-1,hx+1,hy+3,5);ln(p,o.ca,cx-4,c.sh-1,hx+1,hy+3,3);
    p('#14100c',hx-2,hy-2,6,6);p(o.cs,hx-1,hy-1,4,4);p('#ffffff',hx-1,hy-1,1,1);}
}
const SWG=c=>c.m==='cheer'?[[-60,-95],[-72,-88],[-58,-100],[-50,-95]][c.i]:c.m==='atk'?[[-130,-165],[-15,10],[40,75],[65,-35]][c.i]:c.m==='walk'?[60+c.sw*18,-70+c.sw*12]:[68+c.b*4,-72+c.b*3];
const BKA=c=>c.m==='cheer'?[-105,-118,-100,-112][c.i]:c.m==='walk'?95-c.sw*28:c.m==='atk'?[120,60,40,70][c.i]:85+c.b*3;
const SHA=c=>c.m==='cheer'?[[-60,-95],[-72,-88],[-58,-100],[-50,-95]][c.i]:c.m==='atk'?[[-120,-160],[-20,5],[30,60],[60,100]][c.i]:c.m==='walk'?[100-c.sw*20,130-c.sw*15]:[95+c.b*3,125];
function torsoBase(p,c,C0,C1,C2){p(C1,c.cx-5,c.ty,11,c.th);p(C1,c.cx-6,c.ty+2,13,c.th-3);p(C0,c.cx-6,c.ty+2,2,c.th-3);p(C2,c.cx+4,c.ty+2,2,Math.max(1,c.th-5));}
function weap(p,h,deg,len,c0,c1,t=2){const a=deg*D2R,ca=Math.cos(a),sa=Math.sin(a);ln(p,c0,h.x-ca*2,h.y-sa*2,h.x+ca*len,h.y+sa*len,t);ln(p,c1,h.x-ca,h.y-sa,h.x+ca*(len-1),h.y+sa*(len-1),1);return{x:h.x+ca*len,y:h.y+sa*len,ca,sa,nx:-sa,ny:ca};}
const faceEye=(p,x,y)=>{p('#1c1410',x,y,2,3);p('#ffffff',x,y,1,1);};
// ---- 拾荒营 ----
function drScav1(p,f,m,i){// 参考图：银发、耳机天线、黑面罩、橙围巾、深灰夹克、大背包、橙色扳手
  const SK='#f0c6a4',SK2='#c8987a',H0='#7a7484',H1='#b6b0c0',H2='#d6d2de',H3='#f2f0f6',J0='#262a30',J1='#3a4048',J2='#525a64',OR='#e2992a',OR0='#a8681a',MK='#2c2c32';
  hum(p,f,m,i,{ca:J1,cs:SK,lb:['#2a2e36','#1e2128','#3a3028','#221a14'],lf:['#363b44','#2a2e36','#4a3e32','#2a2018'],
    pre:c=>{const cx=c.cx,ty=c.ty;arm(p,cx-2,c.sh,BKA(c),5,J0,J0,SK2);
      // 大背包 + 底部铺盖卷
      p('#3a3a3c',cx-13,ty-4,9,13);p('#4e4c4a',cx-12,ty-3,7,11);p('#5e5c58',cx-12,ty-3,7,1);p('#2e2e30',cx-9,ty-1,1,7);p('#6a6660',cx-11,ty+1,3,2);
      p('#5a3e28',cx-14,ty+8,10,4);p('#7a5638',cx-14,ty+8,10,1);p('#3e2a1a',cx-10,ty+8,1,4);},
    body:c=>{const cx=c.cx,ty=c.ty;torsoBase(p,c,J0,J1,J2);p(J0,cx+1,ty+3,1,c.th-4);p('#6a727c',cx+2,ty+5,3,3);p(J0,cx+2,ty+7,3,1);
      p(OR,cx-6,ty-1,13,3);p(OR0,cx-6,ty+1,13,1);p(OR,cx+2,ty+2,3,3);p(OR0,cx+2,ty+4,3,1);
      p('#1e2126',cx-5,35,11,1);p('#2e323a',cx-6,36,13,1);},
    head:c=>{const hy=c.hy,cx=c.cx;
      // 脸 + 面罩
      p(SK,cx-4,hy+4,11,10);p(SK,cx-3,hy+14,9,1);p(SK2,cx-4,hy+9,2,4);
      p(MK,cx-2,hy+11,9,4);p('#40404a',cx-1,hy+11,7,1);
      p('#1a1418',cx,hy+7,2,3);p('#1a1418',cx+5,hy+7,2,3);p('#e8968c',cx+5,hy+10,2,1);p('#e8968c',cx-1,hy+10,1,1);
      // 蓬松银发：头顶、刘海、两侧翘发
      p(H1,cx-7,hy-2,15,1);p(H1,cx-8,hy-1,17,5);p(H1,cx-6,hy-3,12,1);p(H1,cx-4,hy-4,3,1);p(H1,cx+2,hy-4,3,1);
      p(H1,cx+9,hy,2,2);p(H1,cx+9,hy+3,2,2);p(H1,cx+8,hy+5,2,2);
      p(H1,cx-8,hy+4,4,8);p(H0,cx-8,hy+9,2,4);
      p(H1,cx-4,hy+4,12,1);p(H1,cx-3,hy+5,2,1);p(H1,cx+1,hy+5,1,1);p(H1,cx+3,hy+5,2,2);p(H1,cx+7,hy+5,1,2);
      p(H2,cx-5,hy-2,9,2);p(H3,cx-3,hy-2,3,1);p(H2,cx+3,hy+1,5,1);p(H2,cx+9,hy+3,1,1);p(H0,cx-6,hy+3,2,1);
      // 耳机 + 细天线
      p('#2a2628',cx-7,hy-3,9,2);p('#2a2628',cx-9,hy-1,2,5);
      p('#2a2a30',cx-10,hy+4,6,7);p('#44444c',cx-9,hy+5,4,5);p(OR,cx-8,hy+7,2,2);
      p('#2a2628',cx-11,hy-2,1,7);p('#3a3a42',cx-12,hy-4,2,2);},
    post:c=>{const sw=SWG(c),aF=c.m==='idle'?50+c.b*4:c.m==='walk'?45+c.sw*14:sw[0],wA=c.m==='idle'?-38+c.b*3:c.m==='walk'?-42+c.sw*8:sw[1],h=arm(p,c.cx+2,c.sh,aF,5,J1,J2,SK);p(OR,c.cx+1,c.sh+1,3,2);
      const w=weap(p,h,wA,13,'#4a4e56','#7a808a',2);
      // 开口扳手头：底座 + 两根叉齿
      p('#c8862a',w.x-2,w.y-2,4,4);p('#ecb262',w.x-2,w.y-2,2,1);
      for(let k=1;k<=4;k++)for(const sd of [-1,1])p(k===4?OR0:'#c8862a',w.x+w.ca*k+w.nx*sd*2-1,w.y+w.sa*k+w.ny*sd*2-1,2,2);p(SK,h.x-1.5,h.y-1.5,3,3);}});}
function drScav2(p,f,m,i){// 参考图1：宽大焊接方盔+右前橙色观察窗+顶管、棕色厚围脖、橄榄夹克+橙色胸甲、左侧浅灰圆护肩、背后橙棕背架+两侧竖立铁板、横握钉头狼牙棒
  const M0='#2c3036',M1='#4e545c',M2='#6e767e',M3='#949ca4',OL0='#3a3e26',OL1='#565c38',OL2='#727a4c',OR='#e2902a',OR0='#a8641a',OR2='#ffc060',BR='#6e4c2e',BR0='#4a321c',BR2='#8e6a44',PD='#a8a498',PD2='#cac6ba';
  hum(p,f,m,i,{ca:OL1,cs:'#4a3a2a',lb:['#363a28','#282a1e','#4a3a28','#2a1e14'],lf:['#44482e','#343824','#5a4632','#33251a'],
    pre:c=>{const cx=c.cx,ty=c.ty;
      // 背架 + 两块竖立铁板（左后、右后）
      p('#7a4e26',cx-12,ty-2,7,12);p('#a06a34',cx-11,ty-1,5,10);p('#7a4e26',cx-11,ty+4,5,1);
      p('#1c1a18',cx-15,ty-9,7,13);p('#6a5e50',cx-14,ty-8,5,11);p('#8e8070',cx-14,ty-8,5,1);p('#4a4036',cx-14,ty+2,5,1);p('#2a2420',cx-12,ty-5,1,1);p('#2a2420',cx-12,ty,1,1);
      
      arm(p,cx-2,c.sh,BKA(c),5,OL0,OL0,'#4a3a2a');},
    body:c=>{const cx=c.cx,ty=c.ty;p(OL1,cx-8,ty,17,c.th+1);p(OL1,cx-9,ty+2,19,c.th-3);p(OL0,cx-9,ty+2,2,c.th-3);p(OL2,cx+7,ty+2,2,c.th-4);
      p('#2a1c10',cx-5,ty+1,12,9);p(OR,cx-4,ty+2,10,7);p(OR0,cx-4,ty+7,10,1);p(OR2,cx-3,ty+2,3,1);p('#8a4e14',cx+1,ty+2,1,6);
      p(BR0,cx-8,ty+9,17,2);p('#c8a040',cx,ty+8,2,2);
      // 棕色厚围脖
      p(BR,cx-9,ty-1,19,3);p(BR2,cx-8,ty-1,13,1);p('#2a1c10',cx-9,ty+2,19,1);
      // 左侧浅灰圆护肩
      p('#5e5a50',cx-12,ty-2,8,8);p(PD,cx-11,ty-1,6,6);p(PD2,cx-11,ty-1,6,1);p(PD2,cx-11,ty-1,1,3);p('#7e7a70',cx-11,ty+4,6,1);p('#5e5a50',cx-9,ty+1,1,1);
      p('#2a2420',cx-6,35,13,1);},
    head:c=>{const hy=c.hy,cx=c.cx;
      // 宽大焊接方盔
      p(M1,cx-8,hy-2,17,16);p(M1,cx-7,hy-3,15,1);p(M2,cx-7,hy-3,15,1);p(M3,cx-5,hy-3,6,1);p(M2,cx-8,hy-2,1,4);p(M0,cx-8,hy+2,2,12);p(M2,cx-5,hy,1,8);
      p(M0,cx-8,hy+9,17,1);p(M0,cx-2,hy+11,11,1);p('#14161a',cx-8,hy+14,17,1);for(const rx of [cx-6,cx+7])p(M3,rx,hy+11,1,1);p(M3,cx-6,hy+3,1,1);p(M3,cx+7,hy-1,1,1);
      // 右前橙色观察窗
      p(M3,cx-1,hy+2,11,6);p('#c4cad0',cx-1,hy+2,11,1);p('#121418',cx,hy+3,9,4);p(OR,cx+1,hy+4,7,2);p(OR0,cx+1,hy+5,7,1);p(OR2,cx+1,hy+4,2,1);
      // 顶管
      },
    post:c=>{const sw=SWG(c),aF=c.m==='idle'?40+c.b*4:c.m==='walk'?40+c.sw*12:sw[0],wA=c.m==='idle'?-24+c.b*3:c.m==='walk'?-26+c.sw*8:sw[1],h=arm(p,c.cx+2,c.sh,aF,5,OL1,OL2,'#5a3a22');
      // 横握狼牙棒：木柄 + 粗大钉头
      const w=weap(p,h,wA,5,'#6a4220','#9a7046',3),ex=w.x+w.ca*6,ey=w.y+w.sa*6;
      ln(p,'#16181c',w.x,w.y,ex,ey,8);ln(p,'#3a3e44',w.x,w.y,ex,ey,6);ln(p,'#5a6068',w.x-w.nx*1.5,w.y-w.ny*1.5,ex-w.nx*1.5,ey-w.ny*1.5,1);
      for(const [k,sd,o] of [[1,-1,4],[3.5,-1,4],[6,-1,4],[2,1,4],[4.5,1,4]])p(PD2,w.x+w.ca*k+w.nx*sd*o-1,w.y+w.sa*k+w.ny*sd*o-1,2,2);
      p(PD2,ex+w.ca*3-1,ey+w.sa*3-1,2,2);p(PD2,ex+w.ca*2+w.nx*3-1,ey+w.sa*2+w.ny*3-1,2,2);p('#1c140c',h.x-2.5,h.y-2.5,5,5);p('#6a4628',h.x-1.5,h.y-1.5,3,3);}});}
// ---- 盾兵营 ----
function drShield1(p,f,m,i){// 参考图：灰头盔+青色护目镜、天线、棕发、红围巾、浅灰护甲+橙色肩饰、棕色背带包、大号灰色防暴盾
  const SK='#f2c6a4',SK2='#c8987a',HM0='#30343c',HM1='#565c66',HM2='#7c848e',V0='#1e5a66',V1='#4ad8e8',V2='#c0f8ff',HR='#5a3a26',
    A0='#4e535c',A1='#888d96',A2='#b8bcc4',OR='#e2992a',RD='#a83a26',RD0='#76261a',sp=m==='atk'?[-1,3,2,1][i]:0;
  hum(p,f,m,i,{ca:A1,cs:'#5a5e66',lb:['#363a42','#262a30','#3a3028','#221a14'],lf:['#444952','#33373e','#4a3e32','#2a2018'],
    pre:c=>{const cx=c.cx,ty=c.ty;
      // 背带包
      p('#4a3018',cx-11,ty-1,7,10);p('#7a5232',cx-10,ty,5,8);p('#9a6c40',cx-10,ty,5,1);p('#4a3018',cx-10,ty+4,5,1);
      const [aB,wA]=SHA(c),h=arm(p,cx-3,c.sh,aB,5,A0,A0,'#4a4e56');weap(p,h,wA,7,'#2a2e34','#5a606a',2);},
    body:c=>{const cx=c.cx,ty=c.ty;torsoBase(p,c,A0,A1,A2);p(A2,cx-3,ty+3,6,3);p(A1,cx-3,ty+6,6,1);p('#5a3e24',cx-6,ty+8,13,2);p('#c8a040',cx,ty+8,2,2);
      p(OR,cx-7,ty+1,3,2);p('#c47a1a',cx-7,ty+3,3,1);
      p(RD,cx-5,ty-1,11,3);p(RD0,cx-5,ty+1,11,1);p(RD,cx-4,ty+2,3,3);p(RD0,cx-4,ty+4,3,1);
      p('#2a2e34',cx-5,35,11,1);},
    head:c=>{const hy=c.hy,cx=c.cx;
      p(SK,cx-4,hy+5,11,9);p(SK,cx-3,hy+14,9,1);p(SK2,cx-4,hy+10,2,4);
      p(HR,cx-6,hy+5,4,6);p(HR,cx-3,hy+5,3,2);p(HR,cx+2,hy+5,2,1);p('#3e2618',cx-6,hy+9,2,2);
      p('#1a1418',cx+1,hy+9,2,2);p('#1a1418',cx+5,hy+9,2,2);
      // 红围巾拉高到鼻梁：半蒙面
      p(RD,cx-4,hy+11,11,5);p('#c4503a',cx-2,hy+11,7,1);p(RD0,cx-4,hy+14,11,1);p(RD0,cx-3,hy+12,1,2);
      // 头盔 + 护目镜
      const hg=hy+4;// 头盔压低
      p(HM1,cx-9,hg-3,18,8);p(HM1,cx-7,hg-5,14,2);p(HM1,cx-9,hg+5,4,5);p(HM0,cx-9,hg+8,4,2);p(HM2,cx-5,hg-5,8,2);p(HM2,cx-7,hg-3,2,2);p(HM0,cx-9,hg+2,2,3);
      p(HM0,cx-3,hg,13,5);p(V0,cx-2,hg+1,11,3);p(V1,cx-1,hg+1,9,2);p(V2,cx,hg+1,3,1);
      p('#2a2628',cx-9,hg-10,1,8);p('#3a3a42',cx-10,hg-11,2,2);},
    post:c=>{const cx=c.cx,b=c.b;ln(p,A1,cx+2,c.sh,cx+5+sp,c.sh+3,3);const sx=cx+6+sp,sy=21+b,sw=13,sh=23;
      // 大号防暴盾：圆角灰色面板 + 高光 + 铆钉 + 橙色警示条
      p('#20242a',sx,sy+1,sw,sh-2);p('#20242a',sx+1,sy,sw-2,sh);
      p('#7e848c',sx+1,sy+1,sw-2,sh-2);p('#a6acb4',sx+1,sy+1,2,sh-3);p('#5a6068',sx+sw-3,sy+2,2,sh-3);p('#c4c8ce',sx+2,sy+2,3,1);
      p(OR,sx+3,sy+13,7,2);p(OR,sx+2,sy+sh-5,8,2);p('#b06c18',sx+3,sy+14,7,1);
      for(const [rx,ry] of [[sx+6,sy+4],[sx+3,sy+9],[sx+8,sy+18]])p('#3e434a',rx,ry,1,1);}});}
function drShield2(p,f,m,i){// 参考图2：深蓝灰圆形全覆盔+顶部两道黄色斜纹+宽青色目镜、左侧耳麦黄灯、天线、厚重深色护甲、深色大盾（右上青灯、宽黄色斜纹）
  const A0='#161b22',A1='#28303a',A2='#3c4652',A3='#5a6672',YL='#e8b830',YL0='#a87e1a',CY='#46e0e8',CY2='#c0faff';
  const sp=m==='atk'?[-1,3,2,1][i]:0,late=m==='atk'&&(i===1||i===2);
  const baton=c=>{const [aB,wA]=SHA(c),h=arm(p,c.cx-3,c.sh,aB,5,A1,A1,'#d08a5a');weap(p,h,wA,9,'#1c2026','#454a52',2);p('#d08a5a',h.x-1.5,h.y-1.5,3,3);};
  hum(p,f,m,i,{ca:A1,cs:'#d08a5a',lb:['#262c34','#1a1e24','#1a1e24','#0a0b0c'],lf:['#343c46','#262c34','#262c34','#0c0d0e'],
    pre:c=>{if(!late)baton(c);},
    body:c=>{const cx=c.cx,ty=c.ty;p(A1,cx-9,ty-1,18,c.th+2);p(A0,cx-9,ty-1,2,c.th+2);p(A2,cx-4,ty,9,4);p(A3,cx-3,ty,6,1);p(A0,cx-4,ty+4,9,1);
      p(A2,cx-4,ty+6,8,3);p(A3,cx-4,ty+6,8,1);p(A2,cx-11,ty-1,7,7);p(A3,cx-11,ty-1,7,1);p(A0,cx-11,ty+3,7,1);p('#7a828c',cx-6,ty+7,3,2);
      p('#10141a',cx-7,35,14,2);},
    head:c=>{const hy=c.hy,cx=c.cx;
      // 圆形全覆盔
      p(A1,cx-8,hy-3,17,17);p(A1,cx-6,hy-5,13,2);p(A1,cx-9,hy,1,11);p(A1,cx+9,hy,1,10);p(A2,cx-5,hy-5,8,2);p(A3,cx-3,hy-5,4,1);p(A2,cx-7,hy-3,3,2);p(A0,cx-8,hy+4,2,10);
      // 顶部两道黄色斜纹
      for(const ox of [0,4]){p(YL,cx+ox,hy-4,2,1);p(YL,cx+ox+1,hy-3,2,1);p(YL,cx+ox+2,hy-2,2,1);p(YL0,cx+ox+3,hy-1,1,1);}
      // 宽青色目镜
      p('#9aaab8',cx-3,hy+2,14,7);p('#c8d4de',cx-2,hy+2,12,1);for(const [qx,qy] of [[cx-3,hy+2],[cx+10,hy+2],[cx-3,hy+8],[cx+10,hy+8]])p(A1,qx,qy,1,1);p('#0a0e12',cx-2,hy+3,12,5);p('#1e7a84',cx-1,hy+4,10,3);p(CY,cx,hy+4,8,2);p(CY2,cx+1,hy+4,3,1);
      p(A2,cx,hy+9,9,4);p(A0,cx,hy+12,9,1);p(A3,cx+1,hy+9,7,1);p(A0,cx-7,hy+14,15,1);
      // 左侧耳麦 + 天线
      disc(p,A0,cx-9,hy+6,5);disc(p,A2,cx-9,hy+6,4);disc(p,A1,cx-9,hy+6,2);p(YL,cx-10,hy+5,2,3);p(A3,cx-11,hy+3,3,1);p('#2a2628',cx-10,hy-10,1,12);p(A3,cx-11,hy-11,2,2);},
    post:c=>{const cx=c.cx,b=c.b;ln(p,A1,cx+2,c.sh,cx+5+sp,c.sh+3,3);const sx=cx+5+sp,sy=17+b,sw=14,sh=27;
      // 深色大盾：圆角、右上青灯、宽黄色斜纹
      p('#0a0e12',sx,sy+2,sw,sh-3);p('#0a0e12',sx+1,sy,sw-2,sh);p('#0a0e12',sx+2,sy-1,sw-4,1);
      p(A1,sx+1,sy+1,sw-2,sh-2);p(A2,sx+1,sy+1,2,sh-3);p(A0,sx+sw-3,sy+2,2,sh-4);p(A3,sx+3,sy+1,5,1);
      p('#0a0e12',sx+7,sy+3,6,3);p(CY,sx+8,sy+4,4,1);p(CY2,sx+8,sy+4,1,1);
      for(let k=0;k<10;k++)p(k<9?YL:YL0,sx+2+k,sy+sh-6-k,3,3);
      if(late)baton(c);}});}
// ---- 枪手营 ----
function drGun1(p,f,m,i){// 参考图：深棕蓬乱头发、坚毅眼神、黑面罩、深橄榄夹克、背负带青色屏幕的大背包+天线、带青色能量条的步枪
  const SK='#f0c4a0',SK2='#c8967a',HR0='#241a14',HR1='#45312a',HR2='#674a3a',MK='#2c2c32',J0='#23282a',J1='#363e40',J2='#505a5a',CY='#46e0e8',CY2='#c0faff',rc=m==='atk'?[-2,-1,-1,0][i]:0;
  hum(p,f,m,i,{ca:J1,cs:SK,lb:['#2e3036','#22242a','#3a3028','#221a14'],lf:['#3a3c44','#2c2e34','#4a3e32','#2a2018'],
    pre:c=>{const cx=c.cx,ty=c.ty;
      // 大背包 + 青色屏幕 + 天线
      p('#2e2012',cx-14,ty-6,10,17);p('#5a3e24',cx-13,ty-5,8,15);p('#7a5432',cx-13,ty-5,8,1);p('#4a3220',cx-13,ty+4,8,1);
      p('#14161a',cx-13,ty-2,5,5);p('#1e7a84',cx-12,ty-1,3,3);p(CY,cx-12,ty-1,2,2);p(CY2,cx-12,ty-1,1,1);
      p('#2a2628',cx-12,ty-18,1,12);p('#3a3a42',cx-13,ty-20,2,3);
      ln(p,J0,cx-2,c.sh,cx+5,c.sh+4,3);},
    body:c=>{const cx=c.cx,ty=c.ty;torsoBase(p,c,J0,J1,J2);ln(p,'#6a4a2a',cx-5,ty,cx+4,ty+8,2);p('#8a6a3a',cx-1,ty+4,2,2);
      p('#5a3e24',cx-6,ty+8,13,2);p('#2a2420',cx-5,35,11,1);},
    head:c=>{const hy=c.hy,cx=c.cx;
      p(SK,cx-4,hy+5,11,9);p(SK,cx-3,hy+14,9,1);p(SK2,cx-4,hy+10,2,4);
      p(MK,cx-3,hy+11,10,4);p('#40404a',cx-2,hy+11,8,1);
      p(HR0,cx,hy+7,3,1);p(HR0,cx+5,hy+7,3,1);p(HR0,cx+2,hy+8,1,1);p(HR0,cx+5,hy+8,1,1);
      p('#1a1418',cx+1,hy+8,2,2);p('#1a1418',cx+5,hy+8,2,2);p('#ec948a',cx-1,hy+10,1,1);
      // 蓬乱头发：一圈尖刺
      p(HR1,cx-8,hy-2,17,7);p(HR1,cx-7,hy-3,15,1);p(HR1,cx-9,hy+1,2,4);p(HR1,cx+9,hy,2,3);p(HR1,cx+9,hy+4,2,2);
      p(HR1,cx-7,hy-5,3,2);p(HR1,cx-3,hy-6,3,3);p(HR1,cx+2,hy-5,3,2);p(HR1,cx+6,hy-4,3,2);p(HR1,cx-10,hy-1,2,2);p(HR1,cx-9,hy-4,2,2);p(HR1,cx+9,hy-2,2,2);p(HR1,cx+10,hy+2,2,2);p(HR1,cx-11,hy+3,2,2);p(HR1,cx,hy-7,2,2);
      p(HR1,cx-8,hy+5,4,6);p(HR0,cx-8,hy+8,2,3);
      p(HR1,cx-4,hy+5,11,1);p(HR1,cx-3,hy+6,2,1);p(HR1,cx+2,hy+6,2,1);p(HR1,cx+6,hy+6,2,2);
      p(HR2,cx-5,hy-2,6,1);p(HR2,cx-2,hy-5,1,2);p(HR2,cx+3,hy-1,4,1);p(HR0,cx-6,hy+3,3,1);p(HR0,cx+4,hy+3,2,1);},
    post:c=>{const cx=c.cx,ry=29+c.b,gx=cx+rc;ln(p,J1,cx+2,c.sh,gx+8,ry,3);
      // 步枪：枪托、机匣、弹匣、枪管与青色能量条
      p('#2a2e34',gx+1,ry-1,5,3);p('#3a3e46',gx+5,ry-2,10,4);p('#565c66',gx+5,ry-2,10,1);p(CY,gx+7,ry-1,6,1);
      p('#2a2e34',gx+9,ry+2,3,4);p('#2a2e34',gx+15,ry-1,6,2);p('#4a5058',gx+15,ry-1,6,1);p(CY,gx+19,ry-1,2,2);p(CY2,gx+20,ry-1,1,1);
      p(SK,gx+7,ry,3,3);}});}
function drGun2(p,f,m,i){// 参考图3：橄榄军盔+深色箍带、大号绿色发光护目镜、三滤罐防毒面具、左侧耳罩、天线、深绿迷彩装、大背包、绿光长枪
  const OL0='#2e3424',OL1='#4c563a',OL2='#6a7450',D0='#1c2022',D1='#2e3436',D2='#464e50',GN='#5af09a',GN0='#1e8a4e',GN2='#d8ffe4',rc=m==='atk'?[-3,-2,-1,0][i]:0;
  hum(p,f,m,i,{ca:D1,cs:'#c48a6a',lb:['#283026','#1c221a','#22261e','#101210'],lf:['#36402e','#283024','#2c3226','#141612'],
    pre:c=>{const cx=c.cx,ty=c.ty;c.ry=29+c.b+(c.m==='walk'&&c.sw!==0?1:0);
      p('#14181a',cx-14,ty-6,10,17);p(D1,cx-13,ty-5,8,15);p(D2,cx-13,ty-5,8,1);p(OL1,cx-12,ty-2,5,4);p(OL0,cx-12,ty+3,6,2);p(D0,cx-13,ty+6,8,1);
      p('#2a2628',cx-11,ty-20,1,15);p(D2,cx-12,ty-21,2,2);
      ln(p,D0,cx-2,c.sh,cx+1+rc,c.ry+3,3);},
    body:c=>{const cx=c.cx,ty=c.ty;torsoBase(p,c,OL0,OL1,OL2);p(D1,cx-5,ty+1,4,3);p(D1,cx+1,ty+5,4,3);p(D0,cx+3,ty+1,2,2);p(D1,cx-4,ty+6,3,2);p('#7a5a3a',cx-2,ty+7,2,2);
      p(D2,cx-2,ty+3,3,3);p(D2,cx+2,ty+3,3,3);p('#5e6668',cx-2,ty+3,3,1);p('#5e6668',cx+2,ty+3,3,1);p('#2a2420',cx-5,35,11,2);},
    head:c=>{const hy=c.hy,cx=c.cx;
      // 防毒面具：圆润面罩 + 中央呼吸阀 + 两侧斜挂滤罐
      p(D1,cx-5,hy+8,14,6);p(D1,cx-4,hy+14,12,1);p(D0,cx-5,hy+8,2,6);p(D2,cx-3,hy+8,10,1);
      disc(p,'#101416',cx+4,hy+12,3);disc(p,'#5a6266',cx+4,hy+12,2);p('#2a3034',cx+3,hy+12,3,1);p('#2a3034',cx+4,hy+11,1,3);
      for(const fx of [cx-2,cx+10]){disc(p,'#101416',fx,hy+13,3);disc(p,'#4e6656',fx,hy+13,2);p('#8aa294',fx-1,hy+12,1,1);}
      // 大圆军盔 + 深色箍带
      p(OL1,cx-9,hy-3,19,11);p(OL1,cx-7,hy-5,15,2);p(OL1,cx-5,hy-6,11,1);p(OL2,cx-5,hy-6,8,2);p(OL2,cx-8,hy-3,4,2);p(OL0,cx-9,hy,19,2);p(OL0,cx-9,hy-2,2,10);
      // 大号圆边护目镜
      p('#0a100c',cx-3,hy+2,14,8);p('#0a100c',cx-2,hy+1,12,1);p('#0a100c',cx-2,hy+10,12,1);
      p(GN0,cx-2,hy+3,12,6);p(GN0,cx-1,hy+2,10,1);p(GN0,cx-1,hy+9,10,1);p(GN,cx-1,hy+3,10,5);p(GN,cx,hy+8,8,1);p(GN2,cx,hy+3,4,1);p(GN2,cx,hy+4,1,2);p('#3ab878',cx+7,hy+6,3,2);
      // 大耳罩
      disc(p,D0,cx-9,hy+6,5);disc(p,D2,cx-9,hy+6,4);disc(p,D1,cx-9,hy+6,2);p('#6a7476',cx-11,hy+3,2,1);},
    post:c=>{const cx=c.cx,ry=c.ry,gx=cx+rc;
      p('#20262a',gx-4,ry-1,14,5);p('#3c444a',gx-4,ry-1,14,1);p(GN,gx-1,ry+1,9,1);p(GN2,gx,ry+1,2,1);p('#1a1e22',gx+2,ry+4,3,3);
      p('#20262a',gx+10,ry,9,3);p('#3c444a',gx+10,ry,9,1);p('#14181a',gx+18,ry-1,2,5);p(GN,gx+18,ry+1,1,1);p('#1a1e22',gx+1,ry-3,6,2);p(GN,gx+5,ry-3,1,1);
      ln(p,D1,cx+2,c.sh,gx+9,ry+2,3);p('#c48a6a',gx+8,ry+1,3,3);}});}
// ---- 战车库 ----
function wheel(p,cx,cy,r,ph){
  disc(p,'#15181c',cx,cy,r);disc(p,'#2a2e34',cx,cy,r-2);
  for(let k=0;k<8;k++){const a=(k*45+ph*22.5)*D2R;p('#3e444c',cx+Math.cos(a)*(r-.5)-.5,cy+Math.sin(a)*(r-.5)-.5,1,1);}
  for(let s=0;s<2;s++){const a=(ph*22.5+s*90)*D2R;ln(p,'#5a6068',cx-Math.cos(a)*(r-3),cy-Math.sin(a)*(r-3),cx+Math.cos(a)*(r-3),cy+Math.sin(a)*(r-3),1);}
  disc(p,'#e8c040',cx,cy,2);p('#fff0a0',cx-1,cy-1,1,1);
}
const carMove=(m,i)=>({dx:m==='atk'?[-2,6,5,1][i]:0,dy:m==='cheer'?[0,-1,-2,-1][i]:m==='idle'?[0,1,0,1][i]:m==='walk'?[0,0,1,0][i]:(m==='atk'?[0,1,1,0][i]:0),ph:m==='idle'?0:i});
// 越野大轮：粗胎纹 + 橙色轮毂
function wheelX(p,cx,cy,r,ph){disc(p,'#121418',cx,cy,r);disc(p,'#262a30',cx,cy,r-1);
  for(let k=0;k<10;k++){const a=(k*36+ph*18)*D2R;p('#121418',cx+Math.cos(a)*(r-.5)-1,cy+Math.sin(a)*(r-.5)-1,2,2);}
  disc(p,'#3a3e46',cx,cy,r-3);disc(p,'#d8822a',cx,cy,2);p('#2a2e34',cx,cy,1,1);p('#f2b060',cx-1,cy-2,2,1);
  const a=ph*45*D2R;p('#5a3010',cx+Math.cos(a)*2-.5,cy+Math.sin(a)*2-.5,1,1);}
function drCar1(p,f,m,i){// 参考图：锈橙色越野吉普、灰色防滚架、车顶射灯排、尾部天线、侧面橙色圆徽、大越野轮
  const {dx,dy,ph}=carMove(m,i),R0='#6a2a16',R1='#a44a26',R2='#c86a3a',R3='#e08a52',T0='#4a4e56',T1='#7a8088',T2='#a8aeb4',y=dy;
  // 尾部天线 + 后货箱
  p('#2a2628',dx+5,-3+y,1,16);p('#d8822a',dx+4,-5+y,3,3);
  p('#3a3e46',dx+4,12+y,8,7);p('#5a6068',dx+5,13+y,6,5);p('#7a8088',dx+5,13+y,6,1);p('#2a2e34',dx+7,13+y,1,5);
  // 车身：后斗 + 主体 + 引擎盖
  p(R1,dx+3,18+y,14,5);p(R2,dx+3,18+y,14,1);
  p(R1,dx+3,22+y,45,9);p(R2,dx+4,22+y,43,2);p(R3,dx+6,22+y,10,1);p(R0,dx+3,29+y,45,2);
  p(R1,dx+33,19+y,15,4);p(R2,dx+33,19+y,15,1);p(R3,dx+36,19+y,6,1);
  p('#7a3a1e',dx+20,26+y,3,2);p('#7a3a1e',dx+38,27+y,2,2);p('#7a3a1e',dx+8,27+y,2,1);
  disc(p,'#b8601e',dx+12,25+y,3);disc(p,'#e8a030',dx+12,25+y,2);p('#f8d070',dx+11,24+y,1,1);
  // 座椅
  p('#2e2018',dx+20,13+y,6,9);p('#4a3424',dx+21,14+y,4,7);p('#2e2018',dx+20,20+y,11,2);
  // 防滚架
  ln(p,T1,dx+15,9+y,dx+15,21+y,2);ln(p,T1,dx+26,9+y,dx+27,21+y,2);ln(p,T1,dx+34,9+y,dx+37,20+y,2);
  ln(p,T1,dx+15,9+y,dx+34,9+y,2);p(T2,dx+16,8+y,17,1);
  // 车顶射灯排
  p(T0,dx+17,5+y,18,3);p(T1,dx+18,5+y,16,1);
  for(const lx of [20,25,31]){disc(p,'#1a1e22',dx+lx,5+y,2);p('#cfe8ee',dx+lx-1,4+y,2,2);p('#ffffff',dx+lx-1,4+y,1,1);}
  // 车头：格栅、车灯、保险杠
  p('#262a30',dx+47,19+y,4,12);p(T0,dx+48,20+y,2,10);p('#f0a040',dx+48,21+y,3,3);p('#fff0b0',dx+49,21+y,1,1);
  p(T0,dx+46,29+y,7,3);p(T1,dx+46,29+y,7,1);p(T0,dx+19,31+y,15,2);p(T1,dx+19,31+y,15,1);
  wheelX(p,dx+12,35,8,ph);wheelX(p,dx+40,35,8,ph);
}
function drCar2(p,f,m,i){// 参考图4：卡其橄榄色坦克、大圆炮塔+蓝色观察窗、粗炮管+橙色炮箍、尾部天线、车体小徽标、车头灰色铲灯、黄黑斜纹履带裙板
  const {dx,dy,ph}=carMove(m,i),G0='#46482a',G1='#6e7042',G2='#8c8e58',G3='#acae76',T0='#16181c',T1='#2a2e34',T2='#4a5058',T3='#6a727c',YL='#e2a62a',rcl=m==='atk'?[0,3,2,0][i]:0,y=dy;
  // 尾部天线
  p('#2a2628',dx+8,-6+y,1,18);p(T3,dx+7,-8+y,3,3);
  // 大圆炮塔
  p(G1,dx+10,5+y,23,11);p(G1,dx+11,3+y,20,2);p(G1,dx+13,2+y,16,1);p(G1,dx+16,1+y,10,1);p(G1,dx+33,7+y,2,8);p(G2,dx+13,2+y,18,1);p(G3,dx+16,1+y,8,1);p(G2,dx+11,4+y,3,6);
  p(G0,dx+10,14+y,24,1);p('#1c1e12',dx+10,15+y,24,1);p(G0,dx+10,6+y,2,8);p('#1c1e12',dx+19,4+y,1,10);p(G2,dx+20,5+y,1,9);
  p('#1c1e12',dx+13,7+y,5,4);p(G2,dx+14,8+y,3,2);p('#101418',dx+21,5+y,7,4);p('#6a9ab0',dx+22,6+y,5,2);p('#e0f4fa',dx+22,6+y,2,1);
  p(T1,dx+7,7+y,5,7);p('#d8822a',dx+8,9+y,3,3);p(T2,dx+8,8+y,3,1);
  // 粗炮管 + 橙色炮箍（攻击后坐）
  const bx=dx+33-rcl;p(T1,bx-1,6+y,4,8);p('#d8822a',bx,7+y,2,6);p('#f2b060',bx,7+y,1,2);
  p(T2,bx+3,7+y,15,6);p(T3,bx+3,7+y,15,1);p(T1,bx+3,12+y,15,1);p(T0,bx+17,6+y,5,8);p(T2,bx+18,7+y,3,6);p(T0,bx+19,9+y,2,2);
  // 车体
  p(G1,dx+3,16+y,46,9);p(G2,dx+4,16+y,44,2);p(G3,dx+6,16+y,14,1);p(G0,dx+3,22+y,46,2);p('#1c1e12',dx+3,24+y,46,1);p(G1,dx+48,18+y,3,6);
  p('#1c1e12',dx+8,18+y,10,5);p(G2,dx+9,19+y,8,3);p('#c8a040',dx+12,19+y,2,2);p('#1c1e12',dx+24,18+y,1,4);p('#1c1e12',dx+36,18+y,1,4);for(const rx of [21,27,33,39])p(G3,dx+rx,20+y,1,1);
  // 车头灰色铲灯
  p(T1,dx+47,20+y,6,11);p('#9aa2aa',dx+48,21+y,4,9);p('#c8d0d6',dx+48,21+y,1,9);p(T2,dx+48,25+y,4,1);p('#fff0b0',dx+50,22+y,2,2);
  // 履带 + 负重轮 + 黄黑斜纹裙板
  disc(p,T0,dx+8,31+y,7);disc(p,T0,dx+42,31+y,7);p(T0,dx+8,24+y,34,14);p(T0,dx+11,38+y,28,1);disc(p,T1,dx+8,31+y,6);disc(p,T1,dx+42,31+y,6);p(T1,dx+8,25+y,34,12);p(T1,dx+11,37+y,28,1);
  for(let k=0;k<24;k++){const xx=dx+3+((k*2+ph)%44);p('#3a3e46',xx,25+y,1,1);if(xx>dx+10&&xx<dx+40)p('#3a3e46',xx,37+y,1,1);}
  for(const wx of [9,18,27,36,44]){disc(p,T0,dx+wx,32+y,4);disc(p,T2,dx+wx,32+y,3);disc(p,T3,dx+wx,32+y,1);}
  for(let k=0;k<4;k++){const xx=dx+12+k*5;for(let r=0;r<6;r++)p(k%2?'#c88a1a':YL,xx+5-r,27+y+r,3,1);}
}
// ---- 敌人 ----
function drZomb(p,f,m,i){// 参考图1：方头绿皮、头顶露脑、一只空洞黄白眼+一只红眼、尖牙、带血的白大褂+红色胸牌、深色裤子、双臂前伸
  const S0='#34482c',S1='#5a7a46',S2='#7a9a5e',S3='#a0bc84',CT0='#8a7e74',CT1='#c4b8aa',CT2='#e2d8cc',BL='#8a2a22',BL2='#b04a3a',BR='#c46a6a',BR0='#8a3a3a';
  const ang=c=>c.m==='atk'?[[-55,-70],[15,5],[40,35],[20,15]][c.i]:c.m==='walk'?[8+c.sw*10,2-c.sw*10]:[12+c.b*4,6+c.b*4];
  const claw=(sx,sy,a,c0,ch)=>{const h=arm(p,sx,sy,a,8,c0,c0,ch);p(S1,h.x-1,h.y-1,4,3);p(S3,h.x+2,h.y-2,2,1);p(S3,h.x+2.5,h.y,2,1);p(S3,h.x+2,h.y+1.5,2,1);};
  hum(p,f,m,i,{lb:['#22262c','#16191d','#2a221c','#16110d'],lf:['#30353c','#24282e','#3a2e24','#1e1610'],
    pre:c=>claw(c.cx-1,c.sh,ang(c)[0],CT0,S1),
    body:c=>{const cx=c.cx,ty=c.ty;
      // 白大褂 + 深色衬衫 + 血迹 + 红色胸牌
      p(CT1,cx-6,ty,13,c.th+2);p(CT0,cx-6,ty,2,c.th+2);p(CT2,cx+3,ty+1,3,c.th);p('#3a3e40',cx-1,ty,3,c.th);p('#14100e',cx-2,ty,1,c.th);
      p(BL,cx+3,ty+2,3,3);p(BL2,cx+4,ty+2,1,2);p(BL,cx-5,ty+7,3,2);p(BL,cx+4,ty+8,2,3);p(BL2,cx-4,ty+3,1,1);
      p('#e8e4dc',cx+2,ty+5,4,3);p('#c03a2a',cx+3,ty+6,2,1);p(CT0,cx-6,ty+c.th+1,13,1);},
    head:c=>{const hx=c.cx+3+(c.m==='atk'?[0,2,2,1][c.i]:0),hy=c.hy+1+(c.m==='idle'&&c.i===2?1:0);
      // 方头
      p(S1,hx-8,hy+1,16,13);p(S1,hx-7,hy,14,1);p(S0,hx-8,hy+2,2,12);p(S2,hx-4,hy+2,8,1);p(S0,hx-6,hy+13,13,1);
      // 头顶露脑
      p(BR0,hx-6,hy-2,9,4);p(BR,hx-5,hy-2,7,3);p('#e09a9a',hx-4,hy-2,2,1);p(BR0,hx-3,hy,1,1);p(BR0,hx,hy-1,1,2);p('#1a1c14',hx-7,hy,1,2);p('#1a1c14',hx+3,hy,1,1);
      // 空洞黄白眼 + 红眼
      p('#140c0a',hx-4,hy+4,5,5);p('#e8dcb0',hx-3,hy+5,3,3);p('#fff4d0',hx-3,hy+5,1,1);
      p('#140c0a',hx+3,hy+5,3,3);p('#ff3a3a',hx+4,hy+6,1,1);
      // 嘴 + 尖牙
      const op=c.m==='atk'&&c.i>=1&&c.i<=2;p('#2a0606',hx-2,hy+10,8,op?3:2);p('#d8d0a8',hx-1,hy+10,1,2);p('#d8d0a8',hx+2,hy+10,1,1);p('#d8d0a8',hx+4,hy+10,1,2);},
    post:c=>claw(c.cx+2,c.sh,ang(c)[1],CT1,S2)});}
// 臃肿者：膨胀的肉山尸体
function drBloat(p,f,m,i){// 参考图4：小方头红眼尖牙、胸前玻璃罐黄绿浊液、铆钉铁甲、前肩黄黑警示纹+尖刺护肩、皮带、粗壮绿臂。侧身朝右：后侧暗、前侧亮
  const L=m==='atk'?[-1,3,3,1][i]:0,b=m==='walk'?[0,1,0,1][i]:f.bob,cx=22+L;
  const S0='#33442a',S1='#5e7a3e',S2='#86a05a',S3='#aac47c',B0='#26321e',B1='#3e5230',A0='#16191c',A1='#2e3238',A2='#4a5058',A3='#727a82',YL='#d8b030',GL='#9ab84a',GL2='#d0e070',RV='#a8aeb4';
  let aB,aF;if(m==='atk'){aB=[-100,-10,40,20][i];aF=[-110,0,30,15][i];}else if(m==='walk'){aB=70+f.sw*15;aF=60-f.sw*15;}else{aB=75+b*4;aF=65+b*4;}
  const fist=OW((sx,sy,a,c,ch,hl)=>{const h=arm(p,sx,sy,a,9,c,c,c);ln(p,c,sx,sy,h.x,h.y,6);disc(p,ch,h.x,h.y,4);if(hl)p(hl,h.x-1,h.y-3,3,1);return h;});
  // 后臂（暗）+ 后肩甲（素色）
  fist(cx-9,19+b,aB,B0,B1,null);
  p(A0,cx-14,8+b,11,9);p(A1,cx-13,9+b,9,7);p(A2,cx-13,9+b,9,1);
  // 腿：后腿暗、前腿亮
  olw(()=>leg(p,cx-6,37,f.fb-L,f.lb,'#24282c','#1a1d20','#2e261e','#1a140e'));olw(()=>leg(p,cx+4,37,f.ff,f.lf,'#40454c','#30343a','#504030','#2e2216'));
  const by=b;
  // 铁甲躯干：后侧面板（暗） + 正面（亮，前凸）
  p(A0,cx-13,10+by,27,28);p(A1,cx-12,11+by,10,26);p('#22262a',cx-12,11+by,3,26);p(A2,cx-2,11+by,15,26);p(A3,cx-2,11+by,15,2);p(A0,cx-2,11+by,1,26);
  p(A0,cx+13,13+by,3,22);p(A2,cx+13,14+by,2,20);
  // 玻璃罐（在正面，向前凸出）
  p('#14181a',cx-1,13+by,17,17);p('#6a8a6a',cx,14+by,15,15);p(GL,cx,19+by,15,10);
  for(const [x,y,r] of [[4,24,3],[10,25,3],[7,20,2],[12,21,2]]){disc(p,GL2,cx+x,y+by,r);p('#f0f8b0',cx+x-1,y-1+by,1,1);}
  p('#d8f0dc',cx+1,15+by,2,11);p('#a8c8b0',cx+13,15+by,1,6);p(A3,cx-1,13+by,17,1);
  for(const [x,y] of [[-11,14],[-11,28],[-4,14],[-4,28],[15,14],[15,28]])p(RV,cx+x,y+by,1,1);
  // 皮带（后段暗，扣在正面）
  p('#1c120a',cx-13,31+by,29,4);p('#3e2a18',cx-12,32+by,11,2);p('#5e4026',cx-1,32+by,16,2);p(A0,cx+5,31+by,7,4);p(A3,cx+6,32+by,5,2);p(A0,cx+7,33+by,3,1);
  // 前肩：黄黑警示纹 + 尖刺
  p(A0,cx+6,7+by,13,10);p(A1,cx+7,8+by,11,8);for(let k=0;k<3;k++){p(YL,cx+8+k*4,9+by,2,6);}p(A3,cx+7,8+by,11,1);
  for(const sx2 of [cx+8,cx+12,cx+16]){p(A0,sx2,4+by,2,4);p(RV,sx2,4+by,1,2);}
  // 前臂（亮）
  const h=fist(cx+12,20+b,aF,S1,S2,S3);p(A1,h.x-3,h.y-7,6,4);p(A3,h.x-3,h.y-7,6,1);
  // 小方头（最后画，不被护肩/手臂遮挡）：靠前，五官朝右，后脑暗
  const hx=cx+3+(m==='atk'?[0,2,2,1][i]:0),hy=by;
  p(S1,hx-6,hy,12,10);p(S0,hx-6,hy+1,4,9);p(S2,hx-2,hy,7,1);p(S2,hx+5,hy+1,1,7);
  p('#140c0a',hx,hy+2,3,3);p('#ff3a3a',hx+1,hy+3,1,1);p('#140c0a',hx+4,hy+2,2,3);p('#ff3a3a',hx+4,hy+3,1,1);
  const op=m==='atk'&&i>=1&&i<=2;p('#2a0606',hx-1,hy+6,8,op?3:2);for(let k=0;k<4;k++)p('#d8d0a8',hx+k*2,hy+6,1,1);p(S0,hx-6,hy+9,12,1);
}
// 腐鸦：变异秃鹫，秃头、钩喙、破烂翅膀
function drVult(p,f,m,i){// 参考图5：深灰乌鸦、头背长满红色肉瘤、橙色眼睛、灰黄色钩喙、褐色破翅、橙色爪
  const atk=m==='atk',hv=atk?0:[0,-1,0,1][i],wy=atk?[-7,5,5,-2][i]:[-10,-3,6,-3][i],tl=atk?[0,3,3,1][i]:0;
  const F0='#1c1a1c',F1='#343034',F2='#4e4848',F3='#6e6662',W1='#4a3e34',W2='#6e5e4e',W3='#a8a090',TU='#c44a44',TU2='#e07a6e',TU0='#8a2a28';
  const sx=24,sy=14+hv;
  // 后翅
  poly(p,F0,[[sx-2,sy-1],[sx-10,sy-4+wy*.6],[sx-22,sy+wy],[sx-14,sy+4]]);
  // 尾羽
  poly(p,F1,[[sx-8,sy+1],[sx-17,sy+3+tl*.3],[sx-16,sy+6],[sx-7,sy+5]]);for(let k=0;k<3;k++)p(F0,sx-17+k*2,sy+5,1,2);
  // 身体
  for(let y=-5;y<=5;y++){const hw=Math.round(9*Math.sqrt(1-(y/5.5)**2));p(F1,sx-hw,sy+y+(y>0?Math.round(tl*.2):0),hw*2,1);}
  p(F2,sx-6,sy-4,10,2);p(W1,sx-4,sy,8,3);p(F0,sx-8,sy+3,14,2);
  // 头
  const hx=sx+8+tl,hy=sy-4+tl;
  disc(p,F1,hx,hy,5);p(F2,hx-2,hy-4,5,2);p(F3,hx-1,hy-4,2,1);
  disc(p,'#3a1a06',hx+2,hy-1,2);p('#e8902a',hx+2,hy-1,2,2);p('#ffd080',hx+2,hy-1,1,1);
  // 钩喙
  p('#5a5040',hx+4,hy,6,3);p('#b8ac8c',hx+4,hy,6,2);p('#d8ccb0',hx+4,hy,4,1);p('#b8ac8c',hx+9,hy+2,1,2);if(atk&&i>=1&&i<=2)p('#8a1a1a',hx+5,hy+2,3,1);
  // 红色肉瘤（头顶 + 后颈）
  for(const [x,y,r] of [[-3,-7,4],[2,-8,3],[-7,-4,4],[-10,-1,3],[-1,-4,3]]){disc(p,TU0,hx+x,hy+y,r);disc(p,TU,hx+x,hy+y-1,r-1);p(TU2,hx+x-1,hy+y-2,2,1);}
  // 爪
  olw(()=>{ln(p,'#c47a3a',sx+1,sy+5,sx+2,sy+9,1);ln(p,'#c47a3a',sx+4,sy+5,sx+5,sy+9,1);p('#e09a5a',sx+1,sy+9,3,1);p('#e09a5a',sx+4,sy+9,3,1);});
  // 前翅（褐色破羽）
  poly(p,W1,[[sx+1,sy-2],[sx-8,sy-6+wy*.6],[sx-20,sy-1+wy],[sx-12,sy+3]]);
  poly(p,W2,[[sx-8,sy-6+wy*.6],[sx-20,sy-1+wy],[sx-16,sy+1+wy*.8],[sx-9,sy-3+wy*.5]]);
  p(W3,sx-15,sy-1+wy*.85,3,1);p(F0,sx-12,sy+wy*.6,2,1);p(F0,sx-17,sy+1+wy*.8,1,1);p(F3,sx-4,sy-3+wy*.2,4,1);
}
// ---- 3 级兵种（精英造型：红披风/红缨、金色镶边、超大武器）----
// 3 级拾荒者：大锤低持在身前/身侧，挥击时从身后抡过头顶，任何帧都不挡脸
const SWG3=c=>c.m==='cheer'?[[-25,-65],[-35,-72],[-22,-60],[-30,-68]][c.i]:c.m==='atk'?[[-130,-165],[-15,10],[40,75],[65,-5]][c.i]:c.m==='walk'?[50+c.sw*10,-6+c.sw*6]:[52+c.b*3,-4+c.b*2];
function drScav3(p,f,m,i){// 参考图1：灰色重型圆盔+两颗黄灯、黑面罩+黄色眼灯、左侧黄灯耳麦、红色背罐、黄黑工装+白衬衫、超大黄纹圆柱大锤
  const M0='#3a3e44',M1='#686e76',M2='#8c9298',M3='#b4bac0',YL='#e8b830',YL0='#a87e1a',YL2='#fff090',RD='#b8302a',RD0='#7a1a16',RD2='#e85a4a',D0='#1c1f24',D1='#2e333a';
  hum(p,f,m,i,{ca:D1,cs:'#1c1a18',lb:['#2a2e34','#1c1f24','#3a3e44','#1c1f24'],lf:['#3a3f46','#2a2e34','#4a4f56','#2a2e34'],
    pre:c=>{const cx=c.cx,ty=c.ty;
      // 红色背罐
      p('#3a1210',cx-14,ty-5,8,16);p(RD,cx-13,ty-4,6,14);p(RD2,cx-13,ty-4,2,12);p(RD0,cx-8,ty-3,1,12);p(M1,cx-13,ty-6,6,2);p(M3,cx-12,ty-6,3,1);
      arm(p,cx-2,c.sh,BKA(c),5,D1,D1,'#1c1a18');},
    body:c=>{const cx=c.cx,ty=c.ty;p(D1,cx-8,ty,17,c.th+1);p(D0,cx-8,ty,2,c.th+1);
      p('#101215',cx-6,ty,13,10);p(YL,cx-5,ty+1,11,8);p(YL0,cx-5,ty+7,11,2);p(YL2,cx-4,ty+1,3,1);p('#e8e4d8',cx-1,ty+1,3,6);p('#b8b2a4',cx+1,ty+1,1,6);p(D0,cx,ty+3,1,1);p(D0,cx,ty+5,1,1);
      p(M1,cx-9,ty-1,6,5);p(M2,cx-9,ty-1,6,1);p(YL,cx-8,ty+2,4,1);p(D0,cx-6,ty+9,13,2);p(YL,cx,ty+9,2,2);p('#14161a',cx-6,35,13,1);},
    head:c=>{const hy=c.hy,cx=c.cx;
      // 方形钢铁面具：浅钢面板 + 深色边框 + 黄色眼缝 + 通气格栅
      p(D0,cx-5,hy+11,13,5);p(D1,cx-4,hy+11,11,1);
      // 重型圆盔 + 两颗黄灯
      p(M1,cx-8,hy-2,17,10);p(M1,cx-6,hy-4,13,2);p(M1,cx-4,hy-5,9,1);p(M2,cx-5,hy-4,9,2);p(M3,cx-3,hy-5,5,1);p(M0,cx-8,hy+1,2,7);p(M0,cx-8,hy+7,17,1);
      p(M0,cx+6,hy-1,3,3);p(M2,cx+6,hy-1,1,3);
      p('#3a2a08',cx+2,hy-2,2,2);p(YL,cx+2,hy-2,1,1);p('#3a2a08',cx+5,hy,2,2);p(YL,cx+5,hy,1,1);
      // 方形钢铁面具（偏上）
      p('#101215',cx-5,hy,15,15);p('#7c838b',cx-4,hy+1,13,13);p('#a4abb2',cx-4,hy+1,13,1);p('#585e66',cx-4,hy+13,13,1);p('#585e66',cx-4,hy+1,1,13);
      p('#101215',cx,hy+5,8,2);p(YL,cx+1,hy+5,6,1);p(YL2,cx+2,hy+5,2,1);p('#585e66',cx-3,hy+8,12,1);
      for(let k=0;k<4;k++)p('#2a2e34',cx+k*2,hy+10,1,2);p('#c4cad0',cx+7,hy+3,1,1);p('#c4cad0',cx-3,hy+3,1,1);p('#c4cad0',cx+7,hy+11,1,1);p('#c4cad0',cx-3,hy+11,1,1);
      // 左侧耳麦 + 黄灯
      p('#101215',cx-9,hy-4,3,7);p(M2,cx-8,hy-4,1,6);p('#101215',cx-12,hy+3,8,8);p('#101215',cx-11,hy+2,6,10);p('#3a3e44',cx-11,hy+3,6,8);p(M1,cx-10,hy+4,4,6);p(M2,cx-10,hy+4,4,1);for(const [qx,qy] of [[cx-11,hy+3],[cx-6,hy+3],[cx-11,hy+10],[cx-6,hy+10]])p('#101215',qx,qy,1,1);p(YL0,cx-10,hy+6,3,3);p(YL,cx-9,hy+6,1,2);p(YL2,cx-9,hy+6,1,1);},
    post:c=>{const [aF,wA]=SWG3(c),h=arm(p,c.cx+2,c.sh,aF,5,D1,M1,'#1c1a18');const w=weap(p,h,wA,11,'#3a2a1a','#6a5038',3);
      // 大圆柱锤头：灰色 + 两道黄纹
      ln(p,'#121418',w.x-w.nx*6,w.y-w.ny*6,w.x+w.nx*6,w.y+w.ny*6,11);ln(p,'#4e545c',w.x-w.nx*5,w.y-w.ny*5,w.x+w.nx*5,w.y+w.ny*5,9);
      ln(p,'#727a84',w.x-w.nx*5-w.ca*2.5,w.y-w.ny*5-w.sa*2.5,w.x+w.nx*5-w.ca*2.5,w.y+w.ny*5-w.sa*2.5,2);
      for(const k of [-2.5,2.5])ln(p,YL,w.x+w.nx*k-w.ca*4,w.y+w.ny*k-w.sa*4,w.x+w.nx*k+w.ca*4,w.y+w.ny*k+w.sa*4,2);
      // 锤头尖刺：两侧 + 两端
      const SPK=(bx,by,ux,uy)=>{p('#101215',bx-1.5,by-1.5,3,3);p('#d4dade',bx-1,by-1,2,2);p('#101215',bx+ux*2-1,by+uy*2-1,2,2);p('#f2f4f6',bx+ux*2-.5,by+uy*2-.5,1,1);};
      for(const k of [-4,0,4])for(const sd of [-1,1])SPK(w.x+w.nx*k+w.ca*sd*6.5,w.y+w.ny*k+w.sa*sd*6,w.ca*sd,w.sa*sd);
      for(const sd of [-1,1])SPK(w.x+w.nx*sd*7.5,w.y+w.ny*sd*7.5,w.nx*sd,w.ny*sd);
      p(D0,h.x-2,h.y-2,5,5);p('#4a3e30',h.x-1,h.y-1,3,3);}});}
function drShield3(p,f,m,i){// 参考图2：银白色大圆盔+青色发光面罩带、青色耳部模块、天线青灯、深色护甲+青色灯带、椭圆青色晶体能量盾
  const W0='#5a6470',W1='#9aa4ae',W2='#c8d0d8',W3='#eef2f6',D0='#1a1e24',D1='#2c323a',D2='#424a54',C0='#1e8a94',C1='#46e0e8',C2='#d0fcff';
  const sp=m==='atk'?[-1,3,2,1][i]:0,late=m==='atk'&&(i===1||i===2),ph=(i+(m==='walk'?1:0)+(m==='atk'?2:0))%4;
  const baton=c=>{const [aB,wA]=SHA(c),h=arm(p,c.cx-3,c.sh,aB,5,D2,D2,D0);const w=weap(p,h,wA,12,D0,D1,2);
    ln(p,C0,w.x-w.ca*5,w.y-w.sa*5,w.x-w.ca*2,w.y-w.sa*2,1);p(C1,w.x-2,w.y-2,4,4);p(C2,w.x-1,w.y-1,2,2);
    const z=m==='atk'?3:1+(ph&1);for(let k=0;k<z;k++){const a=(ph*1.7+k*2.1),r=4+((ph+k)%3);ln(p,k?C1:C2,w.x,w.y,w.x+Math.cos(a)*r,w.y+Math.sin(a)*r,1);}
    p(D0,h.x-1.5,h.y-1.5,4,4);p(C0,h.x-.5,h.y-.5,1,1);};
  hum(p,f,m,i,{ca:D2,cs:D0,lb:[D1,D0,D2,D0],lf:[D2,D1,W0,D1],
    pre:c=>{if(!late)baton(c);},
    body:c=>{const cx=c.cx,ty=c.ty;p(D1,cx-10,ty-1,21,c.th+2);p(D0,cx-10,ty-1,2,c.th+2);p('#0c0f13',cx-10,ty+9,21,1);p('#0c0f13',cx+7,ty,1,9);p('#0c0f13',cx-5,ty,11,10);p(W0,cx-4,ty+1,9,4);p(W1,cx-3,ty+1,7,1);p('#0c0f13',cx-4,ty+5,9,1);p(D2,cx-4,ty+8,4,1);p(D2,cx+1,ty+8,4,1);
      p(C1,cx-4,ty+6,9,1);p(D0,cx-1,ty+7,3,1);p(C1,cx,ty+7,1,1);
      p('#0c0f13',cx-13,ty-2,9,8);p(W1,cx-12,ty-1,7,6);p(W2,cx-12,ty-1,7,1);p(W0,cx-12,ty+4,7,1);p(C1,cx-11,ty+3,5,1);p('#10141a',cx-7,35,14,2);p(C1,cx-1,35,2,1);},
    head:c=>{const hy=c.hy,cx=c.cx;
      // 银白大圆盔
      p(W1,cx-8,hy-3,17,17);p(W1,cx-6,hy-5,13,2);p(W1,cx-4,hy-6,9,1);p(W1,cx-9,hy,1,10);p(W2,cx-6,hy-5,10,3);p(W3,cx-4,hy-6,5,2);p(W0,cx-8,hy+4,2,10);p('#0c0f13',cx-8,hy+14,17,1);p(W0,cx-6,hy+1,1,8);p(W0,cx-7,hy-1,12,1);
      // 深色弧形面部 + 弧形青色面罩
      for(let r=0;r<12;r++){const o=r<2?3-r:r>9?r-9:0;p('#0c0f13',cx-3+o,hy+2+r,13-o,1);}
      for(let r=1;r<11;r++){const o=r<3?3-r:r>8?r-8:0;p(D0,cx-2+o,hy+2+r,11-o,1);}
      p(C0,cx-1,hy+5,11,2);p(C1,cx,hy+5,9,2);p(C2,cx+1,hy+5,3,1);
      for(let k=0;k<3;k++)p(D2,cx+2+k*2,hy+10,1,2);
      // 青色耳部模块 + 天线青灯
      disc(p,D0,cx-9,hy+6,4);disc(p,D1,cx-9,hy+6,3);disc(p,C1,cx-9,hy+6,1);p(C2,cx-10,hy+5,1,1);
      p(D0,cx-11,hy-10,2,14);p(D2,cx-11,hy-10,1,14);p(ph%2?C2:C1,cx-11,hy-12,2,2);},
    post:c=>{const cx=c.cx,b=c.b;ln(p,D2,cx+2,c.sh,cx+5+sp,c.sh+3,3);const sx=cx+5+sp,sy=12+b;
      // 椭圆青色晶体能量盾
      const E=[[sx+3,sy+6],[sx+7,sy+1],[sx+11,sy+1],[sx+15,sy+6],[sx+16,sy+16],[sx+15,sy+26],[sx+11,sy+31],[sx+7,sy+31],[sx+3,sy+26],[sx+2,sy+16]];
      poly(p,'#0e3a40',E);
      poly(p,'rgba(40,170,182,.9)',[[sx+4,sy+7],[sx+8,sy+3],[sx+10,sy+3],[sx+14,sy+7],[sx+15,sy+16],[sx+14,sy+25],[sx+10,sy+29],[sx+8,sy+29],[sx+4,sy+25],[sx+3,sy+16]]);
      poly(p,'rgba(120,236,244,.7)',[[sx+5,sy+8],[sx+9,sy+4],[sx+9,sy+28],[sx+5,sy+24]]);
      ln(p,C2,sx+9,sy+4,sx+9,sy+28,1);ln(p,'rgba(208,252,255,.8)',sx+4,sy+12,sx+14,sy+20,1);ln(p,'rgba(208,252,255,.8)',sx+14,sy+11,sx+4,sy+21,1);
      for(let k=0;k<10;k++){const a=E[k],q=E[(k+1)%10];ln(p,C1,a[0],a[1],q[0],q[1],1);}
      p(C2,sx+6,sy+7,2,2);
      const pts=[[sx+16,sy+6+ph*5],[sx+18,sy+9+ph*5],[sx+16,sy+12+ph*5],[sx+19,sy+15+ph*5]];
      for(let k=0;k<3;k++)ln(p,k%2?C1:C2,pts[k][0],pts[k][1],pts[k+1][0],pts[k+1][1],1);
      if(late)baton(c);}});}
function drGun3(p,f,m,i){// 参考图3：深灰重盔+红色发光面罩带、侧面红灯、防毒面具、深色护甲+红色饰件、红色背包、肩扛橄榄绿火箭筒（黄色箍）
  const D0='#1c1f22',D1='#2e3236',D2='#464b50',D3='#62686e',RD='#d83a2a',RD0='#7a1a14',RD2='#ff8a6a',OL0='#3a4224',OL1='#5a6a34',OL2='#7a8c48',YL='#d8b030',rc=m==='atk'?[-2,-1,-2,-1][i]:0;
  hum(p,f,m,i,{ca:D1,cs:'#1c1a18',lb:['#2a2e32','#1c1f22','#1c1a18','#0c0b0a'],lf:['#3a3e44','#2a2e32','#2c2824','#141211'],
    pre:c=>{const cx=c.cx,ty=c.ty;
      // 红色背包
      p('#2a0e0a',cx-13,ty-3,8,13);p(RD0,cx-12,ty-2,6,11);p('#a8281e',cx-12,ty-2,6,1);disc(p,'#a8281e',cx-9,ty+4,2);p(D0,cx-12,ty+7,6,1);
      arm(p,cx-2,c.sh,BKA(c),5,D1,D1,'#1c1a18');},
    body:c=>{const cx=c.cx,ty=c.ty;p(D1,cx-9,ty,19,c.th+1);p(D0,cx-9,ty,2,c.th+1);p('#0c0e10',cx-5,ty,11,7);p(D2,cx-4,ty+1,9,5);p(D3,cx-3,ty+1,7,1);
      p(RD,cx-3,ty+7,3,2);p(RD,cx+2,ty+4,2,2);p(RD0,cx-6,ty+9,13,1);p(D0,cx-6,ty+10,13,1);
      p('#0c0e10',cx-12,ty-2,8,7);p(D2,cx-11,ty-1,6,5);p(D3,cx-11,ty-1,6,1);p(RD,cx-10,ty+2,4,1);p('#14161a',cx-5,35,11,1);},
    head:c=>{const hy=c.hy,cx=c.cx;
      // 防毒面具
      p(D1,cx-5,hy+8,14,7);p(D2,cx-4,hy+8,12,1);disc(p,'#101214',cx+5,hy+12,3);disc(p,D2,cx+5,hy+12,2);p(D0,cx+4,hy+12,3,1);disc(p,'#101214',cx-1,hy+13,2);disc(p,D3,cx-1,hy+13,1);
      // 深灰重盔
      p(D2,cx-8,hy-3,17,11);p(D2,cx-6,hy-5,13,2);p(D2,cx-4,hy-6,9,1);p(D3,cx-5,hy-5,9,2);p(D3,cx-3,hy-6,4,1);p(D1,cx-8,hy,2,8);p(D1,cx-8,hy+7,17,1);
      // 红色发光面罩带
      p('#8a9298',cx-3,hy+2,14,6);p('#b4bcc2',cx-2,hy+2,12,1);for(const [qx,qy] of [[cx-3,hy+2],[cx+10,hy+2],[cx-3,hy+7],[cx+10,hy+7]])p(D2,qx,qy,1,1);p('#0c0a0a',cx-2,hy+3,12,4);p(RD0,cx-1,hy+4,11,2);p(RD,cx,hy+4,9,1);p(RD2,cx+1,hy+4,3,1);
      // 侧面红灯
      p('#0c0e10',cx-9,hy-4,3,9);p(D3,cx-8,hy-4,1,8);disc(p,'#0c0e10',cx-9,hy+5,5);disc(p,D1,cx-9,hy+5,4);disc(p,D2,cx-9,hy+5,2);p(RD,cx-10,hy+4,3,3);p(RD2,cx-10,hy+4,1,1);},
    post:c=>{const cx=c.cx,sy=c.sh-3+(c.m==='atk'?[0,1,1,0][c.i]:0),gx=cx+rc;
      // 肩扛火箭筒：后喷口、筒身、黄色箍、前口
      p(D0,gx-14,sy-3,5,8);p(D2,gx-13,sy-2,3,6);p('#0a0a0a',gx-13,sy,2,2);
      p('#1c2210',gx-10,sy-2,30,6);p(OL1,gx-9,sy-1,28,4);p(OL2,gx-9,sy-1,28,1);p(OL0,gx-9,sy+2,28,1);
      p(YL,gx-2,sy-2,2,6);p(YL,gx+13,sy-2,2,6);p(D1,gx+2,sy+4,3,4);p(D1,gx+7,sy+4,2,3);
      p('#1c2210',gx+19,sy-3,4,8);p(OL0,gx+20,sy-2,2,6);p('#0a0a0a',gx+21,sy,1,2);
      ln(p,D1,cx+2,c.sh,gx+4,sy+5,3);p('#1c1a18',gx+3,sy+4,3,3);}});}
// 3 级「破城战车」：参考图4——六轮重装甲车，深灰车身+红色装甲板+骷髅徽记、大炮塔+长主炮（青色炮口灯）、尾部天线、黄色警示条、青色车灯
function skull(p,x,y){p('#e8e4dc',x,y+1,7,4);p('#e8e4dc',x+1,y,5,1);p('#e8e4dc',x+2,y+5,3,2);p('#1a1a1a',x+1,y+2,2,2);p('#1a1a1a',x+4,y+2,2,2);p('#1a1a1a',x+3,y+4,1,1);p('#1a1a1a',x+3,y+6,1,1);p('#b8b2a8',x,y+4,1,1);p('#b8b2a8',x+6,y+4,1,1);}
function wheel6(p,cx,cy,r,ph){disc(p,'#101214',cx,cy,r);disc(p,'#24282e',cx,cy,r-1);
  for(let k=0;k<10;k++){const a=(k*36+ph*18)*D2R;p('#3a3e44',cx+Math.cos(a)*(r-1.5)-.5,cy+Math.sin(a)*(r-1.5)-.5,1,1);}
  disc(p,'#3e444c',cx,cy,r-3);disc(p,'#8a929a',cx,cy,3);disc(p,'#3e444c',cx,cy,1);const a=ph*45*D2R;p('#c4ccd4',cx+Math.cos(a)*2-.5,cy+Math.sin(a)*2-.5,1,1);}
function drCar3(p,f,m,i){const {dx,dy,ph}=carMove(m,i),rcl=m==='atk'?[0,4,2,0][i]:0,fire=m==='atk'&&i===1,y=dy;
  const A0='#16181c',A1='#2a2e34',A2='#42484f',A3='#5e656d',A4='#8a929a',RD='#b02a22',RD0='#6e1814',RD2='#e0503a',YL='#e8b830',CY='#46e0e8',CY2='#d0fcff';
  // 尾部天线
  p(A0,dx+9,-8+y,2,20);p(A4,dx+9,-8+y,1,20);p(A3,dx+8,-10+y,4,3);
  // 大炮塔：红色前装甲 + 深灰后部 + 骷髅
  p(A2,dx+12,6+y,32,13);p(A2,dx+14,4+y,28,2);p(A3,dx+15,4+y,26,1);p(A1,dx+12,17+y,32,2);p(A1,dx+12,8+y,2,10);
  p(RD,dx+15,6+y,13,11);p(RD2,dx+15,6+y,13,1);p(RD0,dx+15,16+y,13,1);skull(p,dx+18,8+y);
  p(A1,dx+31,7+y,10,10);p(A3,dx+31,7+y,10,1);for(let k=0;k<4;k++)p(A0,dx+33,9+y+k*2,6,1);p(CY,dx+38,8+y,2,1);
  p(A0,dx+24,2+y,8,3);p(A3,dx+25,2+y,6,1);
  // 长主炮 + 青色炮口灯（攻击后坐）
  const bx=dx+44-rcl;p(A1,bx-2,8+y,5,9);p(A3,bx-2,8+y,5,1);
  p(A0,bx+3,9+y,32,7);p(A2,bx+3,10+y,32,4);p(A4,bx+3,10+y,32,1);for(let k=7;k<30;k+=8)p(A0,bx+3+k,9+y,1,7);
  p(A0,bx+33,8+y,6,9);p(A3,bx+34,9+y,4,7);p(CY,bx+37,9+y,2,2);p(CY,bx+37,14+y,2,2);p(CY2,bx+38,9+y,1,1);
  if(m==='atk'&&i>=1)p('#ff8a3a',bx+30,11+y,4,1);
  // 车体：深灰 + 红色装甲板 + 骷髅 + 黄色警示条
  p(A2,dx+2,19+y,56,13);p(A3,dx+3,19+y,54,2);p(A4,dx+6,19+y,16,1);p(A1,dx+2,29+y,56,3);p(A1,dx+2,20+y,2,10);
  for(let k=0;k<3;k++){p(YL,dx+5+k*4,22+y,2,5);p(A0,dx+7+k*4,22+y,2,5);}
  p(A0,dx+18,21+y,14,8);p(A3,dx+19,22+y,12,6);p(A4,dx+19,22+y,12,1);for(const rx of [20,29])for(const ry of [23,26])p(A0,dx+rx,ry+y,1,1);p(YL,dx+22,24+y,6,2);p(A0,dx+24,24+y,1,2);
  p(RD,dx+34,25+y,18,5);p(RD2,dx+34,25+y,18,1);p(RD0,dx+34,29+y,18,1);
  // 车头：斜面、格栅、青色车灯
  poly(p,A2,[[dx+56,19+y],[dx+62,23+y],[dx+64,32+y],[dx+56,32+y]]);p(A3,dx+56,19+y,2,13);
  p(A0,dx+58,25+y,5,6);for(let k=0;k<3;k++)p(A3,dx+59,26+y+k*2,3,1);p(CY,dx+61,22+y,3,2);p(CY2,dx+62,22+y,1,1);
  // 车头尖刺车斗
  poly(p,'#101214',[[dx+59,22+y],[dx+67,20+y],[dx+73,28+y],[dx+72,45],[dx+59,45]]);poly(p,A3,[[dx+60,23+y],[dx+67,21+y],[dx+72,28+y],[dx+71,44],[dx+60,44]]);
  p(A4,dx+60,23+y,2,21);p(A2,dx+64,25+y,1,19);p(A2,dx+68,26+y,1,18);p(RD,dx+60,30+y,12,2);p(RD2,dx+60,30+y,12,1);
  for(let k=0;k<5;k++){const yy=24+k*4+(k<3?y:0);poly(p,'#101214',[[dx+71,yy-1],[dx+79,yy+1.5],[dx+71,yy+4]]);poly(p,'#c4ccd4',[[dx+72,yy],[dx+77,yy+1.5],[dx+72,yy+3]]);p('#ffffff',dx+72,yy,3,1);}
  // 三个大轮
  wheel6(p,dx+13,38,8,ph);wheel6(p,dx+31,38,8,ph);wheel6(p,dx+50,38,8,ph);
  // 炮口焰
  if(fire){const mx=bx+40;disc(p,'#ff8a3a',mx+2,12+y,5);disc(p,'#ffd070',mx+2,12+y,3);disc(p,'#fff6d0',mx+1,12+y,1);p('#ffd070',mx+6,12+y,4,1);}
}
// ---- 新敌人 ----
// 疾跑者（快速怪）：瘦长、前倾狂奔、黄眼
function drRunner(p,f,m,i){// 参考图2：米褐色兜帽斗篷、黑洞洞的脸+一只红眼、骷髅口、破烂斗篷+麻绳腰带、背后挂着发绿光的玻璃灯罐、灰绿色手
  const S0='#4a5444',S1='#6e7a64',S2='#90a084',H0='#5e4e3e',H1='#8e7a62',H2='#b4a084',H3='#cfc0a2',RP='#6a4a2a';
  const g=m==='walk'?{fb:[-6,0,6,0][i],ff:[6,0,-6,0][i],lb:[0,3,0,0][i],lf:[0,0,0,3][i],bob:[0,-1,0,-1][i],sw:[1,0,-1,0][i]}:f;
  const arms=c=>c.m==='atk'?[[-60,-80],[20,10],[45,30],[25,15]][c.i]:c.m==='walk'?[[150,20],[100,80],[30,150],[80,100]][c.i]:[60+c.b*4,50+c.b*4];
  hum(p,g,m,i,{lb:['#3a3630','#2a2622','#2a221c','#16110d'],lf:['#4a453e','#3a3630','#3a2e24','#1e1610'],
    pre:c=>{const cx=c.cx,ty=c.ty;
      // 背后玻璃灯罐
      p('#2a2420',cx-14,ty-4,8,12);p('#4a6a44',cx-13,ty-3,6,10);p('#8ad08a',cx-13,ty-1,6,7);p('#c8f8c0',cx-12,ty-1,2,5);p(RP,cx-12,ty-6,4,2);p('#3a2a1a',cx-13,ty-4,6,1);
      const h=arm(p,cx-1,c.sh,arms(c)[0],8,H0,H0,S0);p(S2,h.x+1,h.y-1,2,1);},
    body:c=>{const cx=c.cx,ty=c.ty;
      // 破烂斗篷
      for(let r=0;r<c.th+3;r++){const o=r<3?2:r<7?1:0;p(H1,cx-6+o,ty+r,13-o,1);p(H0,cx-6+o,ty+r,2,1);}
      for(const x of [-5,-1,3,6])p(H0,cx+x,ty+c.th+2,2,2);p(H2,cx+2,ty+1,3,6);
      ln(p,RP,cx-6,ty+1,cx+6,ty+8,1);p(RP,cx-6,ty+8,13,1);p('#8a6a3a',cx+1,ty+8,2,2);},
    head:c=>{const hx=c.cx+4,hy=c.hy+2;
      // 兜帽
      p(H1,hx-8,hy+1,16,12);for(let r=0;r<3;r++)p(H1,hx-8+(3-r),hy-2+r,16-(3-r)*2,1);p(H1,hx-4,hy-3,8,1);p(H2,hx-3,hy-2,7,2);p(H3,hx-2,hy-2,4,1);p(H0,hx-8,hy+1,2,12);p(H0,hx+6,hy+1,2,10);
      // 黑洞洞的脸 + 红眼 + 骷髅口
      p('#14161a',hx-3,hy+1,10,11);p('#24282c',hx-2,hy+2,8,9);p('#ff3a3a',hx+3,hy+4,2,2);p('#ffd0c0',hx+3,hy+4,1,1);
      p('#8a8678',hx-1,hy+8,7,3);p('#14161a',hx,hy+9,1,1);p('#14161a',hx+2,hy+9,1,1);p('#14161a',hx+4,hy+9,1,1);},
    post:c=>{const h=arm(p,c.cx+2,c.sh,arms(c)[1],8,H1,H2,S1);p(S2,h.x+1,h.y-1,2,1);p(S2,h.x+1,h.y+1,2,1);}});}
// 爬行者（普通怪）：失去双腿、用手爬行
function drCrawl(p,f,m,i){// 参考图3：光秃苍白的头+缝合线、灰色防毒面具双滤罐、黄色眼睛、绿色身体趴地爬行、背负橄榄色罐子+红色箍
  const S0='#3a4a2e',S1='#5e7a4a',S2='#82a06a',S3='#a8c490',SK0='#a89c88',SK1='#cfc4b0',SK2='#e8e0d0',M0='#2a2e32',M1='#4e545a',M2='#6e757c';
  const ph=m==='walk'?i:0,lun=m==='atk'?[-2,4,3,1][i]:0,b=m==='idle'?[0,0,1,1][i]:0;
  const armD=OW((sx,sy,k,c0,c1)=>{const ex=sx+5+[3,0,-2,0][(ph+k)%4],ey=sy-4+([0,1,0,-1][(ph+k)%4]),hx=sx+10+[4,1,-1,1][(ph+k)%4]+lun,hy=31;
    ln(p,c0,sx,sy,ex,ey,4);ln(p,c0,ex,ey,hx,hy,4);p(c1,hx-1,hy-1,4,2);p(S3,hx+2,hy,2,1);});
  armD(26+lun,24-b,2,S0,S1);
  // 绿色身体
  for(let x=4;x<=30;x++){const h=Math.round(6+3*Math.sin((x-4)/26*Math.PI));p(S1,x+Math.round(lun*.5),31-h-b,1,h);p(S0,x+Math.round(lun*.5),31-b-1,1,1);}
  p(S2,12,24-b,10,2);p(S0,4,27-b,4,4);p('#3a3028',6,29-b,8,2);
  // 背负橄榄罐 + 红箍
  p('#1a1e14',12,13-b,12,10);p('#5e6e3a',13,14-b,10,8);p('#7a8c4c',13,14-b,10,1);p('#b03a2a',13,18-b,10,2);disc(p,M1,16,12-b,2);p(M0,16,12-b,1,1);
  // 光头 + 缝合线 + 防毒面具
  const hx=36+lun,hy=15-b+(m==='atk'?[1,-2,-1,0][i]:0);
  p(SK1,hx-7,hy,14,12);p(SK1,hx-6,hy-1,12,1);p(SK0,hx-7,hy+1,2,11);p(SK2,hx-4,hy-1,7,1);
  ln(p,'#5a4a3a',hx-5,hy+2,hx-1,hy,1);for(let k=0;k<3;k++)p('#5a4a3a',hx-4+k*1.5,hy,1,2);
  p('#140c0a',hx,hy+3,3,3);p('#e8b030',hx+1,hy+4,1,1);p('#140c0a',hx+4,hy+3,2,2);
  p(M0,hx-1,hy+6,9,6);p(M1,hx,hy+7,7,4);disc(p,M0,hx+1,hy+10,2);disc(p,M2,hx+1,hy+10,1);disc(p,M0,hx+6,hy+10,2);disc(p,M2,hx+6,hy+10,1);
  if(m==='atk'&&i>=1&&i<=2)p('#2a0606',hx+2,hy+12,4,1);
  armD(28+lun,25-b,0,S1,S2);
}
// 喷吐者（精英）：鼓胀的酸液喉囊，远程吐酸
function drSpit(p,f,m,i){// 参考图6：灰白皮肤、肩背一个发亮的酸液大囊、滴落绿液、灰色破衣、黄绿色发光眼、口吐绿涎
  const S0='#5a5e58',S1='#8a8e86',S2='#aeb2a8',S3='#cfd2c8',AC='#b8ff50',AC2='#6ad028',AC0='#3a7a14',T1='#4a4e52',T0='#2e3236';
  const sac=[0,1,1,0][i]+(m==='atk'?[2,-1,-1,0][i]:0);
  hum(p,f,m,i,{lb:['#2e3236','#202428','#2a221c','#16110d'],lf:['#3e4246','#2e3236','#3a2e24','#1e1610'],
    pre:c=>{const cx=c.cx,ty=c.ty;
      const h=arm(p,cx-1,c.sh,c.m==='walk'?40+c.sw*15:50,7,T1,T1,S1);p(S3,h.x+1,h.y,2,1);},
    body:c=>{const cx=c.cx,ty=c.ty;for(let r=0;r<c.th+1;r++){const o=r<4?1:0;p(T1,cx-5+o,ty+r,11,1);p(T0,cx-5+o,ty+r,2,1);}
      p('#5e6266',cx+2,ty+2,3,4);for(const x of [-4,0,3])p(T0,cx+x,ty+c.th,2,2);p(AC2,cx-1,ty+3,1,3);p(AC,cx-1,ty+6,1,1);p('#2a2420',cx-5,35,11,1);},
    head:c=>{const back=c.m==='atk'&&c.i===0?-2:0,hx=c.cx+3+back+(c.m==='atk'&&c.i>0&&c.i<3?2:0),hy=c.hy;
      p(S1,hx-7,hy,15,13);p(S1,hx-6,hy-1,13,1);p(S0,hx-7,hy+1,2,12);p(S2,hx-4,hy-1,8,1);p(S3,hx-2,hy,3,1);
      p(AC2,hx-6,hy-1,4,2);p(AC,hx-5,hy-2,2,1);
      p('#14160c',hx-1,hy+3,4,4);p(AC,hx,hy+4,2,2);p('#ffffff',hx,hy+4,1,1);p('#14160c',hx+4,hy+3,3,3);p(AC,hx+5,hy+4,1,1);
      const op=c.m==='atk'&&c.i>=1&&c.i<=2;p('#1a1206',hx,hy+8,7,op?4:3);for(let k=0;k<3;k++)p('#d8d0a8',hx+1+k*2,hy+8,1,1);p(AC,hx+2,hy+10,3,op?2:1);
      if(op){p(AC,hx+7,hy+9,4,2);p(AC2,hx+10,hy+10,2,1);}else{p(AC,hx+3,hy+11,1,3);p(AC2,hx+3,hy+14,1,1);}},
    post:c=>{const h=arm(p,c.cx+2,c.sh,c.m==='atk'?[-30,10,30,40][c.i]:c.m==='walk'?40-c.sw*15:55,7,T1,S2,S2);p(AC,h.x,h.y+2,1,2);
      // 肩背酸液大囊（叠在最上层）+ 两个小囊
      const cx=c.cx,ty=c.ty;
      disc(p,AC0,cx-6,ty-3,7+sac);disc(p,AC2,cx-6,ty-3,6+sac);disc(p,AC,cx-7,ty-5,3+Math.max(0,sac-1));p('#eaffc0',cx-9,ty-7,2,1);
      disc(p,AC0,cx-13,ty+3,3);disc(p,AC2,cx-13,ty+3,2);p('#eaffc0',cx-14,ty+2,1,1);
      disc(p,AC0,cx-1,ty-10,2);disc(p,AC2,cx-1,ty-10,1);p('#eaffc0',cx-2,ty-11,1,1);
      p(AC2,cx-12,ty+6,1,3);p(AC,cx-12,ty+9,1,1);p(AC2,cx-2,ty+3,1,2);}});}
// 铁甲暴尸（精英）：废铁盔甲、铁桶头盔、带钉钢筋棍
function drBrute(p,f,m,i){// 参考图7：肥胖绿皮、尖刺骑士头盔+栅栏面甲、尖刺钢护肩、苍白带血大肚腩、交叉皮带、护臂、粗拳
  const L=m==='atk'?[-2,4,4,1][i]:0,b=m==='walk'?[0,1,0,1][i]:f.bob,cx=24+L,sw=m==='walk'?[1,0,-1,0][i]:0;
  const F0='#3a4a2e',F1='#5e7046',F2='#80925e',BE='#c8bca8',BE2='#e0d6c4',BE0='#9a8e7a',A0='#2a2e34',A1='#585e66',A2='#8a9096',A3='#b4bac0',ST='#5a3a20',ST2='#7a5432',BL='#8a2a22';
  const legB=OW((x,off,lift,c0,c1)=>{const foot=46-lift;p(c0,x+Math.round(off*.4),36+b,8,foot-36-b-4);p(c1,x+off-1,foot-5,10,5);p('#6a5a48',x+off-1,foot-5,10,1);p(A0,x+off-1,foot-1,10,1);});
  legB(cx-8,f.fb*1.2-L,f.lb,'#3a4234','#3a3028');
  // 后臂粗拳
  const BA=m==='atk'?[[-130,-150],[-20,10],[40,70],[70,30]][i]:m==='walk'?[70-sw*20,80+sw*10]:[75+b*3,85];
  let sx=cx-12,sy=24+b;const ex=sx+Math.cos(BA[0]*D2R)*8,ey=sy+Math.sin(BA[0]*D2R)*8,fx0=ex+Math.cos(BA[1]*D2R)*6,fy0=ey+Math.sin(BA[1]*D2R)*6;
  olw(()=>{ln(p,F0,sx,sy,ex,ey,7);ln(p,F0,ex,ey,fx0,fy0,6);disc(p,F1,fx0,fy0,4);});
  const ty=18+b;
  // 肥胖身躯 + 苍白大肚腩
  p(F1,cx-13,ty,26,20);p(F0,cx-13,ty,4,20);p(F2,cx+7,ty+2,3,14);
  disc(p,BE0,cx+1,ty+11,9);disc(p,BE,cx+1,ty+10,8);p(BE2,cx-1,ty+4,6,2);
  for(const [x,y,r] of [[-2,12,2],[3,14,2],[5,9,1]]){disc(p,BL,cx+x,ty+y,r);p('#b04a3a',cx+x-1,ty+y-1,1,1);}
  ln(p,ST,cx-12,ty,cx+6,ty+10,2);ln(p,ST2,cx-12,ty-1,cx+6,ty+9,1);
  p('#1e140c',cx-13,ty+17,26,4);p(ST,cx-12,ty+18,24,2);p(A1,cx-2,ty+17,6,4);p(A3,cx-1,ty+18,4,2);
  // 后护肩
  p(A0,cx-15,ty-3,10,7);p(A1,cx-14,ty-2,8,5);p(A2,cx-14,ty-2,8,1);
  legB(cx+2,f.ff*1.2,f.lf,'#4a5440','#4a3a2c');
  // 骑士头盔 + 栅栏面甲 + 尖刺
  const hx=cx+6+(m==='atk'?[0,2,2,1][i]:0),hy=3+b;
  p(F1,hx-4,hy+13,11,4);p('#2a0606',hx-2,hy+14,8,2);for(let k=0;k<4;k++)p('#d8d0a8',hx-1+k*2,hy+14,1,1);
  p(A0,hx-8,hy,17,14);p(A1,hx-7,hy+1,15,12);p(A2,hx-7,hy+1,15,2);p(A3,hx-5,hy+1,6,1);
  p(A0,hx-1,hy+4,10,7);for(let k=0;k<4;k++)p(A3,hx+k*2,hy+5,1,5);p('#ff3a3a',hx+3,hy+7,2,1);
  disc(p,A0,hx-5,hy+7,2);disc(p,A2,hx-5,hy+7,1);
  for(const [x,y] of [[-6,-3],[-1,-4],[4,-3]]){p(A0,hx+x,hy+y,3,4);p(A3,hx+x+1,hy+y,1,3);}
  // 前臂 + 护臂 + 粗拳
  const FA=m==='atk'?[[-110,-90],[10,30],[40,60],[60,70]][i]:m==='walk'?[60+sw*20,80+sw*20]:[65+b*3,85];
  sx=cx+10;sy=24+b;const e2x=sx+Math.cos(FA[0]*D2R)*8,e2y=sy+Math.sin(FA[0]*D2R)*8,fx=e2x+Math.cos(FA[1]*D2R)*7,fy=e2y+Math.sin(FA[1]*D2R)*7;
  olw(()=>{ln(p,F1,sx,sy,e2x,e2y,7);ln(p,A1,e2x,e2y,fx,fy,7);ln(p,A2,e2x,e2y-1,fx,fy-1,2);disc(p,F2,fx,fy,4);for(let k=-2;k<=2;k+=2)p('#4a5a3a',fx+k,fy-1,1,3);});
  // 前尖刺钢护肩
  p(A0,cx+4,ty-4,13,8);p(A1,cx+5,ty-3,11,6);p(A2,cx+5,ty-3,11,1);p(A0,cx+5,ty+1,11,1);
  for(const x of [cx+6,cx+10,cx+14]){p(A0,x,ty-8,2,4);p(A3,x,ty-8,1,3);}
}
// 尸山巨人（侧身重做）：佝偻的屠夫巨尸，大头、地包天、围裙、巨型砍刀、背上骨刺
// 胶囊形肢体（圆润肌肉轮廓）
const cap=(p,col,x1,y1,x2,y2,r1,r2)=>{const n=Math.max(1,Math.ceil(Math.sqrt((x2-x1)*(x2-x1)+(y2-y1)*(y2-y1))));for(let k=0;k<=n;k++){const t=k/n;disc(p,col,x1+(x2-x1)*t,y1+(y2-y1)*t,Math.round(r1+(r2-r1)*t));}};
function drBoss(p,f,m,i){// 参考图8：巨型绿皮肌肉怪、背上一排骨刺、肩背巨大红色肉瘤、破烂条纹衬衫、皮带、灰色破裤、红眼、獠牙大嘴、垂到膝盖的巨臂
  const F0='#34452a',F1='#5a7046',F2='#7c9260',F3='#a0b484',ST='#1e140c',BN='#e0d8c4',BN0='#b0a690',TU0='#7a2a22',TU='#b0483a',TU2='#d8806a',PA0='#33373e',PA='#4e535c',PA2='#6a707a',SH='#c8bcaa',SH0='#8a3a30';
  let b=0,fb=0,ff=0,lb=0,lf=0,sw=0;
  if(m==='walk'){b=[1,0,1,0][i];sw=[1,0,-1,0][i];const Wk=[[-6,6,0,0],[0,0,4,0],[6,-6,0,0],[0,0,0,4]][i];fb=Wk[0];ff=Wk[1];lb=Wk[2];lf=Wk[3];}
  else if(m==='idle')b=[0,1,2,1][i];else b=[-2,3,4,1][i];
  const legS=OW((x,off,lift,c0,c1)=>{const hip=100+b,knee=120-lift*.5,foot=140-lift;
    cap(p,c0,x,hip,x+off*.5,knee,13,8);cap(p,c1,x-4,hip-1,x+off*.5-3,knee-1,4,2);cap(p,c0,x+off*.5,knee,x+off,foot-12,8,10);
    for(let k=0;k<5;k++)p(c0,x+off-10+k*4,foot-12,3,3+(k%2)*2);for(let k=0;k<3;k++)p(PA0,x+off*.5-6+k*5,knee+3+(k%2)*3,3,3);
    cap(p,F0,x+off-6,foot-6,x+off+8,foot-5,6,5);cap(p,F1,x+off-6,foot-8,x+off+7,foot-7,3,2);for(let k=0;k<3;k++)p(BN,x+off+7+k*3,foot-2,2,2);});
  const armF=OW((sx,sy,a1,a2,front)=>{const ex=sx+Math.cos(a1*D2R)*26,ey=sy+Math.sin(a1*D2R)*26,hx=ex+Math.cos(a2*D2R)*24,hy=ey+Math.sin(a2*D2R)*24;
    cap(p,F0,sx,sy,ex,ey,12,9);cap(p,front?F1:F0,sx-1,sy-1,ex-1,ey-1,10,7);if(front)cap(p,F2,sx+1,sy-3,ex+1,ey-3,4,2);
    cap(p,F0,ex,ey,hx,hy,9,9);cap(p,front?F1:F0,ex-1,ey-1,hx-1,hy-1,7,7);if(front)cap(p,F2,ex,ey-2,hx,hy-3,2,2);
    disc(p,F0,hx,hy,10);disc(p,front?F1:F0,hx-1,hy-1,8);if(front)disc(p,F2,hx-2,hy-3,4);
    const ux=Math.cos(a2*D2R),uy=Math.sin(a2*D2R);for(let k=-1;k<=1;k++){const cx2=hx+ux*9-uy*k*5,cy2=hy+uy*9+ux*k*5;p(BN0,cx2-1,cy2-1,3,3);p(BN,cx2-1,cy2-1,1,2);}});
  // 后臂 + 后腿
  const BA=m==='atk'?[[-60,-40],[70,80],[80,95],[85,95]][i]:m==='walk'?[95-sw*14,100-sw*14]:[96+b,102];
  armF(40,56+b,BA[0],BA[1],false);
  legS(50,fb,lb,PA0,PA);
  // 肌肉身躯：宽肩窄腰
  for(let y=36;y<=98;y++){const t=(y-36)/62,w=Math.round(y<46?24+Math.sqrt(Math.max(0,(y-36)/10))*14:38-t*10),c=Math.round(60+(98-y)*.12);
    p(F1,c-w,y+b,w*2,1);p(F0,c-w,y+b,Math.round(w*.38),1);if(y<84)p(F2,c+Math.round(w*.05),y+b,Math.round(w*.55),1);}
  ln(p,F0,70,56+b,74,80+b,1);ln(p,F0,64,62+b,80,62+b,1);ln(p,F3,70,46+b,90,50+b,1);ln(p,F0,58,70+b,58,84+b,1);
  // 破烂条纹衬衫 + 肋骨
  for(let y=80;y<=95;y++){const w=Math.round(28-(y-80)*.2);p(SH,61-w,y+b,w*2,1);}
  for(let x=34;x<=88;x+=4)p(SH0,x,80+b,2,16);for(let x=34;x<=86;x+=6)p(F1,x,79+b,3,2+((x/6)%2)*2);for(const x of [38,52,66,82])p(F1,x,76+b,4,4);p(BN0,62,80+b,10,1);p(BN0,62,83+b,10,1);
  // 皮带
  p('#2a1a0e',30,94+b,62,6);p('#5a3a20',31,95+b,60,3);p('#8a8e94',60,94+b,9,6);p('#2a1a0e',62,96+b,5,2);
  // 背上骨刺
  for(let k=0;k<6;k++){const bx=30+k*8,by=Math.round(44-Math.sin(k/5*Math.PI)*6-k*1.2)+b;poly(p,'#7a705e',[[bx-4,by+5],[bx+4,by+5],[bx-1,by-13-(k%2)*5]]);poly(p,BN,[[bx-2,by+4],[bx+2,by+4],[bx-1,by-11-(k%2)*5]]);}
  // 肩背巨大红色肉瘤
  disc(p,TU0,34,60+b,16);disc(p,TU,33,59+b,14);for(const [x,y,r] of [[26,52,5],[38,54,4],[30,66,5],[40,64,3],[22,60,3]]){disc(p,TU0,x,y+b,r);disc(p,TU2,x-1,y-1+b,r-2);}
  for(let k=0;k<6;k++)ln(p,TU0,26+k*3,74+b,24+k*3,84+b,1);
  // 血管蔓延 + 两个小肉瘤
  for(const v of [[[46,56],[54,54],[60,50],[64,51]],[[54,54],[57,58]],[[47,63],[54,66],[58,72],[57,77]],[[54,66],[60,65]],[[42,46],[46,41],[50,40]],[[30,74],[33,79]],[[20,64],[16,70]]])
    for(let k=1;k<v.length;k++)ln(p,'#8a2a24',v[k-1][0],v[k-1][1]+b,v[k][0],v[k][1]+b,1);
  for(const [x,y,r] of [[53,46,5],[52,70,4]]){disc(p,TU0,x,y+b,r);disc(p,TU,x-1,y-1+b,r-1);disc(p,TU2,x-2,y-2+b,Math.max(1,r-3));}
  // 前腿
  legS(78,ff,lf,PA,PA2);
  // 大头（压在肩上，前伸）
  const hx=92+(m==='atk'?[0,4,4,2][i]:0),hy=40+b+(m==='atk'?[-2,2,3,1][i]:0);
  for(let y=-15;y<=15;y++){const w=Math.round(16*Math.sqrt(1-(y/15.5)**2));p(F1,hx-w,hy+y,w*2,1);p(F0,hx-w,hy+y,Math.round(w*.35),1);if(y<3)p(F2,hx-Math.round(w*.15),hy+y,Math.round(w*.7),1);}
  for(let k=0;k<5;k++)p(F0,hx-9+k*4,hy-12+(k%2),2,2);
  p(F0,hx+2,hy-8,13,3);p('#140a06',hx+4,hy-5,9,6);p('#ff3a3a',hx+6,hy-4,5,3);p(m==='atk'?'#ffffff':'#ffd0c0',hx+7,hy-4,2,1);
  const op=m==='atk'&&(i===1||i===2)?3:0;
  p(F0,hx-1,hy+3,19,10+op);p('#2a0606',hx+1,hy+5,16,5+op);for(let k=0;k<5;k++){p(BN,hx+2+k*3,hy+5,2,2+(k%2));p(BN,hx+2+k*3,hy+8+op,2,2);}
  // 前臂 + 巨爪
  const FA=m==='atk'?[[-130,-110],[-10,20],[40,70],[70,85]][i]:m==='walk'?[84+sw*12,92+sw*12]:[84+b,92];
  armF(84,56+b,FA[0],FA[1],true);
}
// 防化尸（普通怪）
function drHazmat(p,f,m,i){// 参考图：黄色防化兜帽+生化标志、黑色防毒面具+红色圆眼、前置滤罐、带血破防化服、迷彩背包+红色毒罐、深灰手套
  const Y0='#5e4c14',Y1='#94802a',Y2='#bea53e',Y3='#dcc66a',BL='#7a2a1a',BL2='#9a3a22',M0='#141618',M1='#2a2d30',M2='#464a4e',GL='#3a3c3e',GL2='#5a5c5e',RE='#ff3a2a';
  hum(p,f,m,i,{lb:['#7a6a22','#5e4c14','#2a2620','#16130f'],lf:['#94802a','#6e5a1a','#36302a','#1e1a14'],
    pre:c=>{const cx=c.cx,ty=c.ty;
      // 迷彩背包 + 红色毒罐
      p('#1c1e16',cx-14,ty-6,10,15);p('#4e5a36',cx-13,ty-5,8,13);p('#6a5a36',cx-12,ty-3,3,3);p('#3a4426',cx-9,ty+1,3,4);p('#6e7a4a',cx-13,ty-5,8,1);p('#7a3a2a',cx-11,ty+4,2,2);
      p('#1c1210',cx-16,ty-11,7,8);p('#8a3424',cx-15,ty-10,5,6);p('#b04a32',cx-15,ty-10,2,6);p('#5a2014',cx-15,ty-5,5,1);p('#6a6e72',cx-14,ty-12,3,2);
      const h=arm(p,cx-1,c.sh,c.m==='walk'?50+c.sw*15:60,7,Y0,Y0,GL);p(GL2,h.x-1,h.y-1,2,1);},
    body:c=>{const cx=c.cx,ty=c.ty;for(let r=0;r<c.th+1;r++){const o=r<2?1:0;p(Y1,cx-6+o,ty+r,13-o,1);p(Y0,cx-6+o,ty+r,2,1);}
      p(Y2,cx+2,ty+2,3,c.th-3);p(Y3,cx+2,ty+2,1,3);p(M1,cx-6,ty+5,13,2);p(M2,cx+1,ty+5,2,2);
      p(BL,cx-3,ty+2,3,2);p(BL2,cx-3,ty+2,1,1);p(BL,cx+3,ty+8,2,3);p(BL,cx-5,ty+9,2,2);
      for(const x of [-5,-1,4])p(Y0,cx+x,ty+c.th,2,2);p('#2a2420',cx-5,35,11,1);},
    head:c=>{const hx=c.cx+3+(c.m==='atk'&&c.i>0&&c.i<3?2:0),hy=c.hy;
      // 防化兜帽（顶部圆角）
      p(Y1,hx-9,hy+1,18,14);for(let r=0;r<3;r++)p(Y1,hx-9+(3-r),hy-2+r,18-(3-r)*2,1);p(Y1,hx-5,hy-3,10,1);
      p(Y0,hx-9,hy+3,2,12);p(Y2,hx-5,hy-2,9,2);p(Y3,hx-3,hy-2,4,1);p(Y0,hx-8,hy+13,16,2);
      // 生化标志
      p('#3a3010',hx-3,hy+1,1,1);p('#3a3010',hx-1,hy,2,1);p('#3a3010',hx+2,hy+1,1,1);p('#3a3010',hx-1,hy+2,2,1);
      // 防毒面具 + 红色圆眼
      p(M0,hx-3,hy+3,11,11);p(M1,hx-2,hy+4,9,9);p(M2,hx-2,hy+4,9,1);
      for(const ex of [hx-1,hx+4]){p(M0,ex-1,hy+5,4,4);p(RE,ex,hy+6,2,2);p('#ffb0a0',ex,hy+6,1,1);}
      // 前置滤罐
      disc(p,M0,hx+6,hy+11,3);disc(p,M2,hx+6,hy+11,2);p(M0,hx+5,hy+10,1,1);p(M0,hx+7,hy+11,1,1);p(M0,hx+6,hy+12,1,1);p(GL2,hx+5,hy+9,2,1);
      p(BL,hx-8,hy+7,2,3);},
    post:c=>{const h=arm(p,c.cx+2,c.sh,c.m==='atk'?[-40,0,25,40][c.i]:c.m==='walk'?35-c.sw*15:45,7,Y1,Y2,GL);p(GL,h.x-2,h.y-2,5,5);p(GL2,h.x-1,h.y-2,3,1);p(M0,h.x+1,h.y+1,2,1);}});}
// 矿工爬尸（普通怪）
function drMiner(p,f,m,i){// 参考图：绿皮爬行丧尸、灰色头盔+青色头灯、破烂灰白工装+青色条纹、背后氧气背包+软管、黄白眼、张嘴
  const S0='#34502a',S1='#5a843e',S2='#7ea85a',S3='#a2c47e',H0='#24282c',H1='#464c52',H2='#6a7076',H3='#8e949a',C0='#1a6a72',C1='#46e0e8',C2='#d0fcff',U0='#4a4e4c',U1='#8a8e8a',U2='#b8bcb6';
  const ph=m==='walk'?i:0,lun=m==='atk'?[-2,4,3,1][i]:0,b=m==='idle'?[0,0,1,1][i]:0;
  const armD=OW((sx,sy,k,c0,c1)=>{const ex=sx+5+[3,0,-2,0][(ph+k)%4],ey=sy-3+[0,1,0,-1][(ph+k)%4],hx=sx+11+[4,1,-1,1][(ph+k)%4]+lun,hy=31;
    ln(p,c0,sx,sy,ex,ey,4);ln(p,c1,ex,ey,hx,hy,4);p(c1,hx-1,hy-1,5,2);p(S3,hx+3,hy,2,1);p(S3,hx+3,hy-1,1,1);});
  armD(22+lun,23-b,2,U0,S0);
  // 背后圆柱氧气瓶 + 软管
  p('#16181a',8,14-b,13,8);p(H1,9,15-b,11,6);p(H2,9,15-b,11,1);p(H0,9,20-b,11,1);p(C1,11,17-b,2,2);p(C2,11,17-b,1,1);p(H3,19,15-b,1,5);ln(p,'#2a2e30',20,16-b,27,20-b,2);
  // 身体（破烂灰白工装 + 青色条纹）
  for(let x=4;x<=29;x++){const h=Math.round(6+3*Math.sin((x-4)/25*Math.PI));p(U1,x+Math.round(lun*.5),31-h-b,1,h);p(U0,x+Math.round(lun*.5),31-b-1,1,1);}
  p(U2,9,23-b,12,2);p(C1,13,26-b,9,1);p(C0,13,27-b,9,1);p(S1,5,26-b,4,3);p(U0,19,27-b,1,4);p('#3a3028',4,29-b,8,2);p('#7a2a1a',16,24-b,2,2);
  // 大头 + 矿盔 + 头灯
  const hx=34+lun,hy=10-b+(m==='atk'?[1,-2,-1,0][i]:0);
  p(S1,hx-7,hy+2,15,14);p(S1,hx-6,hy+16,13,1);p(S0,hx-7,hy+3,2,12);p(S2,hx+4,hy+4,3,8);p(S3,hx+5,hy+4,1,3);
  p(H0,hx-9,hy-4,17,7);p(H1,hx-8,hy-3,15,5);p(H2,hx-7,hy-3,12,1);p(H3,hx-5,hy-3,4,1);p(H0,hx-10,hy+2,20,2);p(H2,hx-9,hy+2,18,1);
  disc(p,H0,hx+5,hy-1,3);disc(p,C0,hx+5,hy-1,2);p(C1,hx+4,hy-2,3,2);p(C2,hx+4,hy-2,1,1);
  p('#14100c',hx-3,hy+6,4,4);p('#e8e0a0',hx-2,hy+7,2,2);p('#ffffff',hx-2,hy+7,1,1);p('#14100c',hx+3,hy+6,4,4);p('#e8e0a0',hx+4,hy+7,2,2);
  const op=m==='atk'&&i>=1&&i<=2;p('#2a0a08',hx-2,hy+11,9,op?5:4);p('#a83a2a',hx-1,hy+13+(op?1:0),6,1);for(let k=0;k<4;k++)p('#d8d0a8',hx-1+k*2,hy+11,1,1);p(S0,hx-4,hy+3,2,1);
  armD(25+lun,25-b,0,U1,S1);
}
// 毒罐重甲尸（精英）
function drToxic(p,f,m,i){// 参考图：黑色重甲丧尸、绿色目镜头盔、防毒面具、背后巨型绿色毒液罐、滴落绿液、灰绿色爪
  const A0='#121416',A1='#26292c',A2='#3e4246',A3='#5a5f64',G0='#2a6a10',G1='#58c020',G2='#9cf04a',G3='#e0ffb0',SK='#7a8a6a',SK0='#56644a';
  const glo=[0,1,1,0][i];
  hum(p,f,m,i,{lb:[A2,A1,'#22201c',A0],lf:[A3,A2,'#2e2a24',A1],
    pre:c=>{const cx=c.cx,ty=c.ty;
      // 背后巨型毒液罐
      p(A0,cx-15,ty-14,12,20);p(A0,cx-14,ty-15,10,1);p(A0,cx-14,ty+6,10,1);p(A2,cx-14,ty-15,10,3);p(A3,cx-13,ty-15,8,1);p(A2,cx-14,ty+4,10,3);
      p(G0,cx-14,ty-12,10,16);p(G1,cx-13,ty-11+glo,8,14-glo);p(G2,cx-13,ty-11+glo,2,13-glo);p(G3,cx-12,ty-10+glo,1,4);p(G0,cx-6,ty-11,1,14);
      p(A3,cx-11,ty-18,4,3);p(A1,cx-10,ty-19,2,1);ln(p,A1,cx-3,ty-8,cx+2,ty-4,2);
      p(G1,cx-13,ty+7,1,3);p(G2,cx-13,ty+10,1,1);
      const h=arm(p,cx-1,c.sh,c.m==='walk'?50+c.sw*15:60,7,A1,A1,SK0);p(SK,h.x-1,h.y,2,1);},
    body:c=>{const cx=c.cx,ty=c.ty;p(A1,cx-7,ty,15,c.th+1);p(A0,cx-7,ty,2,c.th+1);p(A2,cx-4,ty+1,9,4);p(A3,cx-4,ty+1,9,1);p(A2,cx-4,ty+6,9,3);
      p(G1,cx-1,ty+2,3,1);p(G1,cx+1,ty+5,1,4);p(G2,cx+1,ty+9,1,1);p(G0,cx+5,ty+3,1,5);for(const x of [-6,-2,3])p(A0,cx+x,ty+c.th,2,2);p('#1a1a18',cx-6,35,13,1);},
    head:c=>{const hx=c.cx+3+(c.m==='atk'&&c.i>0&&c.i<3?2:0),hy=c.hy;
      p(A0,hx-8,hy,17,14);p(A0,hx-7,hy-1,15,1);p(A0,hx-6,hy-2,13,1);p(A0,hx-4,hy-3,9,1);p(A1,hx-7,hy,15,13);p(A1,hx-6,hy-1,13,1);p(A1,hx-4,hy-2,9,1);p(A2,hx-5,hy-1,11,2);p(A3,hx-3,hy-2,5,1);
      p(A0,hx-6,hy+3,15,4);p(G1,hx-5,hy+4,13,2);p(G3,hx-4,hy+4,4,1);p(G2,hx+5,hy+4,2,1);
      p(A0,hx-1,hy+8,10,6);p(A2,hx,hy+9,8,4);disc(p,A0,hx+3,hy+12,2);disc(p,A3,hx+3,hy+12,1);p(G1,hx+7,hy+12,2,3);p(G2,hx+8,hy+15,1,2);
      p(A3,hx-8,hy+5,2,4);},
    post:c=>{const h=arm(p,c.cx+2,c.sh,c.m==='atk'?[-40,0,25,40][c.i]:c.m==='walk'?35-c.sw*15:45,7,A2,A3,SK);p(SK,h.x-2,h.y-2,5,5);p(SK0,h.x-2,h.y+2,5,1);p('#d8d0a8',h.x+2,h.y-2,1,1);p('#d8d0a8',h.x+2,h.y+1,1,1);p(G1,h.x-1,h.y+3,1,3);p(G2,h.x-1,h.y+6,1,1);}});}
// 钢颅巨魔（Boss）
function drOgre(p,f,m,i){// 参考图：绿皮巨魔、铆钉钢盔+红眼、獠牙、前肩巨型钢护肩+红色三角标、锁链、背上骨刺、缠绷带的前臂+铁护腕、深灰破裤
  const F0='#34452a',F1='#5a7046',F2='#7c9260',ST0='#3a3e44',ST1='#6a7078',ST2='#9aa0a8',ST3='#c4cad0',RD='#c03a2a',BN='#d8d0bc',BN0='#a89e88',PA0='#2a2e34',PA='#40454c',PA2='#585e66',BE='#4a3220',BE2='#6a4a30',CH='#7a7e84',BD='#b8ae98';
  let b=0,fb=0,ff=0,lb=0,lf=0,sw=0;
  if(m==='walk'){b=[1,0,1,0][i];sw=[1,0,-1,0][i];const Wk=[[-6,6,0,0],[0,0,4,0],[6,-6,0,0],[0,0,0,4]][i];fb=Wk[0];ff=Wk[1];lb=Wk[2];lf=Wk[3];}
  else if(m==='idle')b=[0,1,2,1][i];else b=[-2,3,4,1][i];
  const legS=OW((x,off,lift,c0,c1)=>{const hip=96+b,knee=116-lift*.5,foot=138-lift;
    cap(p,c0,x,hip,x+off*.5,knee,14,10);cap(p,c1,x-5,hip,x+off*.5-4,knee,4,3);cap(p,c0,x+off*.5,knee,x+off,foot-12,10,10);
    p(PA0,x+off*.5-7,knee-2,7,6);p(c1,x+off*.5-6,knee-1,5,4);
    cap(p,F0,x+off-7,foot-6,x+off+9,foot-5,7,6);cap(p,F1,x+off-6,foot-8,x+off+8,foot-7,3,2);for(let k=0;k<3;k++)p(BN,x+off+8+k*3,foot-2,2,2);});
  const armF=OW((sx,sy,a1,a2,front)=>{const ex=sx+Math.cos(a1*D2R)*24,ey=sy+Math.sin(a1*D2R)*24,hx=ex+Math.cos(a2*D2R)*22,hy=ey+Math.sin(a2*D2R)*22;
    cap(p,F0,sx,sy,ex,ey,13,10);cap(p,front?F1:F0,sx-1,sy-1,ex-1,ey-1,11,8);if(front)cap(p,F2,sx+1,sy-3,ex+1,ey-3,4,2);
    cap(p,F0,ex,ey,hx,hy,10,10);cap(p,front?F1:F0,ex-1,ey-1,hx-1,hy-1,8,8);
    if(front){for(let k=1;k<4;k++){const t=k/4.5,bx=ex+(hx-ex)*t,by=ey+(hy-ey)*t;disc(p,BD,bx,by,8);disc(p,BN,bx-1,by-2,4);}
      const wx=ex+(hx-ex)*.78,wy=ey+(hy-ey)*.78;disc(p,ST0,wx,wy,10);disc(p,ST1,wx,wy,9);disc(p,ST2,wx-2,wy-3,4);for(let k=0;k<4;k++)p(ST3,wx-6+k*4,wy-1,1,1);}
    disc(p,F0,hx,hy,11);disc(p,front?F1:F0,hx-1,hy-1,9);if(front)disc(p,F2,hx-3,hy-4,4);
    const ux=Math.cos(a2*D2R),uy=Math.sin(a2*D2R);for(let k=-1;k<=1;k++){const cx2=hx+ux*9-uy*k*5,cy2=hy+uy*9+ux*k*5;p(F0,cx2-2,cy2-2,4,4);p(BN0,cx2-1,cy2-1,2,2);}});
  // 后臂 + 后腿
  const BA=m==='atk'?[[-60,-40],[70,80],[80,95],[85,95]][i]:m==='walk'?[95-sw*14,100-sw*14]:[96+b,102];
  armF(42,54+b,BA[0],BA[1],false);
  legS(48,fb,lb,PA0,PA);
  // 背上骨刺
  for(let k=0;k<5;k++){const bx=26+k*9,by=40-Math.sin(k/4*Math.PI)*6+b,a=(-150+k*18)*D2R,L=14+(k%2)*6,tx=bx+Math.cos(a)*L,ty=by+Math.sin(a)*L;
    ln(p,'#5a5040',bx,by,tx,ty,6);ln(p,BN0,bx,by,tx,ty,4);ln(p,BN,bx,by-1,tx,ty-1,2);disc(p,BN0,tx,ty,3);disc(p,BN,tx-1,ty-1,2);}
  // 躯干：宽背、大肚
  for(let y=36;y<=98;y++){const t=(y-36)/62,w=Math.round(y<46?22+Math.sqrt(Math.max(0,(y-36)/10))*14:36-t*6+Math.sin(t*Math.PI)*6),c=Math.round(62+(98-y)*.1);
    p(F1,c-w,y+b,w*2,1);p(F0,c-w,y+b,Math.round(w*.35),1);if(y<86)p(F2,c+Math.round(w*.1),y+b,Math.round(w*.5),1);}
  for(const [x,y] of [[52,62],[70,74],[46,82]]){p('#5a1a12',x,y+b,4,3);p('#8a2a1a',x,y+b,2,1);}
  // 斜挎锁链 + 皮带
  for(let k=0;k<9;k++){const x=40+k*5,y=50+k*4.5+b;p('#1a1c1e',x-1,y-1,5,4);p(CH,x,y,3,2);p(ST3,x,y,1,1);}
  p(BE,32,92+b,62,7);p(BE2,33,93+b,60,2);p(ST1,60,91+b,10,8);p(ST3,62,93+b,6,4);p(ST0,63,94+b,4,2);
  // 后肩巨型钢护肩 + 红色三角标（盖在后肩上）
  const sx=48,sy=48+b;
  for(let y=-16;y<=14;y++){const w=Math.round(20*Math.sqrt(Math.max(0,1-(y/16)**2)));p('#14161a',sx-w-1,sy+y,w*2+2,1);p(ST1,sx-w,sy+y,w*2,1);p(ST0,sx-w,sy+y,Math.round(w*.3),1);if(y<0)p(ST2,sx-Math.round(w*.2),sy+y,Math.round(w*.7),1);}
  p(ST3,sx-4,sy-15,10,1);p(ST0,sx-20,sy+10,40,3);for(const [x,y] of [[-14,-6],[14,-6],[-16,4],[16,4],[0,-12]]){p('#1a1c1e',sx+x,sy+y,3,3);p(ST3,sx+x,sy+y,2,2);}
  poly(p,'#2a0a08',[[sx-1,sy-9],[sx+9,sy+6],[sx-10,sy+6]]);poly(p,RD,[[sx-1,sy-6],[sx+6,sy+4],[sx-7,sy+4]]);poly(p,ST1,[[sx-1,sy-1],[sx+2,sy+3],[sx-4,sy+3]]);
  // 前腿
  legS(78,ff,lf,PA,PA2);
  // 大头 + 铆钉钢盔
  const hx=94+(m==='atk'?[0,4,4,2][i]:0),hy=42+b+(m==='atk'?[-2,2,3,1][i]:0);
  for(let y=-12;y<=16;y++){const w=Math.round(17*Math.sqrt(Math.max(0,1-(y/16.5)**2)));p(F1,hx-w,hy+y,w*2,1);p(F0,hx-w,hy+y,Math.round(w*.35),1);}
  for(let y=-21;y<=-2;y++){const w=Math.round(20*Math.sqrt(Math.max(0,1-((y+2)/19)**2)));p(ST1,hx-w,hy+y,w*2,1);p(ST0,hx-w,hy+y,Math.round(w*.3),1);if(y<-8)p(ST2,hx-Math.round(w*.1),hy+y,Math.round(w*.5),1);}
  p(ST3,hx+2,hy-18,7,1);p(ST0,hx-20,hy-2,40,3);p(ST2,hx-19,hy-2,38,1);
  for(let k=0;k<6;k++){const rx=hx-14+k*6;p('#1a1c1e',rx,hy-7,3,3);p(ST3,rx,hy-7,2,2);}
  p('#140a06',hx+2,hy+1,13,5);p('#ff3a3a',hx+4,hy+2,3,2);p('#ff3a3a',hx+10,hy+2,3,2);p(m==='atk'?'#ffffff':'#ffd0c0',hx+4,hy+2,1,1);p(m==='atk'?'#ffffff':'#ffd0c0',hx+10,hy+2,1,1);
  const op=m==='atk'&&(i===1||i===2)?3:0;
  p(F0,hx+1,hy+7,17,9+op);p('#2a0606',hx+3,hy+9,13,4+op);for(let k=0;k<4;k++){p(BN,hx+4+k*3,hy+9,2,2);p(BN,hx+4+k*3,hy+11+op,2,2);}p(BN,hx+2,hy+12+op,2,4);p(BN,hx+15,hy+12+op,2,4);
  // 前臂
  const FA=m==='atk'?[[-130,-110],[-10,20],[40,70],[70,85]][i]:m==='walk'?[84+sw*12,92+sw*12]:[84+b,92];
  armF(80,60+b,FA[0],FA[1],true);

}
// ====== 帧组装 ======
const IDLE_P=[0,0,1,1].map(b=>({fb:-1,ff:1,lb:0,lf:0,bob:b,sw:0}));
const WALK_P=[{fb:-3,ff:3,lb:0,lf:0,bob:0,sw:1},{fb:0,ff:0,lb:2,lf:0,bob:-1,sw:0},{fb:3,ff:-3,lb:0,lf:0,bob:0,sw:-1},{fb:0,ff:0,lb:0,lf:2,bob:-1,sw:0}];
const CHEER_P=[0,-1,-2,-1].map(b=>({fb:-1,ff:1,lb:0,lf:0,bob:b,sw:0}));
const ATK_P={fb:-2,ff:2,lb:0,lf:0,bob:0,sw:0};
function frames(w,h,ox,oy,ax,ay,draw,walk=WALK_P,walkMode='walk',opt){
  const F=(f,m,i)=>{let c=mk(w,h,ox,oy,p=>draw(p,f,m,i));if(opt&&opt.ic)PF_inner(c,opt.ic);
    if(opt&&opt.hi){const R=opt.hi,c0=c;c=hiOf(c,R);PF_free(c0);if(opt.hd){const x=c.getContext('2d');
      opt.hd((col,X,Y,Wd=1,Ht=1)=>{x.fillStyle=col;x.fillRect(Math.round((X+ox)*R),Math.round((Y+oy)*R),Math.max(1,Math.round(Wd*R)),Math.max(1,Math.round(Ht*R)));},f,m,i);}}
    const o={c,w:whiteOf(c)};if(opt&&opt.mg)o.g=tint(c,'#8dff52');return o;};
  return{ax,ay,idle:IDLE_P.map((f,i)=>F(f,'idle',i)),walk:walk.map((f,i)=>F(f,walkMode,i)),atk:[0,1,2,3].map(i=>F(ATK_P,'atk',i)),cheer:opt&&opt.ch?CHEER_P.map((f,i)=>F(f,'cheer',i)):null};
}
let SPR=null;
const KEEP_SPR={rat:1,runner:1,crawler:1,beetle:1,spitter:1,brute:1,king:1,crow:1,chick3:1,goose3:1,rabbit3:1,cow3:1,chick2:1,rabbit2:1,chick1:1,goose1:1,rabbit1:1,cow1:1};
function sealSet(SP){for(const fr of ['idle','walk','atk','cheer'])if(SP[fr])for(const f of SP[fr]){PF_seal(f.c);PF_seal(f.w);if(f.g)PF_seal(f.g);}}
function sprDone(k){if(!KEEP_SPR[k])sealSet(SPR[k]);}
function initSPR(){SPR={};
  SPR.chick1=frames(52,52,6,6,23,50,drScav1,WALK_P,'walk',{ch:1});sprDone('chick1');
  SPR.chick2=frames(52,52,6,6,23,50,drScav2,WALK_P,'walk',{ch:1});SPR.chick2.sc=1.055;sprDone('chick2');// 整体等比放大约 2 像素
  SPR.chick3=frames(52,52,6,6,23,50,drScav3,WALK_P,'walk',{ch:1});sprDone('chick3');
  SPR.goose1=frames(52,52,6,6,23,50,drShield1,WALK_P,'walk',{ch:1});sprDone('goose1');
  SPR.goose2=frames(52,52,6,6,23,50,drShield2,WALK_P,'walk',{ch:1});sprDone('goose2');
  SPR.goose3=frames(52,52,6,6,23,50,drShield3,WALK_P,'walk',{ch:1});sprDone('goose3');
  SPR.rabbit1=frames(52,52,6,6,23,50,drGun1,WALK_P,'walk',{ch:1});sprDone('rabbit1');
  SPR.rabbit2=frames(52,52,6,6,23,50,drGun2,WALK_P,'walk',{ch:1});sprDone('rabbit2');
  SPR.rabbit3=frames(52,52,6,6,23,50,drGun3,WALK_P,'walk',{ch:1});sprDone('rabbit3');
  SPR.cow1=frames(72,52,6,6,31,49,drCar1,WALK_P,'walk',null);sprDone('cow1');
  SPR.cow2=frames(72,52,6,6,33,49,drCar2,WALK_P,'walk',null);sprDone('cow2');
  SPR.cow3=frames(98,62,6,12,36,57,drCar3,WALK_P,'walk',null);sprDone('cow3');
  SPR.rat=frames(52,52,6,6,23,50,drZomb,WALK_P,'walk',{mg:1,ic:26});sprDone('rat');
  SPR.beetle=frames(68,56,6,6,28,50,drBloat,WALK_P,'walk',{mg:1,ic:26});SPR.beetle.sc=1.22;sprDone('beetle');
  SPR.crow=frames(64,48,6,8,30,38,drVult,IDLE_P,'idle',{mg:1,ic:26});sprDone('crow');
  SPR.king=frames(170,176,12,22,79,162,drBoss,WALK_P,'walk',{ic:26});sprDone('king');
  SPR.runner=frames(52,52,6,6,23,50,drRunner,WALK_P,'walk',{mg:1,ic:26});sprDone('runner');
  SPR.crawler=frames(56,40,6,6,30,38,drCrawl,WALK_P,'walk',{mg:1,ic:26});sprDone('crawler');
  SPR.spitter=frames(52,52,6,6,23,50,drSpit,WALK_P,'walk',{mg:1,ic:26});sprDone('spitter');
  SPR.brute=frames(70,58,6,6,30,52,drBrute,WALK_P,'walk',{mg:1,ic:26});SPR.brute.sc=1.22;sprDone('brute');
  SPR.miner=frames(60,42,8,8,32,40,drMiner,WALK_P,'walk',{mg:1,ic:26});sprDone('miner');
  SPR.hazmat=frames(52,52,6,6,23,50,drHazmat,WALK_P,'walk',{mg:1,ic:26});sprDone('hazmat');
  SPR.toxic=frames(58,60,8,12,25,56,drToxic,WALK_P,'walk',{mg:1,ic:26});SPR.toxic.sc=1.12;sprDone('toxic');
  SPR.ogre=frames(160,172,12,22,74,160,drOgre,WALK_P,'walk',{ic:26});sprDone('ogre');
}
const TM=[.85,1.15,2.5],TS=[1,.86,.74],MZ=[[15.5,12],[13.5,11.5],[17.5,20]].map(a=>[a[0]*SC,a[1]*SC]);
const ANIM={
  chick:{dur:.34,hit:.14,stride:7.5,br:3,sh:10},
  goose:{dur:.42,hit:.18,stride:7.5,br:2.5,sh:12},
  rabbit:{dur:.3,hit:.02,stride:7.5,br:3,sh:10},
  cow:{dur:.45,hit:.18,stride:9,br:12,sh:26},
  rat:{dur:.42,hit:.2,stride:6,br:2.5,sh:10},
  beetle:{dur:.46,hit:.22,stride:4.5,br:3,sh:26},
  crow:{dur:.36,hit:.14,stride:1,br:8,sh:12,hover:true},
  king:{dur:.9,hit:.5,stride:3.75,br:2,sh:46},
  runner:{dur:.3,hit:.12,stride:9,br:4,sh:10},crawler:{dur:.4,hit:.2,stride:5,br:2,sh:18},spitter:{dur:.6,hit:.32,stride:6,br:2.5,sh:12},brute:{dur:.55,hit:.28,stride:6,br:2,sh:29},
  miner:{dur:.4,hit:.2,stride:5,br:2,sh:18},hazmat:{dur:.42,hit:.2,stride:6,br:2.5,sh:10},toxic:{dur:.55,hit:.28,stride:6,br:2,sh:16},ogre:{dur:.9,hit:.5,stride:3.75,br:2,sh:46},
};

// ====== 营房（4 种 × 3 级，结构层次复杂，带少量废土痕迹）======
const H_RUST=['#4a2210','#6a3218','#8a4620','#a85e2e'],H_STEEL=['#3a342e','#5a524a','#7a7066','#9a9086'],H_WOOD=['#3a2414','#5a3a20','#7a5230','#9a6c42'];
function hCorr(p,x,y,w,h,P){p(P[1],x,y,w,h);for(let k=0;k<w;k+=3){p(P[0],x+k,y,1,h);p(P[2],x+k+1,y,1,h);}p(P[3],x,y,w,1);}
function hPlank(p,x,y,w,h,P){for(let k=0;k<w;k+=4){p(P[1+((k/4|0)%2)],x+k,y,Math.min(4,w-k),h);p(P[0],x+k,y,1,h);p('#b0a080',x+k+2,y+1,1,1);p('#b0a080',x+k+2,y+h-2,1,1);}}
function hTire(p,cx,cy,r){disc(p,'#14110e',cx,cy,r);disc(p,'#2a2420',cx,cy,r-1);disc(p,'#3a342e',cx-1,cy-1,Math.max(1,r-3));disc(p,'#14110e',cx,cy,Math.max(1,r-3));}
function hDrum(p,x,y,h,c0,c1){p(c0,x,y,8,h);p(c1,x+1,y,2,h);p('#14110e',x,y+3,8,1);p('#14110e',x,y+h-4,8,1);p(c1,x,y,8,1);}
function hSkull(p,x,y){p('#14161a',x,y,5,5);p('#e8c040',x+1,y+1,3,3);p('#14161a',x+2,y+1,1,2);p('#14161a',x+2,y+3,1,1);}
function hFire(p,x,y,bl){p('#ff6a1a',x,y+2,5,3);for(const [a,b2,c,d] of (bl?[[1,0,3,3],[0,1,1,2],[3,-1,1,2]]:[[0,-1,4,3],[3,0,1,2],[1,-2,1,2]]))p('#ffb040',x+a,y+b2,c,d);p('#fff0a0',x+2,y+2,1,1);}
function hBrazier(p,x,y,bl){p('#454a52',x+3,y+3,1,10);p('#2a2e34',x+1,y+1,5,3);p('#6e747c',x+1,y+1,5,1);p(bl?'#fff0a0':'#e8a040',x+2,y+3,3,2);p('#2a2e34',x+1,y+12,5,1);}
function hSpikes(p,x,y,n,dx,col='#c8c8c0'){for(let k=0;k<n;k++)ln(p,col,x+k*dx,y,x+k*dx+1,y-4,1);}
function hFlag(p,x,y,bl,c){p('#5a524a',x,y,1,16);for(const [a,b2,cw,d] of (bl?[[1,0,9,3],[1,3,7,3]]:[[1,0,8,3],[1,3,9,3]]))p(c,x+a,y+b2,cw,d);}
function hBags(p,x,y,w){for(let i=0;i<w;i+=9){p('#2e2618',x+i,y,9,7);p('#8a7a5a',x+i+1,y+1,7,5);p('#a8987a',x+i+2,y+1,4,1);}}
// 拾荒营：铁皮主棚 + 木板偏棚 → 高脚二层 → 瞭望巢与骷髅旗
function hutScrap(p,lv,bl,op){
  if(lv>=3){for(const xx of [22,34])p(H_WOOD[0],xx,13,2,8);
    hPlank(p,17,7,24,6,H_WOOD);hSpikes(p,17,7,8,3);hFlag(p,41,-4,bl,'#c0602e');hSkull(p,44,2);
    ln(p,'#6a5a3a',6,24,41,2,1);for(let k=0;k<4;k++)p(['#c0602e','#e8c040','#3e5468','#9aa2aa'][k],10+k*7,20-k*4,3,3);}
  if(lv>=2){hCorr(p,14,20,26,14,H_STEEL);p('#14110e',14,33,26,1);p('#3e5468',16,22,8,6);p('#56708a',16,22,8,1);
    for(let x=12;x<44;x++){const y=19-Math.round((x-12)*4/32);p('#6a6058',x,y,1,3);p('#9a9086',x,y,1,1);}
    p('#1a140e',28,24,8,5);p(bl?'#ffb040':'#d88030',29,25,6,3);p('#1a140e',32,25,1,3);
    for(const x of [16,37])p(H_WOOD[1],x,33,2,4);
    hDrum(p,54,36,12,'#6a3218','#a85e2e');
    p(H_WOOD[2],44,24,1,24);p(H_WOOD[2],48,24,1,24);for(let y=26;y<48;y+=3)p(H_WOOD[2],44,y,5,1);}
  hCorr(p,10,36,34,38,H_STEEL);p('#6a3218',12,62,8,8);p('#8a4620',30,40,6,5);
  for(let k=0;k<4;k++)p(['#5a524a','#3e5468','#7a6e40','#6a3218'][k],12+k*8,44+(k%2)*10,7,8);
  for(let k=0;k<4;k++){p('#c8c8c0',13+k*8,45+(k%2)*10,1,1);p('#c8c8c0',17+k*8,50+(k%2)*10,1,1);}
  for(let x=7;x<47;x++){const y=37-Math.round((x-7)*5/40);p('#5a524a',x,y,1,4);p('#9a9086',x,y,1,1);p('#2a2420',x,y+3,1,1);}
  hTire(p,16,33,3);hTire(p,32,31,3);
  p('#3a342e',38,20,3,14);p('#5a524a',38,20,1,14);p('#1a140e',37,19,5,2);p(bl?'#8a8076':'#6a6058',36+(bl?1:0),13-(bl?2:0),5,4);p('#6a6058',38,9-(bl?1:0),3,3);
  const dx=20;
  if(op){p('#1a0e08',dx,52,12,22);p('#d88030',dx+1,64,10,10);p('#ffb040',dx+3,68,6,6);p('#fff0a0',dx+5,70,2,3);}
  else{p('#7a2a18',dx,52,12,22);p('#a84a2a',dx,52,1,22);p('#1e2a2e',dx+2,54,8,7);ln(p,'#6a8a8a',dx+3,55,dx+8,60,1);p('#c8c8c0',dx+9,64,2,1);p('#4a1a0e',dx+5,68,4,3);}
  p('#14110e',dx-1,51,14,1);
  p('#1a140e',33,43,9,8);p(bl?'#ffb040':'#d88030',34,44,7,6);ln(p,H_WOOD[2],33,43,42,51,2);ln(p,H_WOOD[2],42,43,33,51,2);
  hPlank(p,44,50,22,24,H_WOOD);
  poly(p,'#6a5a3a',[[42,47],[68,51],[68,54],[42,50]]);p('#8a7a52',42,47,26,1);for(let k=0;k<4;k++)p('#4a3e28',46+k*6,49+k,2,2);
  p('#5a524a',66,51,1,23);
  p('#3a342e',58,54,1,4);p(bl?'#ffd070':'#c88a2a',57,58,3,3);
  hTire(p,4,70,4);hTire(p,5,63,4);ln(p,'#7a7066',0,74,10,58,2);p('#a85e2e',2,55,4,3);
  p('#e8c040',12,40,6,2);p('#14161a',14,40,2,2);
  if(lv>=3){hBrazier(p,0,38,bl);hBrazier(p,66,36,bl);p('#9a9086',10,59,34,3);p('#c8c8c0',10,59,34,1);for(let x=12;x<44;x+=6)p('#3a342e',x,60,1,1);}
}
// 盾卫营：锈集装箱 + 车门盾墙 → 蓝色二层集装箱 → 轮胎塔楼、火盆、骷髅图腾
function hutBunker(p,lv,bl,op){
  const CT=['#4a3a2a','#6a5a44','#857258','#a08c6e'],CB=['#1e2a36','#2e3e4e','#3e5468','#56708a'];
  if(lv>=3){for(let k=0;k<4;k++){p('#14110e',54,6+k*5,16,5);p('#2a2420',55,7+k*5,14,3);p('#3e3832',56,7+k*5,12,1);}
    hBrazier(p,59,-8,bl);p('#9aa2aa',8,0,1,24);p(bl?'#ff3a3a':'#5a1a1a',7,-1,3,2);ln(p,'#6e747c',5,6,12,6,1);ln(p,'#6e747c',6,10,11,10,1);
    hSpikes(p,14,24,10,4);}
  if(lv>=2){hCorr(p,12,24,44,22,CB);p(CB[0],12,44,44,2);
    for(const x of [18,30,42])p('#0e1014',x,30,7,2);
    p('#e8c040',36,35,12,5);p('#14161a',38,36,2,3);p('#14161a',42,36,3,1);p('#14161a',43,37,1,2);
    p(H_WOOD[2],58,26,1,22);p(H_WOOD[2],62,26,1,22);for(let y=28;y<48;y+=3)p(H_WOOD[2],58,y,5,1);
    hTire(p,18,21,3);hTire(p,26,21,3);hTire(p,22,17,3);}
  hCorr(p,2,46,62,28,CT);p(CT[0],2,72,62,2);p(CT[3],2,46,62,1);
  for(let k=0;k<5;k++)p('#5a2a14',6+k*12,52+(k%2)*8,4,3);
  const dx=44;
  if(op){p('#0e0a08',dx,50,18,24);p('#d88030',dx+2,66,14,8);p('#0a0c0e',dx+7,56,4,14);}
  else{p(CT[1],dx,50,18,24);p('#14110e',dx+9,50,1,24);for(const x of [dx+3,dx+6,dx+12,dx+15])p(CT[0],x,50,1,24);p('#c8c8c0',dx+7,58,1,8);p('#c8c8c0',dx+11,58,1,8);p('#8a8076',dx+5,61,10,1);}
  p('#14110e',dx-1,49,20,1);
  for(const sx of [5,18,31]){p('#14110e',sx-1,51,11,15);p('#56616e',sx,52,9,13);p('#7a8794',sx,52,1,13);p('#8fb8c8',sx+2,53,5,4);p('#d0fcff',sx+3,53,1,2);for(let k=0;k<4;k+=2){p('#e8c040',sx+1,60+k,7,1);p('#14161a',sx+1,61+k,7,1);}}
  // 科幻：墙顶能量导管、门框指示灯、屋顶护盾发生器
  p('#14161a',2,47,62,3);for(let x=4;x<62;x+=8)p(bl?'#46e0e8':'#2a9aa4',x,48,5,2);
  p('#14161a',dx-3,52,2,20);p(op?'#8ef04a':'#46e0e8',dx-3,54,2,4);p(op?'#8ef04a':'#46e0e8',dx-3,62,2,4);
  if(lv===1){p('#2a2e34',26,38,3,9);p('#14161a',24,36,7,3);p(bl?'#b8fbff':'#46e0e8',26,33,3,3);}
  else{const gy=lv>=3?8:16,gx=lv>=3?26:30;p('#14161a',gx-6,gy+10,16,4);p('#3a4048',gx-5,gy+10,14,2);
    disc(p,'#14161a',gx+2,gy+6,6);disc(p,'#1e6a74',gx+2,gy+6,5);disc(p,bl?'#46e0e8':'#2a9aa4',gx+2,gy+5,3);p('#d8ffff',gx,gy+3,2,2);
    if(lv>=3){p('#14161a',gx+1,gy+14,2,10);p('#14161a',gx-9,gy+4,4,4);p('#14161a',gx+9,gy+4,4,4);p(bl?'#b8fbff':'#46e0e8',gx-8,gy+5,2,2);p(bl?'#46e0e8':'#b8fbff',gx+10,gy+5,2,2);}}
  hBags(p,-1,68,44);
}
// 猎枪营：猎人木屋 → 脚手架狙击塔 → 塔顶铁皮尖顶、油灯、伪装网、吊桥
function hutTent(p,lv,bl,op){
  if(lv>=2){const ty=lv>=3?14:26;
    ln(p,H_WOOD[0],48,75,50,ty+4,2);ln(p,H_WOOD[0],70,75,68,ty+4,2);
    for(let y=ty+10;y<72;y+=10){ln(p,H_WOOD[1],49,y,69,y+8,1);ln(p,H_WOOD[1],69,y,49,y+8,1);p(H_WOOD[1],49,y,20,1);}
    p(H_WOOD[2],56,ty+4,1,70-ty);p(H_WOOD[2],60,ty+4,1,70-ty);for(let y=ty+6;y<74;y+=3)p(H_WOOD[2],56,y,5,1);
    hPlank(p,45,ty,28,5,H_WOOD);hCorr(p,46,ty-8,26,8,H_STEEL);p('#0e1014',50,ty-5,7,2);p('#0e1014',62,ty-5,6,2);ln(p,'#2a2622',56,ty-4,68,ty-7,1);
    hBags(p,45,ty-3,28);
    if(lv>=3){poly(p,'#7a7066',[[43,ty-8],[59,ty-19],[75,ty-8]]);p('#9a9086',43,ty-9,32,1);for(let k=0;k<5;k++)p('#5a524a',47+k*6,ty-12+Math.abs(2-k),1,3);
      p('#3a342e',58,ty-23,1,5);p(bl?'#ffd070':'#c88a2a',57,ty-25,3,3);hFlag(p,73,ty-27,bl,'#4f8f34');}}
  hPlank(p,4,46,40,28,H_WOOD);
  poly(p,'#4a423a',[[0,49],[24,32],[48,49]]);poly(p,'#7a7066',[[2,48],[24,34],[24,37],[5,49]]);p('#9a9086',0,49,48,1);
  for(let x=6;x<44;x+=6){const y=49-Math.round((24-Math.abs(24-x))*17/24);p('#3a342e',x,y,1,49-y);}
  if(lv>=3){for(let k=0;k<34;k++){const xx=4+((k*37)%40),top=34+Math.abs(24-xx)*15/24,yy=top+((k*7)%Math.max(1,47-top|0));p(k%2?'#4a5a2a':'#6a7a3a',xx,yy,2,1);}
    ln(p,'#6a5a3a',34,40,50,20,1);ln(p,'#6a5a3a',34,43,50,23,1);for(let k=0;k<5;k++)ln(p,'#5a3a20',36+k*3,41-k*4,36+k*3,44-k*4,1);}
  p('#14161a',19,38,11,6);p('#4f6a34',20,39,9,4);p('#e8c040',23,40,3,2);
  if(op){p('#0e0a06',18,54,12,20);p('#c88a2a',20,66,8,6);p('#ffd070',22,68,3,3);}
  else{hPlank(p,18,54,12,20,['#2a1a0e','#4a2e1a','#5a3a22','#7a5230']);p('#c8c8c0',27,64,1,2);}
  p('#14110e',17,53,14,1);
  for(const x of [6,34]){p('#14161a',x,52,8,6);p(bl?'#ffb040':'#e89040',x+1,53,6,4);p('#14161a',x+4,53,1,4);}
  p('#4a3a1c',2,66,14,8);p('#6a5a2a',3,67,12,1);p('#c8a040',5,70,6,1);
  p('#4a3a1c',32,66,12,8);p('#6a5a2a',33,67,10,1);p('#e8c040',35,70,6,1);
  if(lv>=2){ln(p,'#3a2a1a',8,60,8,52,1);ln(p,'#2a2622',10,60,10,51,1);}
}
// 战车库：人字顶铁皮车库 → 吊机架挂 V8 引擎、油桶 → 镀铬排气管喷火、骷髅扳手招牌、尖刺门楣
function hutHangar(p,lv,bl,op){
  if(lv>=2){ln(p,'#5a524a',52,74,62,14,2);ln(p,'#5a524a',72,74,62,14,2);ln(p,'#7a7066',55,50,69,50,1);
    p('#5a524a',46,12,26,3);p('#9a9086',46,12,26,1);
    for(let y=15;y<30;y+=2)p('#8a8076',50,y,1,1);
    p('#3a3632',45,30,11,8);p('#c8c8c0',46,28,9,2);p('#8a8076',47,26,7,2);p('#1a140e',47,32,7,1);p('#6a6058',44,32,1,4);p('#6a6058',56,32,1,4);
    hDrum(p,64,58,16,'#6a3218','#a85e2e');}
  if(lv>=3){for(const ex of [10,18]){p('#454a52',ex,8,4,22);p('#6e747c',ex,8,1,22);p('#2a2e34',ex-1,7,6,2);p((ex===18?1-bl:bl)?'#8a929a':'#6e747c',ex-1,1-((ex===18?1-bl:bl)?2:0),6,5);}
    hBrazier(p,0,44,bl);}
  hCorr(p,2,36,52,38,H_STEEL);
  for(const [x,y,c] of [[6,54,'#6a3218'],[40,58,'#3e5468'],[46,44,'#7a6e40']])p(c,x,y,6,8);
  poly(p,'#b08420',[[-1,38],[28,22],[57,38]]);poly(p,'#e8c040',[[1,37],[28,24],[28,26],[4,38]]);p('#6a4c10',-1,38,58,2);p('#7a3a1c',12,32,5,2);
  for(let x=4;x<54;x+=6){const y=38-Math.round((28-Math.abs(x-28))*16/29);p('#6a4c10',x,y,1,38-y);}
  if(lv>=3){disc(p,'#14161a',28,29,4);disc(p,'#c8c8c0',28,29,3);disc(p,'#14161a',28,29,1);ln(p,'#c8c8c0',22,33,34,25,1);}
  else{p('#c8a040',24,29,8,4);p('#14110e',26,30,4,2);}
  const dx=8,dw=36,dy=46;
  p('#14110e',dx-2,dy-2,dw+4,30);
  if(op){p('#100c0a',dx,dy,dw,28);p('#d88030',dx,dy,dw,1);p('#6a3a1e',dx+8,dy+12,20,12);p('#b06a38',dx+8,dy+12,20,2);p('#ffd070',dx+24,dy+15,3,3);p('#c8c8c0',dx+27,dy+18,4,4);p('#d8cbb0',dx+22,dy+16,2,2);}
  else{p('#3a4048',dx,dy,dw,28);p('#4e565e',dx,dy,dw,2);p('#2a2e34',dx+dw/2-1,dy,2,24);
    for(const yy of [dy+8,dy+16])p('#2a2e34',dx,yy,dw,2);
    p('#14161a',dx+4,dy+4,dw-8,3);p(bl?'#46e0e8':'#2a9aa4',dx+5,dy+5,dw-10,1);p('#7a3a1c',dx+4,dy+18,4,4);
    for(let k=0;k<dw;k+=6){p('#c8a040',dx+k,70,3,3);p('#14110e',dx+k+3,70,3,3);}}
  p('#14161a',dx+dw+2,dy+2,4,10);p(op?'#8ef04a':'#ff5a4a',dx+dw+3,dy+3,2,3);p('#46e0e8',dx+dw+3,dy+8,2,3);
  if(lv>=3){p('#14161a',dx+2,dy-6,32,4);for(let kk=0;kk<32;kk+=4)p((kk/4)%2?'#14161a':'#e8c040',dx+2+kk,dy-6,4,4);for(const lx of [dx-6,dx+dw+1]){p('#2a2e34',lx,dy-9,5,4);p(bl?'#fff0a0':'#c4ccd4',lx+1,dy-8,3,2);}}
  hTire(p,58,70,5);hTire(p,58,61,5);if(lv<2)hDrum(p,64,58,16,'#6a3218','#a85e2e');
  // 科幻：能量电池柜 + 充电线
  p('#14161a',-1,56,9,18);p('#3a4048',0,57,7,16);p('#1e6a74',1,59,5,12);for(let k=0;k<3;k++)p(bl&&k===1?'#b8fbff':'#46e0e8',2,61+k*4,3,2);
  ln(p,'#14161a',7,70,dx-2,72,2);
  p('#3a342e',48,66,8,8);p('#5a524a',48,66,8,1);p('#46e0e8',50,68,4,2);
  if(lv>=2){p('#14161a',30,6,2,16);disc(p,'#14161a',31,6,4);disc(p,'#6e747c',31,6,3);p(bl?'#b8fbff':'#46e0e8',30,5,2,2);}
}
const HUTFN={chick:hutScrap,goose:hutBunker,rabbit:hutTent,cow:hutHangar};
const HUT={};
// 营房/炮塔降采样：降低像素细节密度，像素颗粒与角色接近
const DS_A=3,DS_B=2;
function dsz(c){const o=PF_downs(c,DS_A,DS_B);PF_free(c);return o;}
function initHUT(){for(const t in HUTFN)HUT[t]=[1,2,3].map(lv=>[0,1,2,3].map(k=>dsz(mk(80,90,4,8,p=>HUTFN[t](p,lv,k>>1,k&1)))));for(const t in HUT)for(const lv of HUT[t])for(const c of lv)PF_seal(c);}
// ====== 炮塔（4 种 × 3 级）======
const TPAL={gun:['#2a2e34','#454a52','#6e747c','#e8c040'],flame:['#3a1e14','#5a2e1c','#8a4a2a','#ff6a1a'],tesla:['#1c2a30','#2a3e48','#46606a','#46e0e8'],missile:['#2e3a26','#4a5a3a','#6a7a52','#e8c040']};
function drTBase(p,k,l){const c=TPAL[k];
  if(k==='gun'){
    for(let r=0;r<3;r++)for(let x=(r%2)*4-2;x<40;x+=8){p('#2e2618',x,13+r*6,9,7);p('#8a7a5a',x+1,14+r*6,7,5);p('#a8987a',x+2,14+r*6,4,1);}
    if(l>=2){hTire(p,-3,25,5);hTire(p,43,25,5);}
    if(l>=3){p('#454a52',3,7,34,6);p('#9aa2aa',3,7,34,1);for(let x=4;x<36;x+=8)p('#e8c040',x,9,4,2);}
    disc(p,'#1a140e',20,12,8);disc(p,'#3a342e',20,12,7);
  }else if(k==='missile'){
    p('#3a4430',2,16,36,14);p('#566248',2,16,36,2);p('#24301e',2,27,36,3);for(let j=0;j<9;j++)p(j%2?'#14110e':'#e8c040',2+j*4,22,4,2);
    for(const x of [4,30]){disc(p,'#14110e',x+3,29,4);disc(p,'#3a342e',x+3,29,2);}
    p('#4a5a3a',-5,19,8,11);p('#6a7a52',-5,19,8,1);p('#c0302a',-4,21,2,2);p('#c0302a',-1,21,2,2);p('#c0302a',-4,25,2,2);
    if(l>=2){p('#4a5a3a',37,18,8,12);p('#6a7a52',37,18,8,1);p('#c0302a',38,20,2,2);p('#c0302a',41,20,2,2);}
    if(l>=3)hSkull(p,17,22);
    disc(p,'#1a140e',20,12,9);disc(p,'#5a524a',20,12,8);disc(p,'#8a8076',20,11,5);p('#c8c8c0',17,8,6,1);
  }else if(k==='flame'){
    p('#16181c',-1,13,42,18);p('#262a30',0,14,40,15);p('#6a727c',0,14,40,1);p('#3e444c',0,15,40,2);p('#0e1014',0,27,40,3);
    for(let j=0;j<10;j++)p(j%2?'#16181c':'#ff6a1a',j*4,22,4,3);
    for(const x of [3,11,26,34])p('#8a2a10',x,18,3,2);
    if(l>=2){p('#16181c',-5,16,6,13);p('#3e444c',-4,17,4,11);p('#ff6a1a',-3,19,2,2);p('#16181c',39,16,6,13);p('#3e444c',40,17,4,11);p('#ff6a1a',41,19,2,2);}
    if(l>=3){p('#c0302a',6,15,3,1);p('#c0302a',31,15,3,1);for(let x=2;x<38;x+=6)p('#9aa2aa',x,28,2,1);}
  }else{
    p('#141a20',-1,13,42,18);p('#c4d0da',0,14,40,4);p('#eef4f8',1,14,38,1);p('#232c34',0,18,40,10);p('#0e1418',0,27,40,3);
    p('#1e8a94',2,22,36,1);for(let x=4;x<38;x+=8){p('#141a20',x-1,20,4,5);p('#46e0e8',x,21,2,3);}
    if(l>=2){for(const x of [-5,39]){p('#141a20',x,15,6,14);p('#8a98a4',x+1,16,4,12);p('#46e0e8',x+2,18,2,1);p('#46e0e8',x+2,22,2,1);}}
    if(l>=3){p('#d0fcff',0,14,40,1);for(const x of [8,30])p('#46e0e8',x,15,2,2);}
  }
}
// 机枪塔：废铁枪身 + 防弹钢板 + 弹链；1 管 → 2 管 → 4 管
function drGunHead(p,l,a,rc){
  const r=a*D2R,ca=Math.cos(r),sa=Math.sin(r),nx=-sa,ny=ca,L=(l>=3?26:24)-rc*4,x0=28-ca*rc*3,y0=28-sa*rc*3;
  const offs=l===1?[0]:l===2?[-2.5,2.5]:[-5,-1.7,1.7,5];
  ln(p,'#2a241e',x0-ca*7,y0-sa*7,x0+ca*8,y0+sa*8,10);ln(p,'#5a524a',x0-ca*7-nx*3,y0-sa*7-ny*3,x0+ca*8-nx*3,y0+sa*8-ny*3,2);
  for(const o of offs){const bx=x0+nx*o,by=y0+ny*o;ln(p,'#1a140e',bx,by,bx+ca*L,by+sa*L,3);ln(p,'#6a6058',bx,by,bx+ca*L,by+sa*L,1);p('#14110e',bx+ca*L-1.5,by+sa*L-1.5,3,3);}
  for(let k=0;k<6;k++)p('#c8a040',x0-ca*3+nx*(5+k)-.5,y0-sa*3+ny*(5+k)-.5,1,1);
  const sw=7+l*2;
  ln(p,'#1c2026',28+ca*9-nx*sw,28+sa*9-ny*sw,28+ca*9+nx*sw,28+sa*9+ny*sw,4);
  ln(p,'#6e747c',28+ca*8-nx*sw,28+sa*8-ny*sw,28+ca*8+nx*sw,28+sa*8+ny*sw,2);
  for(const s of [-1,1])p('#c8c8c0',28+ca*9+nx*s*(sw-2)-.5,28+sa*9+ny*s*(sw-2)-.5,1,1);
  if(l>=2)p('#e8c040',28+ca*8-nx*2-1,28+sa*8-ny*2-1,3,2);
  if(l>=3)for(const s of [-1,1])ln(p,'#c8c8c0',28+ca*9+nx*s*sw,28+sa*9+ny*s*sw,28+ca*14+nx*s*(sw+2),28+sa*14+ny*s*(sw+2),1);
}
// 火焰塔（科幻）：装甲燃料柱 + 发光等离子燃料舱 + 散热格栅；顶部等离子喷射器
function drFlameTower(p,l,bl){
  const bot=86,top=86-(l+1)*12,D0='#16181c',D1='#262a30',D2='#3e444c',D3='#6a727c',O0='#8a2a10',O1='#e0601a',O2='#ffb040',O3='#fff0a0',RD='#c0302a';
  const tank=(x,h)=>{const y=bot-4-h;p(D0,x-1,y-3,8,h+6);p(D2,x,y-3,6,2);p(D3,x,y-3,6,1);p(D2,x,y+h,6,2);
    p('#2a1610',x,y,6,h);const f=Math.round(h*.72);p(O0,x,y+h-f,6,f);p(O1,x+1,y+h-f,4,f);p(O2,x+2,y+h-f,1,f);
    p(O3,x+3,y+h-f+2+(bl?3:0),1,1);p(O3,x+1,y+h-f+5+(bl?0:3),1,1);p('rgba(255,255,255,.45)',x+1,y,1,h-f);};
  const th=Math.min(22,bot-top-6);
  tank(1,th);if(l>=2)tank(33,th-4);
  ln(p,D2,7,bot-th+2,13,bot-th-2,2);if(l>=2)ln(p,D2,33,bot-th+6,27,bot-th+2,2);
  // 主柱
  p(D0,12,top,16,bot-top);p(D1,13,top,14,bot-top);p(D2,13,top,3,bot-top);p(D3,14,top,1,bot-top);p(D0,25,top,2,bot-top);
  for(let y=top+5;y<bot-8;y+=12){p(D0,11,y,18,3);p(D3,11,y,18,1);for(let k=0;k<3;k++)p(bl?O1:O0,17+k*2,y+5,1,4);}
  for(let k=0;k<9;k++)p(k%2?D0:'#e8c040',11+k*2,bot-5,2,4);
  // 等离子核心窗
  p(D0,15,bot-20,10,8);p(bl?O2:O1,16,bot-19,8,6);p(O3,17,bot-18,3,2);p(bl?O3:O2,21,bot-17,2,2);
  if(l>=3){for(let k=0;k<4;k++){p(D3,8,top+4+k*3,4,1);p(D3,28,top+4+k*3,4,1);}p(RD,9,top+1,2,2);p(RD,29,top+1,2,2);p(bl?'#ff8a7a':RD,9,top+1,1,1);}
  p(D0,13,top-3,14,4);p(D3,14,top-3,12,1);p(O1,14,top,12,1);
}
const FLTOP=l=>86-(l+1)*12-2;
function drFlameHead(p,l,a){
  const r=a*D2R,ca=Math.cos(r),sa=Math.sin(r),nx=-sa,ny=ca,offs=l>=3?[-3,3]:[0],L=19+l;
  const D0='#16181c',D2='#3e444c',D3='#6a727c',D4='#9aa2aa';
  ln(p,D0,28-ca*9,28-sa*9,28+ca*6,28+sa*6,10);ln(p,D2,28-ca*8,28-sa*8,28+ca*5,28+sa*5,8);
  ln(p,D3,28-ca*8-nx*3,28-sa*8-ny*3,28+ca*5-nx*3,28+sa*5-ny*3,1);
  ln(p,'#e0601a',28-ca*4-nx*3.5,28-sa*4-ny*3.5,28-ca*4+nx*3.5,28-sa*4+ny*3.5,1);
  if(l>=2){ln(p,'#e0601a',28-ca*6+nx*4,28-sa*6+ny*4,28+ca*12+nx*4,28+sa*12+ny*4,1);}
  for(const o of offs){const bx=28+nx*o,by=28+ny*o,ex=bx+ca*L,ey=by+sa*L;
    ln(p,D0,bx,by,ex,ey,4);ln(p,'#4a525c',bx,by,ex,ey,2);ln(p,D4,bx-nx*.8,by-ny*.8,ex-nx*.8,ey-ny*.8,1);
    for(const u of [8,12,16])ln(p,'#ff8a3a',bx+ca*u-nx*2,by+sa*u-ny*2,bx+ca*u+nx*2,by+sa*u+ny*2,1);
    ln(p,D0,ex-nx*3.5,ey-ny*3.5,ex+nx*3.5,ey+ny*3.5,3);ln(p,D3,ex-ca-nx*2.5,ey-sa-ny*2.5,ex-ca+nx*2.5,ey-sa+ny*2.5,1);
    p('#46e0e8',ex+ca*1.5-1,ey+sa*1.5-1,2,2);p('#d0fcff',ex+ca*1.5-.5,ey+sa*1.5-.5,1,1);}
  disc(p,D0,28,28,5);disc(p,D3,28,28,3);p('#ff6a1a',27,27,2,2);
}
// 电弧塔（强科幻）：白色锥形能量塔 + 悬浮能量环 + 电容臂 + 发光能量球与光环
function drTesla(p,l,g){
  const top=[46,36,26][l-1],bot=86,cx=20,R0=5+l,oy=top-4;
  const D0='#141a20',D1='#232c34',D2='#3a4650',W1='#8a98a4',W2='#c4d0da',W3='#eef4f8',C0='#1e8a94',C1='#46e0e8',C2='#d0fcff';
  // 底座电容
  p(D0,cx-12,bot-10,24,10);p(D1,cx-11,bot-9,22,8);p(D2,cx-11,bot-9,22,1);for(let k=0;k<4;k++){p(D0,cx-9+k*5,bot-7,4,4);p(g||k%2?C1:C0,cx-8+k*5,bot-6,2,2);}
  // 侧翼
  for(const s of [-1,1]){poly(p,D0,[[cx+s*6,bot-10],[cx+s*13,bot-26],[cx+s*13,bot-22],[cx+s*9,bot-10]]);poly(p,W1,[[cx+s*7,bot-11],[cx+s*12,bot-23],[cx+s*12,bot-22],[cx+s*8,bot-11]]);p(C1,cx+s*12-(s>0?0:0),bot-25,1,2);}
  // 锥形塔身
  for(let y=oy+R0;y<bot-10;y++){const t=(y-oy)/(bot-10-oy),w=Math.round(2+t*5);p(D0,cx-w-1,y,w*2+2,1);p(W2,cx-w,y,w*2,1);p(W3,cx-w+1,y,Math.max(1,w-2),1);p(W1,cx+w-2,y,2,1);}
  p(D0,cx-1,oy+R0+2,3,bot-12-oy-R0);p(g?C2:C1,cx,oy+R0+2,1,bot-12-oy-R0);
  // 悬浮能量环
  const n=l+1,y0=oy+R0+5,y1=bot-14;
  for(let k=0;k<n;k++){const y=Math.round(y0+(y1-y0)*(n===1?1:k/(n-1))),t=(y-oy)/(bot-10-oy),rw=Math.round(5+t*5);
    p(D0,cx-rw-1,y-1,rw*2+2,4);p(C0,cx-rw,y,rw*2,2);p(g?C2:C1,cx-rw,y,rw*2,1);p(W3,cx-rw+1,y,2,1);}
  // 电容臂
  if(l>=2)for(const s of [-1,1]){ln(p,D0,cx+s*3,oy+R0+6,cx+s*12,oy+R0-2,3);ln(p,W1,cx+s*3,oy+R0+6,cx+s*12,oy+R0-2,1);disc(p,D0,cx+s*12,oy+R0-3,2);p(g?C2:C1,cx+s*12-1,oy+R0-4,2,2);}
  // 光环后半
  if(l>=2)for(let a=180;a<360;a+=12){const x=cx+Math.cos(a*D2R)*(R0+5),y=oy+Math.sin(a*D2R)*2.5;p(C0,x-.5,y-.5,1,1);}
  // 能量球
  disc(p,D0,cx,oy,R0+1);disc(p,C0,cx,oy,R0);disc(p,C1,cx-1,oy-1,R0-2);disc(p,g?W3:C2,cx-1,oy-1,Math.max(1,R0-(g?3:4)));p('#ffffff',cx-2,oy-3,1,1);
  // 尖冠
  if(l>=3)for(const s of [-1,0,1]){const bx=cx+s*(R0-1),by=oy-R0+1+Math.abs(s)*2;ln(p,D0,bx,by,bx+s*3,by-7+Math.abs(s)*2,2);ln(p,W2,bx,by,bx+s*3,by-7+Math.abs(s)*2,1);p(g?C2:C1,bx+s*3-.5,by-8+Math.abs(s)*2,1,1);}
  // 光环前半
  if(l>=2)for(let a=0;a<180;a+=10){const x=cx+Math.cos(a*D2R)*(R0+5),y=oy+Math.sin(a*D2R)*2.5;p(g?C2:C1,x-.5,y-.5,1,1);}
}
// 火箭塔：废铁发射箱 + 红头火箭；2 → 4 → 6 枚
function drMissileHead(p,l,a,rc){
  const r=a*D2R,ca=Math.cos(r),sa=Math.sin(r),nx=-sa,ny=ca,x0=28-ca*rc*2,y0=28-sa*rc*2,W2=3+l*3.4,L=20;
  const q=(u,v)=>[x0+ca*u+nx*v,y0+sa*u+ny*v];
  poly(p,'#141a10',[q(-7,-W2-1),q(L+1,-W2-1),q(L+1,W2+1),q(-7,W2+1)]);
  poly(p,'#4a5a3a',[q(-6,-W2),q(L,-W2),q(L,W2),q(-6,W2)]);
  ln(p,'#6a7a52',...q(-6,-W2),...q(L,-W2),1);ln(p,'#2e3a26',...q(-6,W2),...q(L,W2),1);
  for(const u of [2,10])ln(p,'#2e3a26',...q(u,-W2),...q(u,W2),1);
  const n=l*2;for(let j=0;j<n;j++){const o=(j-(n-1)/2)*3.3,[bx,by]=q(L,o);
    p('#14110e',bx-1.5,by-1.5,3,3);p('#c0302a',bx+ca*1.5-1,by+sa*1.5-1,2,2);p('#e8e0d0',bx-ca*.5-.5,by-sa*.5-.5,1,1);}
  const [sx,sy]=q(6,-W2+1.5);p('#e8c040',sx-1,sy-1,2,2);
  if(l>=3){const [kx,ky]=q(12,0);hSkull(p,kx-2,ky-2);}
  disc(p,'#3a342e',28,28,4);disc(p,'#8a8076',27,27,2);
}
const TBASE={},THEAD={gun:[],flame:[],missile:[]},TES=[],FLT=[];
function initTUR(){for(const k of ['gun','flame','tesla','missile'])TBASE[k]=[1,2,3].map(l=>mk(64,48,12,10,p=>drTBase(p,k,l)));
for(let l=1;l<=3;l++){
  const g=[],fl=[],ms=[];
  for(let a=-60;a<=60;a+=15){g.push([0,1].map(rc=>mk(80,80,12,12,p=>drGunHead(p,l,a,rc))));fl.push(mk(80,80,12,12,p=>drFlameHead(p,l,a)));ms.push([0,1].map(rc=>mk(80,80,12,12,p=>drMissileHead(p,l,a,rc))));}
  THEAD.gun.push(g);THEAD.flame.push(fl);THEAD.missile.push(ms);
  TES.push([0,1].map(gg=>mk(60,100,10,10,p=>drTesla(p,l,gg))));FLT.push([0,1].map(gg=>mk(60,100,10,10,p=>drFlameTower(p,l,gg))));
}}
const TESTOP=l=>[46,36,26][l-1]-4;
function turComp(k,l){
  const c=newC(90,150),x=c.getContext('2d');x.imageSmoothingEnabled=false;
  x.drawImage(TBASE[k][l-1],45-32,140-40);
  if(k==='tesla')x.drawImage(TES[l-1][1],45-30,140-16-96);
  else if(k==='flame'){x.drawImage(FLT[l-1][1],45-30,140-16-96);x.drawImage(THEAD.flame[l-1][4],45-40,140-16-(86-FLTOP(l))-40);}
  else x.drawImage(THEAD[k][l-1][4][0],45-40,140-18-40);
  return c;
}
function trim(c){return PF_trim(c);}
const TCOMP={};function initTCOMP(){for(const k of ['gun','flame','tesla','missile'])TCOMP[k]=[1,2,3].map(l=>trim(dsz(turComp(k,l))));
  for(const k in TBASE)TBASE[k]=TBASE[k].map(dsz);
  for(const k in THEAD)THEAD[k]=THEAD[k].map(lv=>lv.map(a=>Array.isArray(a)?a.map(dsz):dsz(a)));
  for(let i=0;i<TES.length;i++)TES[i]=TES[i].map(dsz);for(let i=0;i<FLT.length;i++)FLT[i]=FLT[i].map(dsz);
  for(const k in TBASE)for(const c of TBASE[k])PF_seal(c);
  for(const k in THEAD)for(const lv of THEAD[k])for(const a of lv){if(Array.isArray(a)){for(const c of a)PF_seal(c);}else PF_seal(a);}
  for(const l of TES)for(const c of l)PF_seal(c);for(const l of FLT)for(const c of l)PF_seal(c);
  for(const k in TCOMP)for(const c of TCOMP[k])PF_seal(c);}
function fitDraw(x,img,bx,by,bw,bh,maxK=3){const k=Math.min(maxK,bw/img.width,bh/img.height),w=img.width*k,h=img.height*k;x.drawImage(img,bx+(bw-w)/2,by+bh-h,w,h);}
// ====== 图标 ======
// ====== 地面痕迹：血迹（人类暗红 / 丧尸暗绿）与爆炸焦痕 ======
let DECAL=null;
function splatC(C){const w=72,h=36,cx=w/2,cy=h/2;
  return mk(w,h,0,0,(p,x)=>{const a0=R0()*6.283,ca=Math.cos(a0),sa=Math.sin(a0),cs=[];
    for(let i=0;i<3+(R0()*3|0);i++)cs.push({x:(R0()-.5)*8,y:(R0()-.5)*3,r:4+R0()*4});
    for(let i=0;i<2+(R0()*3|0);i++){const d=5+R0()*9,o=(R0()-.5)*5;cs.push({x:ca*d-sa*o,y:(sa*d+ca*o)*.5,r:2+R0()*2.5});}
    const v=(X,Y)=>{let m=-9;for(const c of cs){const dx=(X-c.x)/c.r,dy=(Y-c.y)*2/c.r;m=Math.max(m,1-Math.sqrt(dx*dx+dy*dy));}return m;};
    for(let Y=-14;Y<=14;Y++)for(let X=-32;X<=32;X++){const f=v(X,Y)+(R0()-.5)*.12;if(f<=0)continue;
      p(f<.16?C[0]:f>.55&&R0()<.3?C[2]:C[1],cx+X,cy+Y);}
    // 流痕：根部粗、末端细，末端甩出血滴
    const ns=5+(R0()*5|0);
    for(let k=0;k<ns;k++){const a=a0+(R0()-.5)*1.9,L=10+R0()*16,th=1.4+R0()*1.6,ux=Math.cos(a),uy=Math.sin(a)*.5;
      for(let t=4;t<L;t+=.5){const q=Math.pow(1-(t-4)/(L-4),.6),ww=Math.max(1,Math.round(th*q*1.5));p(q<.35?C[0]:C[1],cx+ux*t-ww/2,cy+uy*t-ww/4,ww,Math.max(1,Math.round(ww*.6)));}
      const d=L+1.5+R0()*4;p(C[1],cx+ux*d,cy+uy*d,2,R0()<.4?2:1);if(R0()<.5){const d2=d+3+R0()*4;p(C[0],cx+ux*d2,cy+uy*d2,1,1);}}
    // 零星飞溅
    for(let k=0;k<8+(R0()*6|0);k++){const a=a0+(R0()-.5)*2.6,d=10+R0()*20;p(R0()<.5?C[0]:C[1],cx+Math.cos(a)*d,cy+Math.sin(a)*d*.5,R0()<.3?2:1,1);}
  },false);}
function scorchC(){const w=96,h=48,cx=w/2,cy=h/2;
  return mk(w,h,0,0,(p,x)=>{const ns=[];for(let i=0;i<9;i++)ns.push(R0()*6.283);
    const rad=a=>{let s=0;for(let i=0;i<3;i++)s+=Math.sin(a*(i+2)+ns[i])*(.16/(i+1));return 1+s;};
    for(let Y=-22;Y<=22;Y++)for(let X=-46;X<=46;X++){const a=Math.atan2(Y*2,X),d=Math.sqrt(X*X+Y*Y*4)/(19*rad(a))+(R0()-.5)*.08;
      if(d<.45)p(R0()<.1?'#17130f':'#0a0908',cx+X,cy+Y);else if(d<.75)p(R0()<.15?'#0a0908':'#13110e',cx+X,cy+Y);
      else if(d<1.05)p(`rgba(16,14,11,${(.95-(d-.75)*1.6).toFixed(2)})`,cx+X,cy+Y);
      else if(d<1.45&&R0()<(1.45-d)*.9)p('rgba(18,16,13,.45)',cx+X,cy+Y);}
    // 少量粗放射灼痕
    for(let k=0;k<9+(R0()*4|0);k++){const a=R0()*6.283,L=(25+R0()*10)*rad(a),th=3+R0()*1.5;
      for(let t=12;t<L;t+=.6){const q=1-(t-12)/(L-12),ww=Math.max(1,Math.round(th*q));p(q>.5?'#100e0b':'rgba(18,16,13,.6)',cx+Math.cos(a)*t,cy+Math.sin(a)*t*.5,ww,Math.max(1,ww-1));}}
    // 金属碎片 + 暗余烬
    for(let k=0;k<12;k++){const a=R0()*6.283,d=8+R0()*30;p(['#3a3e44','#4e5258','#2a2e34','#4a3626'][R0()*4|0],cx+Math.cos(a)*d,cy+Math.sin(a)*d*.5,R0()<.4?2:1,1);}
    for(let k=0;k<4;k++)p('#3e1e0e',cx+(R0()-.5)*14,cy+(R0()-.5)*5,1,1);
  },false);}
const R0=()=>Math.random();
function initDECAL(){
  const HC=['#341110','#4a1816','#5a201b'],ZC=['#141d0e','#1f2e16','#2a3d1e'];
  DECAL={h:[0,1,2,3,4,5].map(()=>splatC(HC)),z:[0,1,2,3,4,5].map(()=>splatC(ZC)),s:[0,1,2,3].map(()=>scorchC())};
  for(const k in DECAL)for(const c of DECAL[k])PF_seal(c);
  // 敌人来向压暗用的平滑渐变贴图：每列 1 像素，透明 → 深色（smoothstep），拉伸绘制时不会出现竖条
  GLOOM=newC(GLW,2);const g=GLOOM.getContext('2d');for(let i=0;i<GLW;i++){const q=(i+1)/GLW,a=.25*q*q*(3-2*q);g.fillStyle=`rgba(4,7,12,${a.toFixed(3)})`;g.fillRect(i,0,1,2);}PF_seal(GLOOM);
  // 围墙投影：贴墙最深，向右平滑变淡
  WSH=newC(WSW,2);const w2=WSH.getContext('2d');for(let i=0;i<WSW;i++){const q=i/(WSW-1),a=(i<2?.5:.4)*Math.pow(1-q,1.7);w2.fillStyle=`rgba(6,8,10,${a.toFixed(3)})`;w2.fillRect(i,0,1,2);}PF_seal(WSH);}
let GLOOM=null,WSH=null;const GLW=660,WSW=40;
function addDecal(kind,x,y,sc){if(!DECAL)return;if(G.decals.length>180)G.decals.shift();const L=DECAL[kind];
  G.decals.push({c:L[(Math.random()*L.length)|0],x,y,sc:sc||1,flip:Math.random()<.5,t:0});}
const CAR_BOOM_K=3;   // 战车殉爆伤害 = 战车攻击力 × 3（爆心满额，边缘 60%）
function carBoom(u){const x=u.x,y=u.y-12;G.shake=Math.max(G.shake,.7);
  /* 战车被摧毁时殉爆：对周围地面敌人造成范围伤害，并把非 Boss 敌人往后推 */
  {const R=48+10*((u.tier||1)-1),dmg=(u.dmg||6)*CAR_BOOM_K;
    for(const e of G.enemies.slice()){if(e.dead||e.fly)continue;const d=hyp(e.x-u.x,(e.y-u.y)*1.4);if(d<R){hitEnemy(e,dmg*(1-.4*d/R));if(!e.dead&&!e.boss)e.x+=10*(1-d/R);}}}
  for(let i=0;i<26&&G.parts.length<600;i++){const a=Math.random()*6.283,v=rand(20,90);G.parts.push({x:x+rand(-6,6),y:y+rand(-5,5),vx:Math.cos(a)*v,vy:Math.sin(a)*v*.6-25,life:rand(.35,.7),col:'#ffb040',g:-40,fire:true});}
  for(let i=0;i<10&&G.parts.length<600;i++)G.parts.push({x:x+rand(-10,10),y:y+rand(-6,4),vx:rand(-12,12),vy:rand(-30,-14),life:rand(.45,.6),col:'#3a3c40',g:0});
  for(let i=0;i<8&&G.parts.length<600;i++){const a=Math.random()*6.283;G.parts.push({x,y,vx:Math.cos(a)*rand(60,120),vy:-rand(60,130),life:rand(.5,.8),col:['#4e5258','#2a2e34','#8a5a2a'][i%3]});}
  G.rings.push({x:u.x,y:u.y-4,life:.35,max:.35,col:'#ffb040',rr:30});G.flash=Math.max(G.flash,.12);
  addDecal('s',u.x,u.y+1,u.tier===3?1.25:1);boomFx(x,y,30);dust(u.x,u.y,40,'#3a3430');addDying(u);
  after(.14,()=>boomFx(x+rand(-14,14),y-6+rand(-4,4),16));after(.3,()=>boomFx(x+rand(-14,14),y-4+rand(-4,4),12));}
let ICON=null;
function initICON(){ICON={
  coin:mk(22,22,1,1,p=>{disc(p,'#5a4a3a',10,10,9);for(let k=0;k<8;k++){const a=k*45*D2R;p('#7a6a5a',10+Math.cos(a)*8-2,10+Math.sin(a)*8-2,4,4);}
    disc(p,'#8a7a66',10,10,7);disc(p,'#b8a890',9,9,4);disc(p,'#c8a040',10,10,3);disc(p,'#1c1610',10,10,1);p('#fff0a0',8,8,2,1);}),
  strike:mk(52,52,2,2,(p,x)=>{disc(p,'#5a2a14',24,24,22);disc(p,'#a85e2e',24,24,20);x.globalCompositeOperation='destination-out';disc(p,'#000',24,24,16);x.globalCompositeOperation='source-over';
    ln(p,'#2a3020',12,38,30,14,11);ln(p,'#5a6a3a',12,37,30,13,7);ln(p,'#7a8a52',11,35,28,12,2);
    ln(p,'#c8c8c0',30,14,36,7,7);ln(p,'#f0f0e8',31,12,35,8,2);
    p('#3a342e',6,36,9,9);p('#5a524a',7,37,7,2);p('#c0302a',17,28,6,3);
    for(let k=0;k<5;k++){const a=(200+k*30)*D2R;ln(p,'#ffb040',10+Math.cos(a)*10,42+Math.sin(a)*4,10+Math.cos(a)*16,42+Math.sin(a)*7,2);}}),
  air:mk(52,52,2,2,(p,x)=>{p('#3c4a2c',18,4,10,40);p('#5a6a3e',18,4,10,3);p('#3c4a2c',16,2,6,3);p('#3c4a2c',16,43,6,3);p('#c0302a',19,7,3,3);p('#c0302a',19,38,3,3);
    for(const oy of[13,31]){p('#2e3622',26,oy,9,5);p('#c8c8c0',36,oy-4,2,13);}
    p('#3c4a2c',3,16,7,16);p('#4a5638',4,20,40,8);p('#6a7a4a',4,20,40,2);p('#2e3622',4,26,40,2);p('#c0302a',11,20,2,8);p('#2a6a70',38,21,5,5);p('#46e0e8',39,21,3,2);
    for(let k=0;k<3;k++){p('#26281f',14+k*8,36+k*2,4,6);p('#8a8076',14+k*8,36+k*2,2,2);}}),
  emp:mk(52,52,2,2,(p,x)=>{for(let k=0;k<12;k++){const a=k*30*D2R,r1=k%2?16:20;ln(p,k%2?'#ffb040':'#fff0a0',24+Math.cos(a)*12,26+Math.sin(a)*12,24+Math.cos(a)*r1,26+Math.sin(a)*r1,3);}
    disc(p,'#2a3020',24,28,11);disc(p,'#5a6a3a',23,27,9);disc(p,'#7a8a52',21,24,4);for(let y=20;y<36;y+=4)p('#2a3020',14,y,20,1);
    p('#8a8076',20,12,8,6);p('#c8c8c0',21,12,6,2);ln(p,'#c8c8c0',27,14,34,22,2);disc(p,'#c8a040',32,10,3);x.globalCompositeOperation='destination-out';disc(p,'#000',32,10,1);x.globalCompositeOperation='source-over';}),
};}

// ====== 数据 ======
const UNIT={
  chick:{name:'拾荒营',cn:'拾荒者',cost:25,every:6.6,hp:6,dmg:1,range:18,spd:30,atk:.9,air:false,
    desc:'1 级背着大包、扛扳手的银发拾荒者；2 级焊接铁盔、背钢板、挥狼牙棒的拾荒者；3 级「重锤老大」：重型圆盔、黄黑工装、红色背罐，抡黄纹大锤，落地震伤周围一圈敌人。 【技能·地裂冲击】随机抡锤砸地，一道裂地冲击波向前推进，掀起碎石，重创并击晕沿途敌人。'},
  goose:{name:'盾兵营',cn:'防暴盾兵',cost:55,every:13.3,hp:30,dmg:2.5,range:21,spd:11,atk:1.1,air:false,lock:'goose',
    desc:'1 级灰盔青色护目镜、举大号防暴盾；2 级深蓝全覆盔、举黄纹重盾的防暴队员；3 级「电击盾兵」：银白圆盔青色面罩、举晶体能量盾，受到伤害减半；电击警棍连锁电击 3 个敌人，并使其短暂减速。 【技能·雷霆护盾】随机张开六边形能量护罩，罩内友军受到伤害大幅降低，护罩结束时电磁释放，电击并减速周围敌人。'},
  rabbit:{name:'枪手营',cn:'步枪手',cost:50,every:9.4,hp:5,dmg:1.6,range:140,spd:20,atk:1.4,air:true,ranged:true,lock:'rabbit',
    desc:'1 级背着信号背包、端能量步枪的乱发青年；2 级戴绿光护目镜和防毒面具的迷彩步枪手；3 级「火力手」：红色面罩、肩扛火箭筒，每次三连发，射程更远。唯一能打下腐鸦的兵种。 【技能·集束火箭】随机锁定一片区域，连射 6 枚曲射火箭覆盖轰炸。'},
  cow:{name:'战车库',cn:'改装战车',cost:110,every:20.4,hp:60,dmg:6,range:27,spd:34,atk:1.5,air:false,knock:true,lock:'cow',
    desc:'1 级装防滚架和车顶射灯的锈橙越野吉普，靠冲撞作战；2 级橄榄绿轻型坦克，停在远处用主炮平射，炮弹直线飞出，命中即范围爆炸；3 级「破城战车」：骷髅涂装的六轮重装甲车，射程更远，一次齐射两发炮弹，敌人贴脸时才会冲撞。 【技能·钢铁冲锋】随机引擎全开向前冲锋，撞飞并击晕沿途所有敌人，身后拖出火焰尾迹。战车被摧毁时会殉爆，对周围敌人造成范围伤害。'},
};
const TYPES=['chick','goose','rabbit','cow'];
const ENEMY={
  rat:{name:'感染者',hp:8,dmg:1.5,spd:16,atk:.9,range:18,gold:1,desc:'穿着带血白大褂的感染者，头顶露出脑子，一只眼睛空洞发黄，见活人就扑，数量无穷无尽。'},
  beetle:{name:'臃肿者',hp:36,dmg:3,spd:7,atk:1.1,range:18,gold:3,desc:'胸前嵌着装满黄绿浊液的玻璃罐、套着铆钉铁甲的肉山，皮糙肉厚。第 3 夜开始出现。'},
  crow:{name:'腐鸦',hp:10,dmg:3,spd:42,atk:.9,range:8,gold:2,fly:true,desc:'头背长满红色肉瘤的变异乌鸦，成群扑向壁垒啄咬，近战部队够不着。第 4 夜开始出现。'},
  runner:{name:'疾跑者',hp:6,dmg:1.5,spd:62,atk:.7,range:16,gold:1,desc:'裹着破兜帽斗篷、背着绿光灯罐的感染者，黑洞洞的脸上一只红眼，跑得飞快，专挑落单的人。死后背上的灯罐会过载爆炸，炸伤附近的人类，别让它冲到人堆里再倒下。第 2 夜开始出现。'},
  crawler:{name:'爬行者',hp:9,dmg:1.2,spd:7,atk:1,range:14,gold:1,desc:'戴着防毒面具、背着罐子贴地爬行的光头感染者，个子矮，常被忽略。第 2 夜开始出现。'},
  spitter:{name:'喷吐者',hp:52,dmg:5,spd:12,atk:2.2,range:110,gold:6,elite:true,ranged:true,desc:'【精英】肩背鼓起发光的酸液大囊，远远吐出腐蚀酸液，溅射一片，也会隔着距离腐蚀壁垒。 【技能·腐蚀酸雨】随机喷出一串酸液弹，落地形成冒泡的酸池，持续腐蚀站在里面的人。第 5 夜开始出现。'},
  brute:{name:'铁甲暴尸',hp:125,dmg:10,spd:10,atk:1.6,range:22,gold:10,elite:true,armor:.3,desc:'【精英】戴尖刺骑士头盔、披钢护肩的大肚巨尸，受到的伤害降低 30%，一拳能砸倒好几个人。 【技能·暴怒咆哮】随机震天咆哮，击退并震晕前方的人，自身狂暴，攻速和移速提升。第 7 夜开始出现。'},
  king:{name:'尸山巨人',hp:4200,dmg:14,spd:5,atk:1.4,range:40,gold:80,boss:true,desc:'背生骨刺、肩扛巨大肉瘤的绿皮巨怪，一巴掌能拍翻一片。 【技能·骨刺地狱】怒吼砸地，三道骨刺从地下依次破土而出向前蔓延，刺伤并定住沿途的人。第 10 夜现身，困难与噩梦难度后期会成群出现。'},
  miner:{name:'矿工爬尸',hp:12,dmg:1.6,spd:11,atk:.9,range:14,gold:1,desc:'戴着头灯矿盔、背着氧气包的爬行感染者，贴地爬得比普通爬行者快，头灯在黑夜里一闪一闪。第 3 夜开始出现。'},
  hazmat:{name:'防化尸',hp:16,dmg:2,spd:13,atk:1,range:18,gold:2,desc:'穿着破烂防化服、戴防毒面具的感染者，背着毒罐。死亡时毒罐破裂，留下一小片毒雾，持续伤害靠近的人。第 4 夜开始出现。'},
  toxic:{name:'毒罐重甲尸',hp:95,dmg:6.5,spd:11,atk:1.4,range:20,gold:8,elite:true,armor:.15,desc:'【精英】全身黑色重甲、绿光目镜，背着巨型毒液罐，受到的伤害降低 15%。 【技能·剧毒爆发】随机打开毒罐阀门，在周围喷出一大片剧毒烟雾，持续伤害范围内的人。第 6 夜开始出现。'},
  ogre:{name:'钢颅巨魔',hp:5200,dmg:16,spd:5.5,atk:1.5,range:40,gold:100,boss:true,desc:'戴铆钉钢盔、扛巨型钢护肩的绿皮巨魔，背后插满骨刺，缠着绷带的拳头能把墙砸穿。 【技能·裂地重踏】高高跃起砸向地面，落点一大片人被震飞、震晕。普通难度第 12 夜、困难与噩梦难度的后期夜晚现身。'},
};
const TT={
  gun:{name:'机枪塔',cost:80,range:300,desc:'沙袋掩体里的机枪，远程单体连射，地面空中都能打。升级：双管 → 四管。'},
  flame:{name:'火焰塔',cost:100,range:150,desc:'油桶垒成的喷火塔，近距离扇形喷火，灼烧一片地面敌人。升级：油桶加高 → 双喷管。'},
  tesla:{name:'电弧塔',cost:120,range:230,desc:'汽车电瓶加铜线圈拼出来的电弧塔，闪电在敌人之间跳跃，可打空中。'},
  missile:{name:'火箭塔',cost:140,range:340,desc:'自制火箭齐射，射程最远，落点范围爆炸，地面空中都能打。升级：2 → 4 → 6 枚。'},
};
const TKS=['gun','flame','tesla','missile'],TLM=[1,1.7,2.6];
const TAL=[
  {cat:'build',id:'goose',name:'解锁盾兵营',desc:'举防暴盾的重甲兵，顶住前排',max:1,cost:5},
  {cat:'build',id:'rabbit',name:'解锁枪手营',desc:'远程步枪手，唯一能打腐鸦的兵',max:1,cost:6},
  {cat:'build',id:'cow',name:'解锁战车库',desc:'改装战车冲进尸群，把敌人撞飞',max:1,cost:25,req:'goose'},
  {cat:'build',id:'brood',name:'招募广播',desc:'所有营房出兵速度 +10%',max:6,cost:6},
  {cat:'build',id:'ration',name:'建材配给',desc:'营房建造费用 -4%',max:5,cost:6},
  {cat:'troop',id:'hp',name:'防护服',desc:'全军生命 +15%',max:10,cost:5},
  {cat:'troop',id:'dmg',name:'改装武器',desc:'全军攻击 +15%',max:10,cost:5},
  {cat:'troop',id:'armor',name:'战术护甲',desc:'全军受到的伤害 -4%',max:5,cost:7},
  {cat:'troop',id:'medic',name:'战地医疗',desc:'我军每秒恢复 0.6% 生命',max:5,cost:7},
  {cat:'def',id:'fence',name:'加固壁垒',desc:'壁垒耐久 +50',max:10,cost:4},
  {cat:'def',id:'tur',name:'炮塔改装',desc:'所有炮塔伤害 +25%',max:6,cost:6},
  {cat:'def',id:'turrng',name:'炮塔测距',desc:'所有炮塔射程 +5%',max:5,cost:7},
  {cat:'def',id:'wrep',name:'壁垒自修',desc:'壁垒每秒恢复 0.15% 耐久',max:5,cost:7},
  {cat:'logi',id:'purse',name:'战备库存',desc:'开局金币 +30',max:8,cost:4},
  {cat:'logi',id:'bounty',name:'回收协议',desc:'击杀获得金币 +40%',max:5,cost:8},
  {cat:'logi',id:'salvage',name:'芯片回收',desc:'每局结算的芯片 +8%',max:5,cost:8},
  {cat:'skill',id:'pumpkin',name:'迫击炮',desc:'点战场呼叫炮击，范围爆炸',max:1,cost:12},
  {cat:'skill',id:'storm',name:'震爆弹',desc:'全场敌人减速 5 秒并受伤',max:1,cost:16},
  {cat:'skill',id:'air',name:'地毯轰炸',desc:'呼叫轰炸机沿选定航线横穿战场，投下一整排重磅炸弹，炸点留下燃烧的火海',max:1,cost:32,req:'pumpkin'},
  {cat:'skill',id:'reload',name:'快速装填',desc:'迫击炮、震爆弹、地毯轰炸冷却 -6%',max:5,cost:9,req:'pumpkin'},
  {cat:'skill',id:'hecharge',name:'高爆装药',desc:'迫击炮、震爆弹、地毯轰炸伤害 +10%',max:5,cost:9,req:'pumpkin'},
  {cat:'troop',id:'sktrain',name:'技能训练',desc:'三级兵技能伤害 +10%',max:5,cost:8},
];
const TAL_MAX=TAL.reduce((a,t)=>a+t.max,0);
const BANTER=[
  '瞭望哨：东边起沙暴了，尸群跟着沙一起来。','老鬼：枪擦亮，油加满，今晚别睡。','瞭望哨：臃肿者！别让它们挤到墙根。','瞭望哨：天上有腐鸦，枪手上墙！',
  '老鬼：盾牌都顶住，一步也别退。','瞭望哨：今晚的尸群比昨天多一倍。','老鬼：汽油不多了，战车省着跑。','瞭望哨：沙暴里有东西在动……',
  '老鬼：撑过今晚，就有水喝。','瞭望哨：南边的烟柱越来越近了。','老鬼：弹药省着用，今晚还长。','瞭望哨：尸群的脚步声震得墙都在抖。',
  '老鬼：别看它们的眼睛，开枪就是。','瞭望哨：远处有绿光在闪，是变异的东西。','老鬼：墙后面就是孩子们，守住。','瞭望哨：沙暴停了，可尸群没停。',
  '老鬼：还剩最后几夜，咬紧牙。','瞭望哨：地平线全是黑压压的一片。','老鬼：今晚之后，荒原就是我们的。','瞭望哨：天快亮了，最后一波来了！'];
const BOSS_LINE='瞭望哨：那是……尸山巨人！所有人上墙！',OGRE_LINE='瞭望哨：地面在震……是钢颅巨魔！所有人上墙！';
const bossLine=(L,d)=>bossOf(L,d).includes('ogre')?OGRE_LINE:BOSS_LINE;
const banter=L=>G&&G.endless?(G.wave%5===0?`第 ${G.wave} 波：地面在震动……Boss 来了！`:`第 ${G.wave} 波尸潮来袭！`+(G.wave%3===0?'守住这一波可以挑选增益。':'')):isBossL(L)?bossLine(L):BANTER[clamp(L,1,BANTER.length)-1];
const ACH=[
  {id:'n1',name:'第一夜',desc:'守住第 1 夜',goal:1,stat:'maxWin',rew:1},
  {id:'n5',name:'坚守者',desc:'守住第 5 夜',goal:5,stat:'maxWin',rew:1},
  {id:'n10',name:'荒原之王',desc:'击败尸山巨人，守住第 10 夜',goal:10,stat:'maxWin',rew:2},
  {id:'k100',name:'清道夫',desc:'累计消灭 500 个敌人',goal:500,stat:'kills',rew:1},
  {id:'k1000',name:'尸潮粉碎者',desc:'累计消灭 5000 个敌人',goal:5000,stat:'kills',rew:1},
  {id:'k5000',name:'亡潮终结者',desc:'累计消灭 10000 个敌人',goal:10000,stat:'kills',rew:2},
  {id:'crow',name:'打鸟专家',desc:'累计击落 500 只腐鸦',goal:500,stat:'k_crow',rew:1},
  {id:'beetle',name:'放气',desc:'累计消灭 500 个臃肿者',goal:500,stat:'k_beetle',rew:1},
  {id:'lv3',name:'精英营房',desc:'把一座营房升到 3 级',goal:1,stat:'hut3',rew:1},
  {id:'full',name:'满员避难所',desc:'12 个地基全部建满营房',goal:12,stat:'hutMax',rew:1},
  {id:'tur5',name:'钢铁防线',desc:'同时拥有 5 座炮塔',goal:5,stat:'turMax',rew:1},
  {id:'tri',name:'火力全开',desc:'同时拥有三种不同的炮塔',goal:3,stat:'turKinds',rew:1},
  {id:'quad',name:'军火商',desc:'同时拥有四种炮塔',goal:4,stat:'turKinds',rew:1},
  {id:'tur3',name:'满级火力',desc:'把一座炮塔升到 3 级',goal:1,stat:'tur3',rew:1},
  {id:'army',name:'人海战术',desc:'战场上同时有 150 名我军',goal:150,stat:'armyMax',rew:1},
  {id:'perfect',name:'毫发无伤',desc:'第 3 夜及以后，壁垒满耐久守住一夜',goal:1,stat:'perfect',rew:1},
  {id:'strike',name:'精准炮击',desc:'一发迫击炮消灭 10 个敌人',goal:10,stat:'strikeMax',rew:1},
  {id:'elite',name:'精英猎手',desc:'累计消灭 100 个精英怪',goal:100,stat:'k_elite',rew:1},
  {id:'tal',name:'全面武装',desc:`买满全部 ${TAL_MAX} 级避难所升级`,goal:TAL_MAX,stat:'talSum',rew:1},
  {id:'e10',name:'亡潮初涉',desc:'无尽模式撑过 10 波',goal:10,stat:'endWave',rew:1},
  {id:'e25',name:'不灭壁垒',desc:'无尽模式撑过 25 波',goal:25,stat:'endWave',rew:2},
  {id:'e50',name:'永夜守望',desc:'无尽模式撑过 50 波',goal:50,stat:'endWave',rew:3},
  {id:'eh15',name:'噩梦长夜',desc:'噩梦难度的无尽模式撑过 15 波',goal:15,stat:'endWaveHell',rew:2},
  {id:'ekill',name:'血肉磨坊',desc:'一局无尽模式消灭 1500 个敌人',goal:1500,stat:'endKillRun',rew:1},
  {id:'ewaves',name:'百战老兵',desc:'无尽模式累计撑过 500 波',goal:500,stat:'endWaves',rew:1},
  {id:'hell20',name:'噩梦征服者',desc:'噩梦难度守住第 20 夜',goal:20,stat:'winHell',rew:3},
  {id:'k20000',name:'万尸冢',desc:'累计消灭 50000 个敌人',goal:50000,stat:'kills',rew:2},
  {id:'perfect10',name:'铜墙铁壁',desc:'第 10 夜及以后，壁垒满耐久守住一夜',goal:1,stat:'perfect10',rew:2},
  {id:'air25',name:'焦土',desc:'一次地毯轰炸消灭 25 个敌人',goal:25,stat:'airMax',rew:2},
  {id:'boss30',name:'弑巨者',desc:'累计击败 100 只 Boss',goal:100,stat:'bossKills',rew:2},
  {id:'notur',name:'血肉长城',desc:'第 8 夜及以后，全程不用炮塔守住一夜',goal:1,stat:'noTur',rew:2},
  {id:'eboss',name:'屠巨者',desc:'无尽模式累计击败 50 只 Boss',goal:50,stat:'endBoss',rew:2},
  // —— 高难成就 ——
  {id:'k100k',name:'末日清算',desc:'累计消灭 100000 个敌人',goal:100000,stat:'kills',rew:4},
  {id:'e100',name:'无尽长夜',desc:'无尽模式撑过 100 波',goal:100,stat:'endWave',rew:5},
  {id:'eh30',name:'炼狱守望',desc:'噩梦难度的无尽模式撑过 30 波',goal:30,stat:'endWaveHell',rew:5},
  {id:'ekill5k',name:'绞肉机',desc:'一局无尽模式消灭 5000 个敌人',goal:5000,stat:'endKillRun',rew:4},
  {id:'army300',name:'千军万马',desc:'战场上同时有 300 名我军',goal:300,stat:'armyMax',rew:4},
  {id:'strike25',name:'一炮清场',desc:'一发迫击炮消灭 25 个敌人',goal:25,stat:'strikeMax',rew:4},
  {id:'air60',name:'烈焰长廊',desc:'一次地毯轰炸消灭 60 个敌人',goal:60,stat:'airMax',rew:4},
  {id:'boss300',name:'巨人坟场',desc:'累计击败 300 只 Boss',goal:300,stat:'bossKills',rew:4},
  {id:'tur5x5',name:'钢铁要塞',desc:'同时拥有 5 座 5 级炮塔',goal:5,stat:'tur5Max',rew:5},
  {id:'hellp',name:'炼狱无痕',desc:'噩梦难度第 15 夜及以后，壁垒满耐久守住一夜',goal:1,stat:'perfectHell',rew:5},
];

// ====== 关卡生成 ======
// ====== 难度 ======
const DIFF={
  easy:{mut:0.03,name:'简单',col:'#8ef04a',hp:.7,dmg:.7,cnt:.75,spd:.9,elite:.5,gold:1.25,kg:1.2,fence:1.4,rew:.7,desc:'共 10 夜。尸潮更少更弱、走得慢，开局金币和城墙都更多。适合熟悉玩法。'},
  normal:{mut:0.045,name:'普通',col:'#46e0e8',hp:1,dmg:1,cnt:1,spd:1,elite:1,gold:1,kg:1,fence:1,rew:1,desc:'共 12 夜。标准体验。'},
  hard:{mut:0.065,name:'困难',col:'#ffb040',hp:1.25,dmg:1.2,cnt:1.25,spd:1.06,elite:1.6,gold:1,kg:.85,fence:.85,rew:1.3,desc:'共 15 夜。敌人血更厚、打得更疼、数量更多，精英更常见；击杀金币更少。芯片奖励 ×1.3。'},
  hell:{mut:0.09,name:'噩梦',col:'#ff5a4a',hp:1.6,dmg:1.4,cnt:1.5,spd:1.12,elite:2.4,gold:.9,kg:.75,fence:.75,rew:1.8,desc:'共 20 夜。尸潮铺天盖地、更快更狠，精英成群，城墙更薄、金币更少。芯片奖励 ×1.8。'}};
const LVN={easy:10,normal:12,hard:15,hell:20},maxLv=d=>LVN[d||(G&&G.diff)||SAVE.diff]||12;
// 各难度的 Boss 夜与出场名单：简单只来一只；困难、噩梦会来多只
// 每个难度的 Boss 夜：[夜数, Boss 列表]（用数组而不是 {10:...}：Lua 运行层会把数字下标 +1，导致 Boss 提前一夜出现）
const BOSSES={easy:[[10,['king']]],normal:[[10,['king']],[12,['ogre']]],hard:[[10,['king','king']],[12,['ogre']],[15,['ogre','king']]],hell:[[10,['king','ogre']],[12,['ogre','ogre']],[15,['ogre','king']],[18,['king','king','ogre']],[20,['ogre','king','ogre']]]};
const bossOf=(L,d)=>{const arr=BOSSES[d||(G&&G.diff)||SAVE.diff]||BOSSES.normal;for(const e of arr)if(e[0]===L)return e[1].slice();return [];};
const isBossL=(L,d)=>bossOf(L,d).length>0;
const bossNames=(L,d)=>{const n={},o=[];for(const t of bossOf(L,d)){if(!n[t]){n[t]=0;o.push(t);}n[t]++;}return o.map(t=>ENEMY[t].name+(n[t]>1?` ×${n[t]}`:'')).join('、');};
// ×0.64（两次各减两成）：同屏数量减少减轻硬件压力（营房出兵间隔同步 ×1.25，难度基本不变）
// 敌人数量少了，但炮塔和技能伤害没变，相对变强；敌人血量 ×EHP_K 补回来
const CNT_K=.64,KILL_G=1.5625,EHP_K=1.15;// 击杀金币同步 ×1/0.64，每夜总收入不变
const waveTotal=(L,dd)=>Math.max(6,Math.round(CNT_K*20*Math.pow(1.5,Math.min(L,10)-1)*(1+.1*Math.max(0,L-10))*DR(dd.cnt,L)*ERL(L,'cnt')));
const DK=['easy','normal','hard','hell'],DF=()=>DIFF[(G&&G.diff)||SAVE.diff]||DIFF.normal;
const RDIFF=()=>DIFF[(G&&G.diff)||SAVE.diff]?((G&&G.diff)||SAVE.diff):'normal';
// 前两夜难度效果逐步生效（第 1 夜 50%、第 2 夜 75%、第 3 夜起 100%），避免一开局就卡死
// 难度系数逐夜加满：第 1 夜 20%、第 2 夜 40%……第 5 夜起 100%（原来第 3 夜就加满，困难/噩梦开局太陡）
const DR=(v,L)=>v<1?v:1+(v-1)*Math.min(1,L/5);// 简单难度的减弱系数（<1）从第 1 夜就全额生效
// 前三夜（无尽前三波）专门减压，所有难度都生效，避免新玩家一上来就被劝退
const EARLY1={cnt:.6,hp:.65,dmg:.6,gold:40},EARLY2={cnt:.7,hp:.75,dmg:.7,gold:30},EARLY3={cnt:.85,hp:.88,dmg:.85,gold:20};
// 按夜数直接判断（不用数字下标：Lua 运行层会把数字下标 +1）
const ERL=(L,k)=>{const e=L===1?EARLY1:L===2?EARLY2:L===3?EARLY3:null;return e?e[k]:k==='gold'?0:1;};
// 敌人种类权重（相对值，会归一化）：普通种类权重接近，避免后期被某一种刷屏；精英按难度系数缩放
const MIXW=L=>{const a=[['rat',Math.max(.55,1.3-L*.06)]],el=DF().elite,lt=Math.min(L,14);
  if(L>=2){a.push(['runner',.42+lt*.012]);a.push(['crawler',.4]);}
  if(L>=3){a.push(['miner',.4]);a.push(['beetle',.3+lt*.012]);}
  if(L>=4){a.push(['hazmat',.38+lt*.01]);a.push(['crow',.22+lt*.01]);}
  if(L>=5)a.push(['spitter',Math.min(.2,.06+(L-5)*.02)*el]);if(L>=6)a.push(['toxic',Math.min(.17,.05+(L-6)*.018)*el]);if(L>=7)a.push(['brute',Math.min(.17,.05+(L-7)*.02)*el]);
  return a;};
// 每一批尸潮都给各种类权重加随机扰动，让每批的组成都不一样
function mixFor(L){const a=MIXW(L).map(([t,w])=>[t,w*rand(.5,1.5)]);let sm=0;for(const x of a)sm+=x[1];return a.map(([t,w])=>[t,w/sm]);}
function pickType(mx){const r=Math.random();let acc=0;for(const [tp,pp] of mx){acc+=pp;if(r<acc)return tp;}return mx[mx.length-1][0];}
const MIX=L=>mixFor(L);
function genLevel(L){
  const ev=[], total=waveTotal(L,DF()), dur=35+Math.min(L,12)*3, waves=Math.max(4,Math.round(dur/7));
  for(let w=0;w<waves;w++){
    const t=3+w*(dur/waves), n=Math.max(1,Math.round(total/waves*(0.6+0.8*w/(waves-1))));
    const mx=mixFor(L);
    for(let i=0;i<n;i++){
      const type=pickType(mx);
      ev.push({t:t+Math.random()*2.5,type,lane:(Math.random()*5)|0});
    }
  }
  bossOf(L).forEach((t,k)=>ev.push({t:13+k*26,type:t,lane:[2,1,3][k%3]}));
  return ev.sort((a,b)=>a.t-b.t);
}

// ====== 无尽模式 ======
// 第 n 波：敌人种类按 n 解锁（同战役夜数），数量线性增长、血量随 G.L=n 成长；每 5 波出现 Boss，越往后越多
function genWave(n,t0){const ev=[],dd=DF(),total=Math.max(6,Math.round(CNT_K*(14+n*5+Math.pow(n,1.3))*DR(dd.cnt,n)*ERL(n,'cnt'))),dur=22+Math.min(n,25)*1.2,bursts=Math.max(3,Math.min(7,2+Math.round(n/3)));
  for(let w=0;w<bursts;w++){const t=t0+w*(dur/bursts),k=Math.max(1,Math.round(total/bursts*(.6+.8*w/Math.max(1,bursts-1))));
    const mx=mixFor(n);for(let i=0;i<k;i++){const type=pickType(mx);ev.push({t:t+Math.random()*2.5,type,lane:(Math.random()*5)|0});}}
  if(n%5===0){const nb=1+Math.floor(n/15);for(let k=0;k<nb;k++)ev.push({t:t0+6+k*20,type:(n/5+k)%2?'king':'ogre',lane:[2,1,3][k%3]});}
  return ev.sort((a,b)=>a.t-b.t);}
const endDiff=()=>DIFF[SAVE.endDiff]?SAVE.endDiff:'normal',endBest=d=>(SAVE.endBest&&SAVE.endBest[d||endDiff()])||0;
function startEndless(){startLevel(1,false,true);}
function nextWave(){G.wave++;endStat();G.L=G.wave;G.events=genWave(G.wave,G.t+6);G.evI=0;G.total=G.events.length;G.banter=4;sfx('start',.6);
  if(G.wave%3===1&&G.wave>1){buffOpts=rollBuffs();if(buffOpts.length){state='buffing';show('buff');}}}
function endStat(){const w=G.wave-1;stMax('endWave',w);if(G.diff==='hell')stMax('endWaveHell',w);stMax('endKillRun',G.kills);if(w>(G.stW||0)){stAdd('endWaves',w-(G.stW||0));G.stW=w;}checkAch();}
// ====== 新手教学 ======
const TUT=[
  {tap:1,who:'旁白',text:'核冬之后第七年。沙暴里传来连成一片的低吼——亡潮又来了。你是第七避难所新上任的守备长，身后是三百多名幸存者。'},
  {tap:1,who:'老鬼',text:'新来的守备长？我叫老鬼，守这堵墙十年了。看见右边沙暴里那片黑影没？那就是亡潮，它们只认一件事：撞开我们的壁垒。',tip:'左上角的蓝条是壁垒耐久，归零就失守。'},
  {tap:1,who:'老鬼',text:'左边这片方格是营房地基。有营房才有人手，有人手才守得住墙。金币在顶栏，省着点花。'},
  {who:'老鬼',text:'先盖一座拾荒营。别小看那帮拾荒的，一把扳手照样能敲碎丧尸的脑壳。',tip:'底栏选中「拾荒营」（已选中），点一块空地基，再点「确认建造」。',tg:()=>[BTN.build[0],cellR(0,0)],enter:()=>{G.sel='chick';tutGold(60);},done:()=>hutN()>=1},
  {who:'瞭望哨',text:'东边有动静！四只感染者摸过来了！',tip:'营房会定时派人出门迎战，看拾荒者把它们收拾掉。',enter:()=>{for(const b of G.grid.flat())if(b)b.tm=[UNIT[b.type].every*.9];tutSpawn([['rat',1],['rat',2],['rat',3],['rat',2]],1.5,600,.8);},done:()=>G.kills>=4},
  {who:'老鬼',text:'干得不赖。丧尸兜里总能翻出点金币——再盖一座拾荒营，人手越多墙越稳。',tip:'再建一座拾荒营（点空地基 → 确认建造）。',tg:()=>[cellR(0,1),cellR(1,0)],enter:()=>tutGold(70),done:()=>hutN()>=2},
  {who:'老鬼',text:'两座营房各干各的太浪费。并成一座，老手带新兵，原来的人照样出、出得更快，还能练出更硬的二阶兵。',tip:'按住一座营房，拖到另一座同类同级的营房上松手。',tg:()=>hutRects(),done:()=>G.grid.flat().some(b=>b&&b.lvl>=2)},
  {who:'老鬼',text:'自己的兵自己得心里有数：多久出一个、能扛几下、能打多狠。',tip:'点一下营房查看属性，也能在面板里拆除。',tg:()=>hutRects(),done:()=>G.info&&G.info.k==='hut'},
  {who:'工程师小周',text:'守备长！围墙上的炮位我连夜修好了，就差一门炮。机枪塔最实在，天上地下都能打。',tip:'点围墙上的黄黑条纹空位，建一座机枪塔（最多 5 座）。',tg:()=>[slotR(2)],enter:()=>{tutGold(120);G.info=null;},done:()=>turCount()>=1},
  {who:'工程师小周',text:'再给我点金币，我把枪管换成双联的，保证它更凶！',tip:'点炮塔，在面板里把它升到 2 级。',tg:()=>G.tur.map((t,i)=>t?slotR(i):null).filter(r=>!!r),enter:()=>{tutGold(200);G.turMenu=-1;},done:()=>G.tur.some(t=>t&&t.lvl>=2)},
  {who:'瞭望哨',text:'一大群挤成一堆过来了！老鬼，上炮！',tip:'点底栏的「迫击炮」，再点丧尸群标定炮击点。（正式游戏里需要在避难所升级中解锁）',tg:()=>[BTN.pumpkin],enter:()=>{TUTP=true;G.cdP=0;G.info=null;tutSpawn([['rat',1],['rat',1],['rat',2],['rat',2],['rat',3],['crawler',2]],.5,700,.15);},done:()=>G.cdP>0},
  {who:'瞭望哨',text:'沙暴后面……是大部队！疾跑者、臃肿者全来了！',tip:'守住最后一波，撑到天亮！',enter:()=>{tutGold(150);tutSpawn([['rat',0],['rat',1],['rat',2],['rat',3],['rat',4],['runner',1],['runner',3],['crawler',2],['beetle',2],['rat',1],['rat',3],['runner',0],['beetle',4]],3,860,.9);},done:()=>G.evI>=G.events.length&&G.enemies.length===0,last:1},
];
const TUT_WHO={'旁白':'#a8b4bc','老鬼':'#ff9a4a','瞭望哨':'#46e0e8','工程师小周':'#8ef04a'};
const cellR=(r,c)=>({x:GX[c]-3,y:CY(r)-3,w:CS+6,h:CS+6}),slotR=i=>({x:FENCE_X-6,y:laneY(i)-22,w:WALL_W+12,h:44});
const hutN=()=>G.grid.flat().filter(b=>!!b).length;
function hutRects(){const o=[];for(let r=0;r<ROWS;r++)for(let c=0;c<COLS;c++)if(G.grid[r][c])o.push(cellR(r,c));return o;}
function tutGold(n){if(G.gold<n)G.gold=n;}
function tutSpawn(list,t0,x,gap){list.forEach(([type,lane],k)=>G.events.push({t:G.t+t0+k*(gap||1.1),type,lane,x}));G.total=G.events.length;}
function startTutorial(){TUTP=false;startLevel(1,false,'tut');G.tut=true;G.step=-1;G.banter=0;G.events=[];G.evI=0;G.total=0;G.fence=G.fenceMax=Math.max(G.fenceMax,200);G.gold=60;tutNext();}
function tutNext(){G.step++;const s=TUT[G.step];if(!s)return;G.stepT=0;if(s.enter)s.enter();if(G.step>0)sfx('coin',.5,.1);}
function tutTick(dt){const s=TUT[G.step];if(!s)return;G.stepT+=dt;if(!s.tap&&s.done&&s.done()){if(s.last){G.over=true;G.won=true;G.endT=2.5;G.cheer=true;sfx('win',1,1);}else tutNext();}}
function drawTutorial(tt){const s=TUT[G.step];if(!s)return;
  if(s.tg){const pl=.5+.5*Math.sin(tt*6);for(const r of s.tg()){if(!r)continue;ctx.globalAlpha=.55+.45*pl;ctx.strokeStyle='#e8c040';ctx.lineWidth=3;ctx.strokeRect(r.x-2-pl*2,r.y-2-pl*2,r.w+4+pl*4,r.h+4+pl*4);
    ctx.fillStyle='#e8c040';const ax=r.x+r.w/2,ay=r.y-10-pl*5;ctx.beginPath();ctx.moveTo(ax-7,ay-8);ctx.lineTo(ax+7,ay-8);ctx.lineTo(ax,ay);ctx.closePath();ctx.fill();}ctx.globalAlpha=1;}
  const w=620,x=(W+FENCE_X)/2-w/2+10,ls=uWrap(s.text,15,w-40),ts=s.tip?uWrap('操作：'+s.tip,14,w-40):[],h=44+ls.length*22+(ts.length?ts.length*20+6:0)+(s.tap?16:0);
  const py=s.tg&&s.tg().some(r=>r&&r.y<FIELD_T+14+h+20&&r.x+r.w>x)?FIELD_B-h-10:FIELD_T+14,wc=TUT_WHO[s.who]||'#e8c040';
  P('#05080a',x-2,py-2,w+4,h+4);P('rgba(20,26,32,.95)',x,py,w,h);P(wc,x,py,4,h);
  txt(s.who,x+16,py+15,wc,16);txt(`新手教学 ${G.step+1}/${TUT.length}`,x+w-12,py+15,'#6a747e',12,'right');
  ls.forEach((l,i)=>txt(l,x+16,py+38+i*22,'#e6eef0',15));
  ts.forEach((l,i)=>txt(l,x+16,py+38+ls.length*22+6+i*20,'#e8c040',14));
  if(s.tap)txt('点击任意处继续',x+w-12,py+h-12,'#8ef04a',13,'right');}
// ====== 空间分桶 ======
const CELL=48,BW=22,BH=12;
const EB=Array.from({length:BW*BH},()=>[]), UB=Array.from({length:BW*BH},()=>[]);
/** @param {any[][]} B @param {any[]} list */
function fill(B,list){for(let i=0;i<B.length;i++)B[i]=[];for(const e of list){if(e.dead===true)continue;B[clamp(e.x/CELL|0,0,BW-1)+clamp(e.y/CELL|0,0,BH-1)*BW].push(e);}}
/** @param {any[][]} B @param {number} x @param {number} y @param {number} R @param {any} [filter] */
function nearest(B,x,y,R,filter){
  const c0=clamp((x-R)/CELL|0,0,BW-1),c1=clamp((x+R)/CELL|0,0,BW-1),r0=clamp((y-R)/CELL|0,0,BH-1),r1=clamp((y+R)/CELL|0,0,BH-1);
  let best=null,bd=R*R;
  for(let cy=r0;cy<=r1;cy++)for(let cx=c0;cx<=c1;cx++){const arr=B[cx+cy*BW];for(let j=0;j<arr.length;j++){const e=arr[j];
    if(e.dead===true)continue; const dx=e.x-x,dy=e.y-y,d=dx*dx+dy*dy; if(d<bd&&(!filter||filter(e))){bd=d;best=e;}}
  }
  return best;
}

// ====== 统计与成就 ======
const st=k=>SAVE.st[k]||0;
const stAdd=(k,v=1)=>{SAVE.st[k]=st(k)+v;};
const stMax=(k,v)=>{if(v>st(k))SAVE.st[k]=v;};
const achVal=a=>a.stat==='talSum'?Object.values(SAVE.tal).reduce((s,v)=>s+v,0):a.stat==='bossKills'?st('k_king')+st('k_ogre'):st(a.stat);

// 成就奖励改为手动领取：ach 记录是否达成，achC 记录是否已领取（老存档迁移时视为已领）
// 已解锁：已领取的永久算数；未领取的需要当前进度仍达到目标（目标调高后老存档不会直接白拿）
const achOk=a=>!!SAVE.ach[a.id]&&(!!SAVE.achC[a.id]||achVal(a)>=a.goal);
const achUnclaimed=()=>ACH.filter(a=>achOk(a)&&!SAVE.achC[a.id]);
function achClaim(list){let n=0;for(const a of list){if(!achOk(a)||SAVE.achC[a.id])continue;SAVE.achC[a.id]=1;SAVE.tp=(SAVE.tp||0)+a.rew;n+=a.rew;}
  if(n){sfx('coin',.9,.1);sfx('ach',.6,.3);toast(`领取成功：+${n} 天赋点（在主菜单「天赋」里使用）`);persist();}}
function checkAch(){
  let any=false;
  // 目标调高后：已解锁但还没领取、又达不到新目标的成就，收回解锁状态（已领取的不受影响）
  for(const a of ACH)if(SAVE.ach[a.id]&&!(SAVE.achC&&SAVE.achC[a.id])&&achVal(a)<a.goal){delete SAVE.ach[a.id];any=true;}
  for(const a of ACH)if(!SAVE.ach[a.id]&&achVal(a)>=a.goal){SAVE.ach[a.id]=1;any=true;sfx('ach',.8,.5);toast(`成就达成：<b>${a.name}</b>　可到主菜单「成就」领取 ${a.rew} 天赋点`);}
  if(any)persist();
}

// ====== 游戏状态 ======
let state='menu', G=null, drag=null;
const ASH=Array.from({length:90},()=>({x:Math.random()*W,y:Math.random()*H,v:rand(6,18),s:Math.random()<.3?1:.5}));
const unlocked=t=>!UNIT[t].lock||T(UNIT[t].lock)>0;
const campCount=()=>SAVE.camp&&SAVE.camp.grid?SAVE.camp.grid.flat().filter(x=>!!x).length:0;
const campTur=()=>SAVE.camp&&SAVE.camp.tur?SAVE.camp.tur.filter(x=>!!x).length:0;
// 炮塔
const TUR_MAX=5,TURX=FENCE_X+WALL_W/2;
const turCount=()=>G.tur.filter(x=>!!x).length;
const turCost=k=>Math.round(TT[k].cost*Math.pow(1.4,turCount()));
const upCost=(k,l)=>Math.round(TT[k].cost*[.9,1.8,8,14][l-1]);
// 炮塔 4 级：射程 +50%；5 级：再加攻击 +50%（4/5 级的造型和弹道同 3 级）
const TUR_MAX_LV=5,turRng=tu=>TT[tu.k].range*(1+.05*T('turrng'))*(tu.lvl>=4?1.5:1);
const turMult=(l,k)=>TLM[Math.min(l,3)-1]*(l>=5?1.5:1)*(1+.25*T('tur'))*(1+.15*B('tur'))*(1+.015*GT('g_'+k));
function turSlotAt(p){if(p.x<FENCE_X-12||p.x>FENCE_X+WALL_W+12)return -1;for(let i=0;i<5;i++)if(Math.abs(p.y-laneY(i))<24)return i;return -1;}
const newTur=(k,l)=>({k,lvl:l,ang:0,cd:.4,rt:0,rec:0,mz:0,glow:0,fire:0,tgt:null,salvo:0,st:0});
/** @param {any} o @param {number} dx @param {number} dy @param {number} sp @param {number} dt */
function steer(o,dx,dy,sp,dt){
  const d=hyp(dx,dy)||1,k=Math.min(1,dt*3.5);
  o.vx+=(dx/d*sp-o.vx)*k;o.vy+=(dy/d*sp-o.vy)*k;o.x+=o.vx*dt;o.y+=o.vy*dt;
  const v=hyp(o.vx,o.vy);o.wp+=v*dt/ANIM[o.kind].stride;o.mv=v>1.5;
  if(o.vx>1)o.face=1;else if(o.vx<-1)o.face=-1;
}
const halt=o=>{o.vx=0;o.vy=0;};
function startLevel(L,keep,endless){
  ENDLESS=!!endless;if(ENDLESS)EBUF={};
  if(!keep){if(!endless)SAVE.battle=null;else if(endless!=='tut')SAVE.ebattle=null;persist();}/* 战役和无尽各有一份进行中的战斗存档，互不覆盖 */
  if(!DIFF[SAVE.diff])SAVE.diff='normal';const RD=endless==='tut'?'normal':endless?endDiff():(keep&&SAVE.battle&&SAVE.battle.diff||SAVE.diff),dfc=DIFF[RD];
  const fenceMax=Math.round((100+50*T('fence'))*dfc.fence*(1+.15*B('fence'))*(1+.015*GT('g_fence'))),camp=ENDLESS?null:SAVE.camp;
  const mkB=s=>s&&UNIT[s.type]&&unlocked(s.type)?{type:s.type,lvl:clamp(s.lvl|0,1,HUT_MAX),timer:UNIT[s.type].every*.7,pulse:.3}:null;
  const grid=Array.from({length:ROWS},()=>Array.from({length:COLS},()=>null)),cg=camp&&camp.grid;
  if(cg&&cg.length===ROWS&&cg[0]&&cg[0].length===COLS){for(let r=0;r<ROWS;r++)for(let c=0;c<COLS;c++)grid[r][c]=mkB(cg[r][c]);}
  else if(cg){let k=0;for(const s of cg.flat()){const b=mkB(s);if(b&&k<ROWS*COLS){grid[k/COLS|0][k%COLS]=b;k++;}}}
  const tur=[0,1,2,3,4].map(i=>{const s=camp&&camp.tur?camp.tur[i]:0;if(!s)return null;
    if(typeof s==='number')return newTur('gun',clamp(s,1,3));return TT[s.k]?newTur(s.k,clamp(s.l|0,1,TUR_MAX_LV)):null;});
  const bought={chick:0,goose:0,rabbit:0,cow:0};
  if(camp&&camp.bought)for(const k in bought)bought[k]=camp.bought[k]|0;
  G={L,diff:RD,t:0,events:null,evI:0,gold:Math.round((90+30*T('purse'))*dfc.gold)+40*B('gold')+3*GT('g_gold')+(endless?0:ERL(L,'gold')),fence:fenceMax,fenceMax,
     grid,tur,units:[],enemies:[],proj:[],rk:[],ep:[],shells:[],parts:[],rings:[],fx:[],dying:[],timers:[],gfx:[],domes:[],pools:[],spikes:[],
     kills:0,sel:'chick',bought,paused:false,speed:SAVE.opt.fast?2:1,slow:0,turMenu:-1,
     cdP:0,cdS:0,cdA:0,armA:false,planes:[],bombs:[],fires:[],armed:false,info:null,confirm:null,adGold:0,shake:0,flash:0,banter:4,over:false,endT:0,won:false,cheer:false,decals:[],hitFlash:0,statT:0};
  if(endless==='tut')G.events=[];else if(ENDLESS){G.endless=true;G.wave=1;G.events=genWave(1,3);G.banter=4;}else G.events=genLevel(L);
  G.total=G.events.length; state='play'; drag=null; hideAll();sfx('start',.8);
}
const costOf=t=>Math.round(UNIT[t].cost*Math.pow(1.35,G.bought[t])*Math.pow(.92,B('cheap'))*(1-.04*T('ration')));
// 4 级：产出与 3 级相同，兵种属性 +50%；5 级：在 4 级基础上出兵速度 +50%（间隔 ÷1.5）
const PROD=[[[1,1,1]],[[1,1/1.6,1],[2,1.4,1]],[[1,.5,1],[2,1/1.2,1],[3,1.2,1]],[[1,.5,1],[2,1/1.2,1],[3,1.2,1]],[[1,.5/1.5,1],[2,1/1.8,1],[3,.8,1]]],TIERC=['#c4ccd4','#46e0e8','#e8c040'];
const HUT_MAX=5,HUT_PW=l=>l>=4?1.5:1,mergeFee=l=>l===4?480:l===5?840:0;// 合并成 4 级 / 5 级要额外付的金币，合并到 2、3 级免费
// 注意：不要用数字当键的对象（如 {4:480}）——Lua 运行层会把数字下标 +1，查表会错位
const outCount=b=>(1+(b.type==='chick'?T('brood'):0))*(1<<(b.lvl-1));



function mkEnt(kind,x,y,face,spd){return{kind,x,y,ly:y,ofs:rand(-14,14),seed:Math.random()*10,dead:false,at:Math.random()*2,wp:Math.random()*4,atkT:-1,hf:0,mv:false,face,muzzle:0,vx:spd*face*.5,vy:0};}
function spawnUnit(type,r,tier=1,pw=1){
  if(G.units.length>=400) return;
  sfx('spawn',.5,.25);
  if(!SAVE.seen['u_'+type+tier]){SAVE.seen['u_'+type+tier]=1;if(type!=='chick'||tier>1)toast(`新角色：<b>${tier} 级${UNIT[type].cn}</b>（已收录图鉴）`);}
  const d=UNIT[type],tm=TM[tier-1],gt=1+.01*GT('g_'+type),hm=(1+0.15*T('hp'))*tm*(1+.12*B('hp'))*gt*pw,dm=(1+0.15*T('dmg'))*tm*(1+.12*B('dmg'))*gt*pw,y=rowY(r)+rand(-26,26);
  G.units.push(Object.assign(mkEnt(type,SPAWN_X+rand(0,22),y,1,d.spd),{sk:type+tier,tier,hp:d.hp*hm,mhp:d.hp*hm,dmg:d.dmg*dm,range:d.range*(tier===3&&d.ranged?1.25:1),spd:d.spd*TS[tier-1]*(1+.1*B('move'))*rand(.9,1.1),atk:d.atk/(1+.1*B('atk')),
    air:d.air,ranged:d.ranged,knock:d.knock,cd:rand(0,.5),rt:0,tgt:null}));
  if(type==='cow'&&tier>=2){const u=G.units[G.units.length-1];u.art=true;u.ranged=true;u.range=tier===3?175:150;u.atk=(tier===3?2.6:2.4)/(1+.1*B('atk'));}
}
function spawnEnemy(ev){
  const d=ENEMY[ev.type],df=DF(),sc=1+0.15*(G.L-1)+0.1*Math.max(0,G.L-10),hs=sc*DR(df.hp,G.L)*EHP_K*ERL(G.L,'hp');
  if(!SAVE.seen[ev.type]){SAVE.seen[ev.type]=1;if(ev.type!=='rat')toast(`新敌人：<b>${d.name}</b>（已收录图鉴）`);}
  const e=Object.assign(mkEnt(ev.type,ev.x||W+18,laneY(ev.lane)+(d.boss?0:rand(-38,38)),-1,d.spd),{hp:d.hp*hs,maxhp:d.hp*hs,dmg:d.dmg*(d.boss?1:sc)*DR(df.dmg,G.L)*ERL(G.L,'dmg'),
    spd:d.spd*df.spd*rand(.9,1.1),atk:d.atk,range:d.range,gold:d.gold,fly:!!d.fly,boss:!!d.boss,elite:!!d.elite,armor:d.armor||0,ranged:!!d.ranged,cd:0,rt:0,tgt:null});
  if(!d.boss&&G.L>=2&&Math.random()<df.mut*(1+0.04*(G.L-2))){e.mut=true;e.hp*=3;e.maxhp*=3;e.dmg*=1.8;e.spd*=1.35;e.atk*=.7;e.armor=1-(1-e.armor)*.85;e.gold*=4;
    if(!G.mutSeen){G.mutSeen=true;sfx('mutant');toast('<b>变异丧尸</b>出现！浑身泛绿光，血量、攻击、速度大幅强化');}}
  e.vx=-e.spd;G.enemies.push(e);if(e.boss)sfx('roar',1,.5);
}
function burst(x,y,col,n,sp=80){
  for(let i=0;i<n&&G.parts.length<600;i++){const a=Math.random()*6.28,v=rand(sp*.3,sp);
    G.parts.push({x,y,vx:Math.cos(a)*v,vy:Math.sin(a)*v-20,life:rand(.3,.7),col});}
}
function frameOf(o){
  const SP=SPR[o.sk||o.kind],A=ANIM[o.kind];
  if(o.chT!==undefined&&o.chT>0&&SP.cheer)return SP.cheer[((o.chT*8)|0)%4];
  if(o.atkT>=0)return SP.atk[Math.min(3,(o.atkT/A.dur*4)|0)];
  if(o.mv&&!A.hover)return SP.walk[(((o.wp|0)%4)+4)%4];
  return SP.idle[((((o.at*A.br+o.seed)|0)%4)+4)%4];
}
// 疾跑者死后：背上的绿光灯罐过载闪烁 0.3 秒后爆炸，炸伤附近的人类（离壁垒很近时也会炸到壁垒）
const RUN_R=50;
function runnerBlast(e){const x=e.x,y=e.y,dmg=e.dmg*2.5;
  G.fx.push({k:'runlamp',x:x-4*e.face,y:y-14*SC,life:.3,max:.3});sfx('zap',.3,.05);
  after(.3,()=>{// 灯罐炸裂：绿色荧光液体向四周喷溅，落地留下一滩滩液渍
    sfx('splash',.8,.05);G.shake=Math.max(G.shake,.25);G.fx.push({k:'boom',x,y:y-10,r:20,life:.5,max:.5,green:true});
    for(let k=0;k<34&&G.parts.length<600;k++){const a=rand(-3.05,-.1),v=rand(80,250);G.parts.push({x:x+rand(-3,3),y:y-10,vx:Math.cos(a)*v,vy:Math.sin(a)*v-30,life:rand(.45,.8),col:['#8ef04a','#b8ff50','#4a8a2a','#e8ffc0'][k%4],g:420});}
    for(let k=0;k<3&&G.parts.length<600;k++)G.parts.push({x:x-4,y:y-12,vx:rand(-30,30),vy:-rand(150,220),life:.6,col:'#5a6a5a',g:420});
    const sp=[];for(let k=0;k<13;k++){const a=Math.random()*6.283,d=rand(4,RUN_R*.95);sp.push([Math.cos(a)*d,Math.sin(a)*d*.45,rand(1.5,4.5),Math.random()]);}
    {let ns=0;for(const g of G.gfx)if(g.k==='splat')ns++;if(ns<8)G.gfx.push({k:'splat',x,y,sp,life:3,max:3});}
    for(const u of G.units){if(u.dead)continue;const d=hyp(u.x-x,(u.y-y)*1.4);if(d<RUN_R)hitUnit(u,dmg*(1-d/RUN_R*.5));}
    if(x<FENCE_X+WALL_W+40)damageFence(dmg*.6);});}
function hitEnemy(e,dmg){
  if(e.dead)return; if(e.armor)dmg*=1-e.armor; e.hp-=dmg; e.hf=.08;
  if(e.hp<=0){e.dead=true;G.kills++;stAdd('kills');stAdd('k_'+e.kind);if(e.elite)stAdd('k_elite');G.gold+=Math.floor(e.gold*KILL_G*(1+0.4*T('bounty'))*(1+.15*B('bounty'))*DF().kg+Math.random());addDecal('z',e.x,e.y+1,e.boss?2.4:e.kind==='brute'||e.kind==='beetle'?1.3:e.mut?1.2:1);addDying(e);
    burst(e.x,e.y-9,e.kind==='crow'?'#3a2e24':e.kind==='beetle'?'#b0bc8a':'#8ef04a',e.boss?80:6);
    if(e.kind==='crow')burst(e.x,e.y-36,'#8a3a2e',4,60);
    if(e.kind==='rat')burst(e.x,e.y-9,'#5e7a52',3,50);
    if(e.kind==='runner')runnerBlast(e);
    if(e.kind==='hazmat'){G.pools.push({x:e.x,y:e.y+2,r:18,life:2.6,max:2.6,dmg:e.dmg*.3});G.gfx.push({k:'gas',x:e.x,y:e.y-8,life:2.4,max:2.4,r:24});burst(e.x,e.y-12,'#b04a32',5,60);}
    if(e.boss){G.shake=1;G.flash=.4;if(G.endless)stAdd('endBoss');}}
}
function hitUnit(u,dmg){if(u.dead)return;dmg*=Math.pow(.92,B('armor'))*(1-.04*T('armor'));if(u.tier===3&&u.kind==='goose')dmg*=.5;if(G.domes.length&&domeCover(u)){dmg*=.4;if(Math.random()<.5)sparks(u.x,u.y-14,'#d0fcff',2,50);}u.hp-=dmg;u.hf=.08;if(u.hp<=0){u.dead=true;if(u.kind==='cow'){carBoom(u);return;}addDecal('h',u.x,u.y+1,1);addDying(u);burst(u.x,u.y-9,u.kind==='chick'?'#c0602e':u.kind==='rabbit'?'#3f7a2a':u.kind==='cow'?'#e8c040':'#9aa2aa',4,50);}}
function startAtk(o,t){o.atkT=0;o.hit=false;o.pend=t;}
// 战车炮击：主炮平射，炮弹沿直线高速飞向目标，命中第一个挡路的敌人或到达目标点即范围爆炸
function fireShell(u,t){const ox=u.x+(u.tier===3?48:34)*u.face,oy=u.y-(u.tier===3?30:24),n=u.tier===3?2:1;sfx('cannon',.75,.08);
  for(let k=0;k<n;k++){const tx=t.x+(t.vx||0)*.25,ty=aimY(t)+(k?3:0),d=hyp(tx-ox,ty-oy);
    G.shells.push({sx:ox,sy:oy,tx,ty,k:-k*.15,dur:Math.max(.2,d/300),h:0,dmg:u.dmg*(n>1?.75:1.05),r:u.tier===3?32:28,x:ox,y:oy,gy:t.y});}
  burst(ox,oy,'#fff0a0',7,70);burst(ox,oy+3,'#ff8a3a',5,50);smoke(ox,oy,3,'#6a6460');u.muzzle=.12;u.x-=3*u.face;}
function updShells(dt){for(const s of G.shells){s.k+=dt/s.dur;if(s.k<0)continue;const k=Math.min(1,s.k);s.px=s.x;s.py=s.y;s.x=s.sx+(s.tx-s.sx)*k;s.y=s.sy+(s.ty-s.sy)*k-Math.sin(k*Math.PI)*s.h;
    if(G.parts.length<880)G.parts.push({x:s.x+rand(-1,1),y:s.y+rand(-1,1),vx:rand(-3,3),vy:-6,life:.45,col:'#9a9086',g:0});
    if(s.k>0){G.fx.push({k:'trail',x0:s.px,y0:s.py,x1:s.x,y1:s.y,life:.32,max:.32});}
    if(s.k<1)for(const e of G.enemies){if(e.dead||e.fly)continue;if(Math.abs(e.x-s.x)<9&&Math.abs(aimY(e)-s.y)<12){s.k=1;s.tx=s.x;s.ty=s.y;s.gy=e.y;break;}}
    if(s.k>=1){s.done=true;const gy=s.gy===undefined?s.ty:s.gy;for(const e of G.enemies){if(e.dead||e.fly)continue;const d=hyp(e.x-s.tx,(e.y-gy)*1.4);if(d<s.r){hitEnemy(e,s.dmg*(d<s.r*.4?1:.7));if(!e.dead&&!e.boss)e.x+=6;}}
      boomFx(s.tx,s.ty,16);dust(s.tx,gy+2,26,'#5a4a3a');}}
  G.shells=G.shells.filter(s=>!s.done);}
function unitStrike(u){
  const t=u.pend; if(!t||t.dead)return;
  if(u.tier===3&&SKL[u.kind]&&skillReady(u)&&Math.random()<SKL[u.kind].p*(1+.3*B('skill'))){castUnitSkill(u,t);if(u.kind!=='goose')return;}
  if(u.art){const dd=hyp(t.x-u.x,t.y-u.y);if(dd>42){fireShell(u,t);return;}}
  if(u.ranged&&!u.art){const mz=MZ[(u.tier||2)-1];u.mzx=mz[0];u.mzy=mz[1];sfx(u.tier===3?'rocket':'shot_rifle',u.tier===3?.6:.55,.05);
    if(u.tier===3){for(let k=0;k<3;k++)G.proj.push({x:u.x+mz[0]*u.face,y:u.y-mz[1]+(k-1)*1.5,t,dmg:u.dmg*.65,delay:k*.07});}
    else G.proj.push({x:u.x+mz[0]*u.face,y:u.y-mz[1],t,dmg:u.dmg});u.muzzle=.09;}
  else{sfx(u.kind==='cow'?'hit_crash':u.kind==='goose'&&u.tier===3?'hit_shock':u.kind==='chick'?'hit_blunt':'hit_slash',.6,.05);hitEnemy(t,u.dmg);sparks(t.x,aimY(t),'#fff0c0',2,60);G.fx.push({k:'slash',x:u.x+10.5*u.face,y:u.y-13.5,dir:u.face,life:.16,max:.16,big:u.kind==='cow'||u.tier===3});
    if(u.tier===3&&(u.kind==='chick'||u.kind==='goose')){const R2=u.kind==='chick'?26:22,mul=u.kind==='chick'?.6:.7;let n=0;
      for(const e of G.enemies){if(e===t||e.dead||e.fly)continue;if(hyp(e.x-t.x,e.y-t.y)<R2){hitEnemy(e,u.dmg*mul);if(u.kind==='goose'){if(!e.boss)e.slowT=.8;G.fx.push({k:'bolt',pts:boltPath([[t.x,aimY(t)],[e.x,aimY(e)]]),life:.16,max:.16});burst(e.x,aimY(e),'#d0fcff',2,40);if(++n>=2)break;}}}
      if(u.kind==='goose'){if(!t.boss)t.slowT=.8;burst(t.x,aimY(t),'#46e0e8',4,50);}
      if(u.kind==='chick'){G.rings.push({x:t.x,y:t.y-4,life:.25,max:.25,col:'#e8c040',rr:16});burst(t.x,t.y-2,'#9a8a6a',6,60);}}
    if(u.knock&&!t.boss){t.x+=u.tier===3?32:24;burst(t.x,t.y-6,'#ffb040',3,40);}}
}
function enemyStrike(e){
  const t=e.pend;
  if(e.elite&&SKL[e.kind]&&skillReady(e)&&Math.random()<SKL[e.kind].p&&(t==='fence'||(t&&!t.dead))&&castEnemySkill(e,t))return;
  if(e.ranged){const fence=t==='fence';if(!fence&&(!t||t.dead))return;const tx=fence?FENCE_X+WALL_W+4:t.x,ty=fence?e.y-14:t.y-8,sx=e.x+8*e.face,sy=e.y-18;
    sfx('spit',.6,.08);G.ep.push({x:sx,y:sy,sx,sy,tx,ty,k:0,dur:Math.max(.25,hyp(tx-sx,ty-sy)/170),dmg:e.dmg,fence});return;}
  if(t==='fence'){damageFence(e.dmg);
    if(e.fly){G.fx.push({k:'slash',x:FENCE_X+WALL_W+8,y:e.y-22,dir:-1,life:.16,max:.16,red:true});burst(FENCE_X+WALL_W+4,e.y-20,'#5a3a20',3,40);}
    else{G.fx.push({k:'slash',x:e.x-10.5,y:e.y-13.5,dir:-1,life:.16,max:.16,red:true});if(e.boss){G.shake=.5;G.rings.push({x:e.x-30,y:e.y,life:.4,max:.4,col:'#8ef04a'});}}
    return;}
  if(e.boss){sfx('stomp',.6,.3);for(const u of G.units)if(!u.dead&&Math.abs(u.x-e.x)<62&&Math.abs(u.y-e.y)<56)hitUnit(u,e.dmg);
    G.shake=.5;burst(e.x-10,e.y,'#8ef04a',14,100);G.rings.push({x:e.x,y:e.y,life:.4,max:.4,col:'#8ef04a'});radialCrack(e.x-34,e.y,6,36,'#8ef04a');dust(e.x-34,e.y,56,'#5a4a3a');return;}
  if(t&&!t.dead){sfx('hit_flesh',.55,.06);hitUnit(t,e.dmg);G.fx.push({k:'slash',x:e.x+9*e.face,y:e.y-13.5,dir:e.face,life:.14,max:.14,red:true});}
}
/** @type {(e:any)=>number} */
const aimY=e=>e.y-(e.fly?39:12)*SC;
function boltPath(pts){const out=[pts[0]];for(let i=1;i<pts.length;i++){const [x0,y0]=pts[i-1],[x1,y1]=pts[i];
  for(let k=1;k<=6;k++){const t=k/6,j=k<6?rand(-6,6):0;out.push([x0+(x1-x0)*t+j*.4,y0+(y1-y0)*t+j]);}}return out;}
const turSY=(tu,y)=>tu.k==='tesla'?y+4-(86-TESTOP(Math.min(tu.lvl,3)))*KT:tu.k==='flame'?y+4-(86-FLTOP(Math.min(tu.lvl,3)))*KT:y+2;
function updTurrets(dt){
  for(let i=0;i<5;i++){const tu=G.tur[i];if(!tu)continue;
    tu.cd-=dt;tu.rec=Math.max(0,tu.rec-dt);tu.mz=Math.max(0,tu.mz-dt);tu.glow=Math.max(0,tu.glow-dt);tu.rt-=dt;tu.fire=Math.max(0,tu.fire-dt);
    const k=tu.k,R=turRng(tu),y=laneY(i),ox=TURX,sy=turSY(tu,y);
    if(tu.rt<=0||!tu.tgt||tu.tgt.dead){tu.rt=.25;let best=null,bx=1e9;
      for(const e of G.enemies){if(e.dead||(k==='flame'&&e.fly))continue;const dx=e.x-ox,dy=aimY(e)-sy;if(dx<0||dx*dx+dy*dy>R*R)continue;if(e.x<bx){bx=e.x;best=e;}}tu.tgt=best;}
    const t=tu.tgt;
    if(k==='tesla'){
      if(t&&!t.dead&&tu.cd<=0){tu.cd=1.3;tu.glow=.25;sfx('zap',.6,.08);const hits=[t],dm=7*turMult(tu.lvl,tu.k);
        let last=t;for(let n=0;n<1+Math.min(tu.lvl,3);n++){let nb=null,bd=80*80;for(const e of G.enemies){if(e.dead||hits.includes(e))continue;const dx=e.x-last.x,dy=e.y-last.y,d=dx*dx+dy*dy;if(d<bd){bd=d;nb=e;}}if(!nb)break;hits.push(nb);last=nb;}
        const pts=[[ox,sy]].concat(hits.map(e=>[e.x,aimY(e)]));
        hits.forEach((e,j)=>{hitEnemy(e,dm*Math.pow(.85,j));burst(e.x,aimY(e),'#d0fcff',3,50);});
        G.fx.push({k:'bolt',pts:boltPath(pts),life:.2,max:.2});}
      continue;}
    if(t&&!t.dead){const want=clamp(Math.atan2(aimY(t)-sy,t.x-ox),-1.05,1.05),df=want-tu.ang;tu.ang+=clamp(df,-dt*5,dt*5);
      if(k==='gun'&&tu.cd<=0&&Math.abs(df)<.25){tu.cd=.6;tu.rec=.1;tu.mz=.07;
        sfx('shot_mg',.45,.07);G.proj.push({x:ox+Math.cos(tu.ang)*20,y:sy+Math.sin(tu.ang)*20,t,dmg:3*turMult(tu.lvl,tu.k),tur:true});}
      if(k==='missile'&&tu.cd<=0&&Math.abs(df)<.3&&!tu.salvo){tu.cd=3.2;tu.salvo=Math.min(tu.lvl,3)*2;tu.st=0;}
      if(k==='flame'&&Math.abs(df)<.35){tu.fire=.2;sfx('flame',.45,.3);
        if(tu.cd<=0){tu.cd=.15;const dm=.7*turMult(tu.lvl,tu.k);
          for(const e of G.enemies){if(e.dead||e.fly)continue;const dx=e.x-ox,dy=aimY(e)-sy,d=hyp(dx,dy);if(d<R&&Math.abs(Math.atan2(dy,dx)-tu.ang)<.42)hitEnemy(e,dm);}}
        const nz=tu.lvl>=3?[-2.25,2.25]:[0];
        for(const o of nz)for(let n=0;n<2&&G.parts.length<600;n++){const a=tu.ang+rand(-.3,.3),v=rand(130,190),nx=-Math.sin(tu.ang)*o,ny=Math.cos(tu.ang)*o;
          G.parts.push({x:ox+Math.cos(tu.ang)*17+nx,y:sy+Math.sin(tu.ang)*17+ny,vx:Math.cos(a)*v,vy:Math.sin(a)*v,life:rand(.45,.75)*(R/170),col:'#ffb040',g:-30,fire:true});}}}
    else tu.ang+=(0-tu.ang)*Math.min(1,dt*2);
    if(tu.salvo>0){tu.st-=dt;if(tu.st<=0){tu.st=.12;tu.salvo--;tu.rec=.1;sfx('rocket',.5,.1);
      if(t&&!t.dead){const a=tu.ang+rand(-.2,.2);G.rk.push({x:ox+Math.cos(tu.ang)*16,y:sy+Math.sin(tu.ang)*16,vx:Math.cos(a)*90,vy:Math.sin(a)*90-40,t,tx:t.x,ty:aimY(t),dmg:7*turMult(tu.lvl,tu.k),life:3});}
      else tu.salvo=0;}}}
}
function updRockets(dt){
  for(const r of G.rk){if(r.delay>0){r.delay-=dt;r.a=Math.atan2(r.vy,r.vx);continue;}r.life-=dt;if(r.t&&!r.t.dead){r.tx=r.t.x;r.ty=aimY(r.t);}
    const dx=r.tx-r.x,dy=r.ty-r.y,d=hyp(dx,dy)||1,kk=Math.min(1,dt*3.2);r.vx+=(dx/d*300-r.vx)*kk;r.vy+=(dy/d*300-r.vy)*kk;
    r.x+=r.vx*dt;r.y+=r.vy*dt;r.a=Math.atan2(r.vy,r.vx);
    if(G.parts.length<600)G.parts.push({x:r.x-Math.cos(r.a)*4,y:r.y-Math.sin(r.a)*4,vx:rand(-6,6),vy:rand(-6,6),life:r.big?.8:.5,col:'#7a6a5a',g:0});if(r.big)fireParts(r.x-Math.cos(r.a)*5,r.y-Math.sin(r.a)*5,1,20);
    if(d<8||r.life<=0){r.dead=true;for(const e of G.enemies){if(e.dead)continue;const dd=hyp(e.x-r.x,aimY(e)-r.y);if(dd<38)hitEnemy(e,r.dmg*(1-dd/76));}
      boomFx(r.x,r.y,r.big?26:16);dust(r.x,r.y+6,r.big?32:22,'#5a4a3a');if(r.big){radialCrack(r.x,r.y+4,4,24,'#ff8a3a');for(let k=0;k<6&&G.parts.length<600;k++){const a=rand(-2.9,-.2),v=rand(90,170);G.parts.push({x:r.x,y:r.y,vx:Math.cos(a)*v,vy:Math.sin(a)*v,life:rand(.4,.6),col:k%2?'#3a3e44':'#ffd84a'});}}}}
  G.rk=G.rk.filter(r=>!r.dead);
  for(const a of G.ep){a.k+=dt/a.dur;if(a.k<0)continue;const kk=Math.min(1,a.k);a.x=a.sx+(a.tx-a.sx)*kk;a.y=a.sy+(a.ty-a.sy)*kk-Math.sin(kk*Math.PI)*22;
    if(G.parts.length<600&&Math.random()<.5)G.parts.push({x:a.x,y:a.y,vx:rand(-8,8),vy:rand(-5,10),life:.3,col:'#8ad040'});
    if(a.k>=1){a.dead=true;if(a.fence)damageFence(a.dmg);else for(const u of G.units)if(!u.dead&&hyp(u.x-a.tx,u.y-8-a.ty)<18)hitUnit(u,a.dmg);
      sfx('splash',.55,.08);burst(a.tx,a.ty,'#b8ff50',10,70);sparks(a.tx,a.ty,'#d8ff90',5,80);if(a.big){for(let k=0;k<8&&G.parts.length<600;k++){const an=rand(-3,-.15),v=rand(40,110);G.parts.push({x:a.tx,y:a.ty,vx:Math.cos(an)*v,vy:Math.sin(an)*v,life:rand(.35,.6),col:k%2?'#b8ff50':'#4a8a2a'});}smoke(a.tx,a.ty-2,4,'#5a7a3a');}if(a.pool)G.pools.push({x:a.tx,y:a.ty+4,r:rand(13,17),life:3.6,max:3.6,dmg:a.dmg*.4});}}
  G.ep=G.ep.filter(a=>!a.dead);
}

// ====== 更新 ======
function update(dt){
  G.t+=dt; G.banter-=dt; G.shake=Math.max(0,G.shake-dt*3); G.flash=Math.max(0,G.flash-dt); G.hitFlash=Math.max(0,G.hitFlash-dt);
  G.slow=Math.max(0,G.slow-dt);{const bw=bossWarnT();if(bw>0&&!G.sirenT){G.sirenT=1;sfx('siren2',.8,2);}if(bw<0)G.sirenT=0;if(bw>0&&bw<WARN_LEAD&&Math.random()<dt*1.2)G.shake=Math.max(G.shake,.35);} G.cdP=Math.max(0,G.cdP-dt); G.cdS=Math.max(0,G.cdS-dt); G.cdA=Math.max(0,G.cdA-dt);if(G.raidT>0){G.raidT-=dt;if(G.raidK0!==undefined)stMax('airMax',G.kills-G.raidK0);}
  while(G.evI<G.events.length&&G.events[G.evI].t<=G.t) spawnEnemy(G.events[G.evI++]);
  for(let r=0;r<ROWS;r++)for(let c=0;c<COLS;c++){const b=G.grid[r][c];if(!b)continue;const d=UNIT[b.type],L=PROD[b.lvl-1];
    if(!b.tm||b.tm.length!==L.length){const o=b.tm||[b.timer||0];b.tm=L.map((l,i)=>o[i]||0);}
    if(G.cheer){b.pulse=Math.max(0,(b.pulse||0)-dt);continue;}
    const ps=1+.1*T('brood')+.1*B('prod')+.01*GT('g_prod');
    for(let i=0;i<L.length;i++){const ev=d.every*L[i][1]/ps;b.tm[i]+=dt;
      if(b.tm[i]>=ev){b.tm[i]-=ev;b.pulse=.3;const n=L[i][2];for(let j=0;j<n;j++)spawnUnit(b.type,r,L[i][0],HUT_PW(b.lvl));}}
    b.timer=b.tm[0];b.pulse=Math.max(0,(b.pulse||0)-dt);}
  fill(EB,G.enemies); fill(UB,G.units);
  const groundOnly=e=>!e.fly;
  for(const u of G.units){ if(u.dead)continue; const A=ANIM[u.kind];
    u.cd-=dt; u.rt-=dt; u.at+=dt; u.hf=Math.max(0,u.hf-dt); u.mv=false; if(u.muzzle)u.muzzle=Math.max(0,u.muzzle-dt); if(u.skT!==undefined)u.skT-=dt;
    if(u.chg>0&&!G.cheer){updCharge(u,dt);continue;}
    if(u.stun>0&&!G.cheer){u.stun-=dt;halt(u);u.atkT=-1;continue;}
    if(u.kind==='cow'&&Math.random()<dt*5&&G.parts.length<600)G.parts.push({x:u.x-20*u.face,y:u.y-29,vx:-12*u.face+rand(-4,4),vy:-18,life:.6,col:'#5a6068',g:0});
    if(G.cheer){halt(u);u.atkT=-1;if(u.chT===undefined)u.chT=-Math.random()*.35;u.chT+=dt;
      if(u.chT>0&&u.kind!=='cow'&&Math.random()<dt*1.6&&G.parts.length<600)G.parts.push({x:u.x+rand(-6,6),y:u.y-44*SC,vx:rand(-10,10),vy:-34,life:.7,col:['#ffd84a','#ff8a3a','#8ae0ff','#ffffff'][(Math.random()*4)|0],g:40});
      continue;}
    if(u.atkT>=0){halt(u);u.atkT+=dt;if(!u.hit&&u.atkT>=A.hit){u.hit=true;unitStrike(u);}if(u.atkT>=A.dur)u.atkT=-1;continue;}
    if(u.rt<=0||!u.tgt||u.tgt.dead){u.rt=.3;u.tgt=nearest(EB,u.x,u.y,u.ranged?180:110,u.air?null:groundOnly);
      if(!u.tgt){u.rt=.8+Math.random()*.4;u.tgt=nearest(EB,u.x,u.y,340,u.air?null:groundOnly);}
      // 回防：附近没敌人时，去打正在啃墙的敌人（不限路线和距离），避免墙边漏一只没人管、慢慢把墙啃破
      if(!u.tgt){let best=null,bx=FENCE_X+WALL_W+70;for(const e of G.enemies){if(e.dead||(e.fly&&!u.air))continue;if(e.x<bx){bx=e.x;best=e;}}u.tgt=best;}}
    const t=u.tgt;
    if(t&&!t.dead){const dx=t.x-u.x,dy=t.y-u.y,d=hyp(dx,dy)||1,reach=u.range+(t.boss?36:9);
      if(d>reach)steer(u,dx,dy+(d>reach*2?u.ofs:u.ofs*.4),u.spd,dt);
      else{halt(u);if(u.cd<=0){u.cd=u.atk;u.face=dx>=0?1:-1;startAtk(u,t);}}
    }else steer(u,1,clamp((u.ly-u.y)/60,-.4,.4),u.spd,dt);
    if(u.x>W+30){u.dead=true;continue;} u.y=clamp(u.y,minY(u),FIELD_B-6);
  }
  const sf=G.slow>0?.4:1;
  for(const e of G.enemies){ if(e.dead)continue; const A=ANIM[e.kind];
    e.cd-=dt; e.at+=dt*(G.slow>0?.5:1); e.hf=Math.max(0,e.hf-dt); e.mv=false; if(e.skT!==undefined)e.skT-=dt;
    if(e.rage>0){e.rage-=dt;e.cd-=dt*.8;if(Math.random()<dt*10&&G.parts.length<600)G.parts.push({x:e.x+rand(-12,12),y:e.y-rand(30,46)*SC,vx:rand(-8,8),vy:-rand(25,45),life:.7,col:Math.random()<.6?'#b0a4a0':'#ff8a6a',g:-10});}
    if(e.hop>0){e.hop-=dt;halt(e);continue;}
    if(e.stun>0){e.stun-=dt;halt(e);e.atkT=-1;continue;}
    if(e.boss){if(e.skT===undefined)e.skT=5;if(e.skT<=0&&e.atkT<0&&G.units.some(u=>!u.dead&&u.x<e.x&&e.x-u.x<(e.kind==='ogre'?170:300))){if(e.kind==='ogre')castOgre(e);else{castBoss(e);e.atkT=0;e.hit=true;}}}
    if(e.atkT>=0){halt(e);e.atkT+=dt*sf;if(!e.hit&&e.atkT>=A.hit){e.hit=true;enemyStrike(e);}if(e.atkT>=A.dur)e.atkT=-1;continue;}
    if(e.slowT>0)e.slowT-=dt;
    const sp=e.spd*sf*(e.slowT>0?.4:1)*(e.rage>0?1.4:1), stopX=FENCE_X+WALL_W+14+(e.boss?45:0)+(e.ranged?70:0);
    if(e.fly){ if(e.x>stopX)steer(e,-1,0,sp,dt); else{halt(e);if(e.cd<=0){e.cd=e.atk;e.face=-1;startAtk(e,'fence');}} continue; }
    e.rt-=dt; if(e.rt<=0||!e.tgt||e.tgt.dead){e.rt=.3;e.tgt=nearest(UB,e.x,e.y,Math.max(e.boss?84:64,e.range+30));}
    const t=e.tgt;
    if(t&&!t.dead){const dx=t.x-e.x,dy=t.y-e.y,d=hyp(dx,dy)||1,reach=e.range+(e.boss?30:6);
      if(d>reach)steer(e,dx,dy+(d>reach*2?e.ofs:e.ofs*.4),sp,dt);
      else{halt(e);if(e.cd<=0){e.cd=e.atk;e.face=dx>=0?1:-1;startAtk(e,t);}}
    }else if(e.x>stopX)steer(e,-1,0,sp,dt);
    else{halt(e);if(e.cd<=0){e.cd=e.atk;e.face=-1;startAtk(e,'fence');}}
    e.y=clamp(e.y,minY(e),FIELD_B-6);
  }
  separate(dt);
  updTurrets(dt);updRockets(dt);updShells(dt);updAir(dt);
  for(const p of G.proj){if(p.delay>0){p.delay-=dt;continue;}const t=p.t;if(t.dead){p.dead=true;continue;}const dx=t.x-p.x,dy=aimY(t)-p.y,d=hyp(dx,dy);
    if(d<10){hitEnemy(t,p.dmg);p.dead=true;burst(p.x,p.y,p.tur?'#ffb040':'#ffd070',p.tur?4:2,40);}else{const v=p.tur?480:340;p.x+=dx/d*v*dt;p.y+=dy/d*v*dt;p.a=Math.atan2(dy,dx);}}
  for(const q of G.parts){q.x+=q.vx*dt;q.y+=q.vy*dt;q.vy+=(q.g===undefined?160:q.g)*dt;if(q.fire){q.vx*=1-dt*2;q.vy*=1-dt*2;}q.life-=dt;}
  for(const g of G.rings)g.life-=dt;
  for(const g of G.fx)g.life-=dt;
  updDying(dt);updDomes(dt);updPools(dt);for(const d of G.decals)if(d.t<1)d.t+=dt;
  G.units=G.units.filter(u=>!u.dead); G.enemies=G.enemies.filter(e=>!e.dead);
  G.proj=G.proj.filter(p=>!p.dead); G.parts=G.parts.filter(q=>q.life>0); G.rings=G.rings.filter(g=>g.life>0);
  G.fx=G.fx.filter(g=>g.life>0);
  // 环境音：丧尸低吼、腐鸦啼叫
  if(!G.over&&G.enemies.length){if(Math.random()<dt*.35)sfx('groan',.45,2.5);if(Math.random()<dt*.5&&G.enemies.some(e=>e.fly))sfx('crow',.4,2);}
  {const rg=.004*B('regen')+.0015*T('wrep');if(rg>0&&!G.over&&G.fence>0)G.fence=Math.min(G.fenceMax,G.fence+G.fenceMax*rg*dt);}
  {const md=.006*T('medic');if(md>0)for(const u of G.units)if(!u.dead&&u.mhp&&u.hp<u.mhp)u.hp=Math.min(u.mhp,u.hp+u.mhp*md*dt);}
  G.statT-=dt;
  if(G.statT<=0){G.statT=.5;const huts=G.grid.flat().filter(x=>!!x),tus=G.tur.filter(x=>!!x);
    stMax('armyMax',G.units.length);stMax('hutMax',huts.length);if(huts.some(b=>b.lvl>=3))stMax('hut3',1);
    stMax('turMax',tus.length);if(tus.length)G.turEver=true;stMax('turKinds',(()=>{const o={};for(const t of tus)o[t.k]=1;return Object.keys(o).length;})());if(tus.some(t=>t.lvl>=3))stMax('tur3',1);stMax('tur5Max',tus.filter(t=>t.lvl>=5).length);checkAch();}
  if(!G.over){
    if(G.fence<=0){fenceLost();}
    else if(G.tut){tutTick(dt);}
    else if(G.evI>=G.events.length&&G.enemies.length===0){if(G.endless)nextWave();else{G.over=true;G.won=true;G.endT=3.2;G.cheer=true;sfx('win',1,1);}}
  }else{G.endT-=dt;if(G.endT<=0&&state==='play')finish();}
}
function damageFence(d){if(G.over)return;sfx('wall_hit',.55,.15);G.fence=Math.max(0,G.fence-d);G.shake=Math.min(1,G.shake+.15);G.hitFlash=.15;if(G.fence<=0)fenceLost();}
// 壁垒耐久归零立即判负（之前判负在「战地维修」回血之后才检查，回血会把 0 拉回正数，导致游戏不结束）
function fenceLost(){if(G.over)return;G.fence=0;G.over=true;G.won=false;G.endT=1.2;sfx('lose',1,1);}

// ====== 技能 ======
const RLD=()=>Math.pow(.94,T('reload'));
const CDP=()=>15*Math.pow(.85,B('cd'))*RLD(),CDS=()=>28*Math.pow(.85,B('cd'))*RLD();
function throwPumpkin(x,y){// 迫击炮：落点锁定 → 炮弹呼啸坠落 → 火球爆炸 + 冲击波 + 地裂 + 焦痕
  const dmg=40*(1+0.2*T('dmg'))*ABP();G.cdP=CDP();G.armed=false;
  sfx('whistle',.8,.2);G.gfx.push({k:'reticle',x,y,life:.6,max:.6});G.fx.push({k:'shell',x,y,life:.45,max:.45});
  after(.45,()=>{const k0=G.kills;for(const e of G.enemies){const dx=e.x-x,dy=e.y-y;if(dx*dx+dy*dy<68*68){hitEnemy(e,dmg);if(!e.dead&&!e.boss&&!e.fly)e.stun=Math.max(e.stun||0,.6);}}
    stMax('strikeMax',G.kills-k0);boomFx(x,y-8,44);radialCrack(x,y,9,52,'#ffb040');dust(x,y,72,'#5a4a3a');addDecal('s',x,y+2,1.6);
    G.rings.push({x,y,life:.45,max:.45,col:'#ffb040',beam:true});G.shake=.8;G.flash=Math.max(G.flash,.12);
    after(.12,()=>boomFx(x+rand(-20,20),y-4+rand(-8,8),16));after(.22,()=>boomFx(x+rand(-20,20),y-4+rand(-8,8),12));});
}
function storm(){// 震爆弹：电磁脉冲从战场中央扩散，波及之处敌人被电击并减速
  G.slow=5;G.cdS=CDS();G.flash=.35;const cx=(FENCE_X+WALL_W+W)/2,cy=(FIELD_T+FIELD_B)/2,dm=5*(1+0.2*T('dmg'))*ABP();
  sfx('emp',1,.3);G.fx.push({k:'emp',x:cx,y:cy,life:.9,max:.9});sparks(cx,cy,'#ffffff',16,160);
  for(const e of G.enemies){const d=hyp(e.x-cx,(e.y-cy)*1.6);after(Math.min(.85,d/620*.8),()=>{if(e.dead)return;hitEnemy(e,dm);sparks(e.x,aimY(e),'#d0fcff',3,60);
    G.fx.push({k:'bolt',pts:boltPath([[e.x-9,aimY(e)-8],[e.x+9,aimY(e)+6]]),life:.18,max:.18});});}
}

// 地毯轰炸：标定航线 → 轰炸机从壁垒后方低空掠过 → 沿线投下一整排重磅炸弹 → 连环爆炸，炸点燃起火海
const CDA=()=>48*Math.pow(.85,B('cd'))*RLD(),AIR_N=9,AIR_V=520;
const airAlt=y=>Math.max(FIELD_T+22,y-78);
function airRaid(y){y=clamp(y,FIELD_T+20,FIELD_B-14);G.cdA=CDA();G.armA=false;sfx('plane',1,.5);
  const x0=FENCE_X+WALL_W+46,x1=W-24,drops=[];for(let i=0;i<AIR_N;i++)drops.push({x:x0+(x1-x0)*i/(AIR_N-1)+rand(-10,10),y:y+rand(-8,8)});
  G.planes.push({x:-90,y,ya:airAlt(y),drops,i:0,t:0});G.raidK0=G.kills;G.raidT=6;G.gfx.push({k:'airline',x:x0,x1,y,life:1.6,max:1.6});}
function updAir(dt){
  for(const pl of G.planes){pl.x+=AIR_V*dt;pl.t+=dt;
    while(pl.i<pl.drops.length&&pl.x>=pl.drops[pl.i].x-26){const d=pl.drops[pl.i++];G.bombs.push({x:pl.x+8,sx:pl.x+8,tx:d.x,y:pl.ya+6,y0:pl.ya+6,ty:d.y,t:0,dur:.42});if(pl.i%2)sfx('whistle',.55,.12);}
    if(G.parts.length<880)for(const oy of[-14,12])G.parts.push({x:pl.x-6,y:pl.ya+oy*.62,vx:rand(-30,-10),vy:rand(-4,4),life:.5,col:'#6a6058',g:0});}
  G.planes=G.planes.filter(pl=>pl.x<W+120);
  for(const b of G.bombs){b.t+=dt;const q=Math.min(1,b.t/b.dur);b.x=b.sx+(b.tx-b.sx)*q;b.y=b.y0+(b.ty-b.y0)*q*q;if(q>=1){b.dead=true;bombHit(b.tx,b.ty);}}
  G.bombs=G.bombs.filter(b=>!b.dead);
  for(const f of G.fires){f.life-=dt;f.tk-=dt;
    if(f.tk<=0){f.tk=.5;const dm=6*(1+0.2*T('dmg'))*ABP();for(const e of G.enemies){if(e.dead||e.fly)continue;const dx=(e.x-f.x)/f.r,dy=(e.y-f.y)/(f.r*.5);if(dx*dx+dy*dy<1){hitEnemy(e,dm);if(G.parts.length<600)G.parts.push({x:e.x+rand(-3,3),y:e.y-10,vx:0,vy:-30,life:.4,col:'#ffb040',g:-20,fire:true});}}}
    if(Math.random()<dt*14&&G.parts.length<880)G.parts.push({x:f.x+rand(-f.r*.75,f.r*.75),y:f.y+rand(-f.r*.2,f.r*.2),vx:rand(-6,6),vy:-rand(18,40),life:rand(.3,.6),col:Math.random()<.5?'#ff8a3a':'#ffd84a',g:-30,fire:true});
    if(Math.random()<dt*3&&G.parts.length<880)G.parts.push({x:f.x+rand(-f.r*.5,f.r*.5),y:f.y-14,vx:rand(-4,4),vy:-rand(14,24),life:.9,col:'#3a3430',g:0});}
  G.fires=G.fires.filter(f=>f.life>0);
}
function bombHit(x,y){const dmg=85*(1+0.2*T('dmg'))*ABP(),k0=G.kills;
  for(const e of G.enemies){const dx=(e.x-x)/64,dy=(e.y-y)/44;if(dx*dx+dy*dy<1){hitEnemy(e,dmg);if(!e.dead&&!e.boss&&!e.fly)e.stun=Math.max(e.stun||0,1);}}
  if(G.raidT>0)stMax('airMax',G.kills-G.raidK0);boomFx(x,y-8,40);radialCrack(x,y,8,46,'#ffb040');dust(x,y,78,'#5a4a3a');addDecal('s',x,y+2,1.7);
  G.gfx.push({k:'shock',x,y,r:70,life:.4,max:.4,col:'#ffd890'});G.rings.push({x,y,life:.4,max:.4,col:'#ffb040',beam:true});
  G.fires.push({x,y:y+2,r:34,life:3.6,max:3.6,tk:.25});G.shake=Math.min(1,G.shake+.35);G.flash=Math.max(G.flash,.08);
  after(.1,()=>boomFx(x+rand(-18,18),y-4+rand(-6,6),14));}
// 轰炸机（俯视，朝右）：橄榄绿机身、双发螺旋桨、玻璃机鼻、红色识别条。sh=true 画地面投影
function drawBomber(x,y,tt,sh){const R=(c,dx,dy,w,h)=>P(sh?'#000':c,x+dx,y+dy,w,h),OL='#05080a';
  if(sh)ctx.globalAlpha=.32;else ctx.globalAlpha=1;
  // 主翼（上下两侧，略后掠）
  R(OL,-9,-27,17,54);R(OL,-11,-30,12,4);R(OL,-11,26,12,4);
  if(!sh){R('#3c4a2c',-8,-26,15,52);R('#5a6a3e',-8,-26,15,3);R('#2a3420',-8,23,15,3);R('#3c4a2c',-10,-29,10,3);R('#3c4a2c',-10,26,10,3);
    R('#c0302a',-6,-24,4,3);R('#c0302a',-6,21,4,3);R('#e6eef0',-5,-23,2,1);R('#e6eef0',-5,22,2,1);R('#6a3a1e',2,-18,3,2);R('#6a3a1e',-2,15,4,2);}
  // 发动机短舱 + 螺旋桨
  for(const oy of[-15,13]){R(OL,0,oy-3,16,8);if(!sh){R('#2e3622',1,oy-2,14,6);R('#4a5638',1,oy-2,14,2);R('#ff8a3a',-2,oy,2,2);}
    if(!sh){const ph=(tt*40)%1;ctx.globalAlpha=.35;P('#c8c8c0',x+16,y+oy-8+ph*2,2,18-ph*4);ctx.globalAlpha=1;P('#8a8076',x+15,y+oy-1,3,4);}}
  // 尾翼
  R(OL,-34,-11,9,22);if(!sh){R('#3c4a2c',-33,-10,7,20);R('#5a6a3e',-33,-10,7,2);}
  R(OL,-31,-5,6,4);if(!sh)R('#7a8a52',-30,-4,4,2);
  // 机身
  R(OL,-32,-5,58,11);R(OL,26,-3,4,7);
  if(!sh){R('#4a5638',-31,-4,56,9);R('#6a7a4a',-31,-4,56,2);R('#2e3622',-31,3,56,2);R('#c0302a',-20,-4,3,9);R('#e8c040',-14,-4,2,9);
    R('#2a6a70',18,-3,7,7);R('#46e0e8',19,-3,4,2);R('#a8f8ff',21,-3,2,1);R('#2a6a70',4,-2,5,3);R('#46e0e8',5,-2,2,1);R('#26281f',-4,-1,8,3);}
  ctx.globalAlpha=1;}
function drawAir(tt){
  for(const b of G.bombs){const q=b.t/b.dur;ctx.globalAlpha=1;P('#05080a',b.x-3,b.y-2,7,5);P('#3a3430',b.x-2,b.y-1,5,3);P('#8a8076',b.x-2,b.y-1,2,1);P('#c0302a',b.x+2,b.y-1,1,3);
    P('#05080a',b.x-5,b.y-3,2,7);seg('#c8c0b0',1,b.x,b.y-4-6*q,b.x,b.y-4,.4);}
  for(const pl of G.planes)drawBomber(pl.x,pl.ya,tt,false);
}
function drawAirGround(tt){
  for(const f of G.fires){gpuMaybe();const a=Math.min(1,f.life/.6,(f.max-f.life)/.15),fl=.85+.15*Math.sin(tt*18+f.x);
    oval('#140c08',f.x,f.y,f.r+3,f.r*.5+1.5,.55*a);oval('#ff5a1e',f.x,f.y,f.r*fl,f.r*.48*fl,.32*a);oval('#ffb040',f.x,f.y-1,f.r*.6*fl,f.r*.28*fl,.38*a);oval('#fff0a0',f.x,f.y-1,f.r*.25,f.r*.11,.4*a);}
  for(const pl of G.planes)drawBomber(pl.x-10,pl.y+4,tt,true);
}

// ====== 技能与特效系统 ======
const SKL={
  chick:{name:'地裂冲击',col:'#ffb040',cd:9,p:.35},
  goose:{name:'雷霆护盾',col:'#46e0e8',cd:12,p:.35},
  rabbit:{name:'集束火箭',col:'#ff5a2e',cd:10,p:.35},
  cow:{name:'钢铁冲锋',col:'#ffd84a',cd:11,p:.4},
  spitter:{name:'腐蚀酸雨',col:'#8ef04a',cd:10,p:.4},
  brute:{name:'暴怒咆哮',col:'#ff3a3a',cd:11,p:.35},
  king:{name:'骨刺地狱',col:'#e0d8c4',cd:9,p:1},
  toxic:{name:'剧毒爆发',col:'#8ef04a',cd:11,p:.35},
  ogre:{name:'裂地重踏',col:'#ff8a3a',cd:10,p:1},
};
function after(d,f){G.timers.push({d,f});}
function callout(o,s,col){G.fx.push({k:'call',x:o.x,y:o.y-(o.boss?150:o.kind==='cow'?56:46)*SC,s,col,life:1.2,max:1.2});}
function skillReady(o){if(o.skT===undefined)o.skT=rand(2,5);return o.skT<=0;}
function skillUse(o){const d=SKL[o.kind];o.skT=d.cd*rand(.85,1.15)*(o.tier?Math.pow(.85,B('skill')):1);callout(o,d.name,d.col);}
function dust(x,y,r,col){G.gfx.push({k:'dust',x,y,r,col:col||'#8a7a62',life:.55,max:.55});}
function sparks(x,y,col,n,sp){for(let i=0;i<n&&G.parts.length<600;i++){const a=rand(-3.1,0),v=rand(sp*.4,sp);G.parts.push({x,y,vx:Math.cos(a)*v,vy:Math.sin(a)*v,life:rand(.25,.5),col,g:260});}}
function smoke(x,y,n,col){for(let i=0;i<n&&G.parts.length<600;i++)G.parts.push({x:x+rand(-6,6),y:y+rand(-4,4),vx:rand(-10,10),vy:rand(-26,-10),life:rand(.45,.65),col:col||'#4a4440',g:0});}
function fireParts(x,y,n,sp){for(let i=0;i<n&&G.parts.length<600;i++){const a=Math.random()*6.283,v=rand(sp*.3,sp);G.parts.push({x:x+rand(-4,4),y:y+rand(-4,4),vx:Math.cos(a)*v,vy:Math.sin(a)*v*.6-20,life:rand(.35,.65),col:'#ffb040',g:-40,fire:true});}}
// 通用爆炸：白色闪光核心 → 分层火球 → 上升烟团 + 冲击环 + 火星 + 碎块
function boomFx(x,y,r,opt){sfx(opt==='acid'?'splash':r>=28?'explode_b':'explode_s',opt==='acid'?.7:r>=28?.9:.6,r>=28?.15:.07);G.fx.push({k:'boom',x,y,r,life:.6,max:.6,green:opt==='acid'});
  if(opt==='acid'){for(let i=0;i<r*.6&&G.parts.length<600;i++){const a=Math.random()*6.283,v=rand(30,r*3);G.parts.push({x,y,vx:Math.cos(a)*v,vy:Math.sin(a)*v*.6-40,life:rand(.3,.6),col:i%2?'#8ef04a':'#3a6a1a'});}return;}
  fireParts(x,y,Math.round(r*.5),r*2.6);sparks(x,y,'#fff0a0',Math.round(r*.3),r*5);smoke(x,y-4,Math.round(r*.25),'#3a3430');
  for(let i=0;i<Math.round(r*.18)&&G.parts.length<600;i++){const a=rand(-2.8,-.3),v=rand(60,140);G.parts.push({x,y,vx:Math.cos(a)*v,vy:Math.sin(a)*v,life:rand(.5,.8),col:['#4e5258','#2a2e34','#6a5a48'][i%3]});}
  G.gfx.push({k:'shock',x,y:y+4,r:r*1.6,life:.35,max:.35});}
// 地裂纹：从起点沿方向折线前进，随机分叉
function crackFx(x,y,dir,len,col,life){const segs=[];let cx=x,cy=y;const n=Math.max(2,Math.round(len/10));
  for(let i=0;i<n;i++){const nx=cx+dir*rand(8,12),ny=cy+rand(-4,4);segs.push([cx,cy,nx,ny,i/n]);
    if(Math.random()<.45){const bx=nx+dir*rand(4,9),by=ny+(Math.random()<.5?-1:1)*rand(4,9);segs.push([nx,ny,bx,by,i/n]);}cx=nx;cy=ny;}
  G.gfx.push({k:'crack',segs,col:col||'#ffb040',life:life||1.1,max:life||1.1});}
function radialCrack(x,y,n,len,col){for(let i=0;i<n;i++){const a=i/n*6.283+rand(-.3,.3),segs=[];let cx=x,cy=y;
  for(let k=0;k<3;k++){const l=len/3*rand(.7,1.2),nx=cx+Math.cos(a+rand(-.4,.4))*l,ny=cy+Math.sin(a+rand(-.4,.4))*l*.45;segs.push([cx,cy,nx,ny,k/3]);cx=nx;cy=ny;}
  G.gfx.push({k:'crack',segs,col:col||'#ffb040',life:.9,max:.9});}}
const inFront=(o,e,len,half)=>{const dx=(e.x-o.x)*o.face;return dx>-6&&dx<len&&Math.abs(e.y-o.y)<half;};

// —— 三级兵技能 ——
function castUnitSkill(u,t){skillUse(u);
  if(u.kind==='chick'){sfx('quake',.9,.2);// 地裂冲击：抡锤砸地，一道裂地冲击波向前推进，掀起碎石，击晕沿途敌人
    G.shake=Math.max(G.shake,.65);{const hx=u.x+12*u.face;for(let k=0;k<10&&G.parts.length<600;k++)G.parts.push({x:hx+rand(-5,5),y:u.y,vx:u.face*rand(10,70)+rand(-30,30),vy:-rand(110,200),life:rand(.5,.8),col:['#6a5a48','#a89880','#4a4038','#ffb040'][k%4]});sparks(hx,u.y-2,'#fff0a0',10,150);}radialCrack(u.x+12*u.face,u.y,5,22,'#ffb040');dust(u.x+12*u.face,u.y,30);
    for(let i=0;i<6;i++)after(i*.06,()=>{const x=u.x+(18+i*15)*u.face,y=u.y+rand(-3,3);
      crackFx(x-8*u.face,y,u.face,16,'#ffb040',1.6);G.gfx.push({k:'lava',x0:x-8*u.face,x1:x+8*u.face,y,life:1.4,max:1.4});dust(x,y,20,'#7a6a52');fireParts(x,y-2,2,30);
      G.gfx.push({k:'rock',x:x+rand(-5,5),y:y+rand(-6,6),life:.6,max:.6,h:rand(12,18),seed:Math.random()});
      for(let k=0;k<5&&G.parts.length<600;k++)G.parts.push({x:x+rand(-4,4),y,vx:rand(-30,30),vy:-rand(70,150),life:rand(.4,.7),col:['#6a5a48','#8a7a62','#4a4038','#a89880'][k%4]});
      G.gfx.push({k:'rock',x,y,life:.5,max:.5,h:rand(9,14),seed:Math.random()});});
    for(const e of G.enemies){if(e.dead||e.fly||!inFront(u,e,110,24))continue;const dl=Math.max(0,(e.x-u.x)*u.face)/250;
      after(dl,()=>{if(e.dead)return;hitEnemy(e,u.dmg*2.2*SKP());if(!e.dead){e.stun=Math.max(e.stun||0,e.boss?.3:1.1);if(!e.boss)e.x+=8*u.face;}});}
    return;}
  if(u.kind==='goose'){// 雷霆护盾：张开六边形能量护罩，罩内友军减伤；结束时电磁释放
    sfx('shield_up',.8,.2);G.domes.push({u,x:u.x,y:u.y,t:0,max:3.2});
    for(let n=0;n<6;n++)G.fx.push({k:'bolt',pts:boltPath([[u.x+rand(-6,6),u.y-60*SC],[u.x+rand(-34,34),u.y+rand(-4,6)]]),life:.22,max:.22});sparks(u.x,u.y-20,'#d0fcff',18,120);return;}
  if(u.kind==='rabbit'){// 集束火箭：锁定区域，肩扛火箭筒连射 6 枚曲射火箭覆盖轰炸
    const tx=t.x,ty=t.y;G.gfx.push({k:'lock',x:tx,y:ty,life:1.3,max:1.3});G.gfx.push({k:'laser',u,x:tx,y:ty,life:1.1,max:1.1});const mz=MZ[2];for(let k=0;k<3;k++)after(.18+k*.17,()=>sfx('rk_salvo',.75,.05));
    for(let k=0;k<6;k++)G.rk.push({x:u.x+mz[0]*u.face,y:u.y-mz[1],vx:u.face*rand(40,80),vy:-rand(170,230),t:null,tx:tx+rand(-26,26),ty:ty-6+rand(-14,14),dmg:u.dmg*1.1*SKP(),life:3,delay:.15+k*.09,big:true});
    u.muzzle=.35;smoke(u.x+mz[0]*u.face,u.y-mz[1],12,'#8a8076');fireParts(u.x+mz[0]*u.face,u.y-mz[1],8,70);sparks(u.x+mz[0]*u.face,u.y-mz[1],'#fff0a0',10,140);return;}
  if(u.kind==='cow'){// 钢铁冲锋：引擎轰鸣，全速冲撞，撞飞沿途所有敌人并留下火焰尾迹
    sfx('engine',.8,.3);u.chg=.95;u.chHit=[];u.atkT=-1;G.shake=Math.max(G.shake,.45);smoke(u.x-20*u.face,u.y-10,14,'#5a6068');dust(u.x-10*u.face,u.y,40,'#6a5a48');u.skX=u.x;
    for(let k=0;k<16&&G.parts.length<600;k++)G.parts.push({x:u.x-24*u.face,y:u.y-12+rand(-4,4),vx:-u.face*rand(90,180),vy:rand(-20,10),life:rand(.3,.5),col:'#ffb040',g:-20,fire:true});}
}
function updCharge(u,dt){u.chg-=dt;u.x=Math.min(W-30,u.x+u.face*240*dt);halt(u);u.mv=true;u.wp+=dt*14;
  u.ghT=(u.ghT||0)-dt;if(u.ghT<=0){u.ghT=.05;const SP=SPR[u.sk||u.kind];G.fx.push({k:'ghost',img:frameOf(u).c,x:u.x,y:u.y,flip:u.face<0,ax:SP.ax,ay:SP.ay,kk:K*(SP.sc||1),life:.25,max:.25});}
  if(G.parts.length<880){fireParts(u.x-24*u.face,u.y-6,2,30);G.parts.push({x:u.x-20*u.face,y:u.y-2,vx:-u.face*rand(20,50),vy:-rand(5,15),life:.5,col:'#6a5a48',g:0});}
  if(Math.random()<dt*20)G.gfx.push({k:'scorch',x:u.x-26*u.face,y:u.y+rand(-3,3),life:1.4,max:1.4});
  for(const e of G.enemies){if(e.dead||e.fly||u.chHit.includes(e))continue;if(Math.abs(e.x-(u.x+22*u.face))<24&&Math.abs(e.y-u.y)<22){u.chHit.push(e);
    sfx('hit_crash',.7,.05);hitEnemy(e,u.dmg*1.8*SKP());boomFx(e.x,e.y-12,10);G.shake=Math.max(G.shake,.25);if(!e.dead&&!e.boss){e.x+=46*u.face;e.y+=rand(-10,10);e.stun=Math.max(e.stun||0,.7);}}}
  if(u.chg<=0){u.chg=0;dust(u.x+18*u.face,u.y,26);if(u.skX!==undefined)G.gfx.push({k:'skid',x0:u.skX,x1:u.x-14*u.face,y:u.y,life:2.2,max:2.2});}}
function updDomes(dt){for(const d of G.domes){d.t+=dt;const u=d.u;if(!u.dead){d.x=u.x;d.y=u.y;}
    if(Math.random()<dt*7)G.fx.push({k:'bolt',pts:boltPath([[d.x+rand(-34,34),d.y-12+rand(-20,8)],[d.x+rand(-34,34),d.y-12+rand(-20,8)]]),life:.14,max:.14});
    if(Math.random()<dt*4)G.fx.push({k:'bolt',pts:boltPath([[d.x+rand(-30,30),d.y-24],[d.x+rand(-40,40),d.y+rand(-2,6)]]),life:.12,max:.12});
    if(Math.random()<dt*8&&G.parts.length<600)G.parts.push({x:d.x+rand(-30,30),y:d.y-rand(0,30),vx:0,vy:-rand(15,35),life:.6,col:Math.random()<.5?'#46e0e8':'#d0fcff',g:0});
    if(d.t>=d.max||u.dead){d.done=true;sfx('emp_burst',.8,.15);// 电磁释放
      for(let n=0;n<10;n++){const a=n/10*6.283+rand(-.2,.2),l=rand(50,85);G.fx.push({k:'bolt',pts:boltPath([[d.x,d.y-16],[d.x+Math.cos(a)*l,d.y-16+Math.sin(a)*l*.45]]),life:.25,max:.25});}
      for(let n=0;n<16&&G.parts.length<600;n++){const a=Math.random()*6.283,v=rand(60,150);G.parts.push({x:d.x+Math.cos(a)*30,y:d.y-14+Math.sin(a)*22,vx:Math.cos(a)*v,vy:Math.sin(a)*v*.6-30,life:rand(.4,.7),col:n%2?'#46e0e8':'#d0fcff',g:120});}
      let n=0;for(const e of G.enemies){if(e.dead||hyp(e.x-d.x,e.y-d.y)>80)continue;hitEnemy(e,(u.dmg||3)*2.2*SKP());if(!e.dead&&!e.boss)e.slowT=2.2;
        if(n++<8)G.fx.push({k:'bolt',pts:boltPath([[d.x,d.y-18],[e.x,aimY(e)]]),life:.22,max:.22});sparks(e.x,aimY(e),'#d0fcff',3,60);}
      sparks(d.x,d.y-18,'#ffffff',26,160);sparks(d.x,d.y-18,'#46e0e8',16,120);G.flash=Math.max(G.flash,.18);}}
  G.domes=G.domes.filter(d=>!d.done);}
const domeCover=u=>{for(const d of G.domes)if(Math.abs(u.x-d.x)<42&&Math.abs(u.y-d.y)<28)return true;return false;};

// —— 精英 / Boss 技能 ——
function castEnemySkill(e,t){
  if(e.kind==='spitter'){skillUse(e);// 腐蚀酸雨：仰头喷出一串酸液弹，落地形成冒泡的腐蚀酸池
    const tx=t==='fence'?FENCE_X+WALL_W+30:t.x,ty=t==='fence'?e.y:t.y,sx=e.x+8*e.face,sy=e.y-22;
    for(let k=0;k<5;k++){const ax=tx+rand(-34,34),ay=ty+rand(-22,22);G.ep.push({x:sx,y:sy,sx,sy,tx:ax,ty:ay,k:-k*.1,dur:Math.max(.35,hyp(ax-sx,ay-sy)/150),dmg:e.dmg*.6,fence:false,pool:true,big:true});}
    sfx('spit',.8,.05);for(let k=1;k<4;k++)after(k*.1,()=>sfx('spit',.6,.05));for(let k=0;k<14&&G.parts.length<600;k++)G.parts.push({x:sx,y:sy,vx:e.face*rand(30,110),vy:-rand(60,140),life:rand(.4,.7),col:k%3?'#8ef04a':'#e8ffc0'});return true;}
  if(e.kind==='toxic'){skillUse(e);// 剧毒爆发：打开毒罐阀门，在周围喷出大片剧毒烟雾
    sfx('gas',.9,.3);G.pools.push({x:e.x,y:e.y+2,r:36,life:4.2,max:4.2,dmg:e.dmg*.4});G.gfx.push({k:'gas',x:e.x,y:e.y-8,life:4.2,max:4.2,r:50});
    const vx0=e.x-10*e.face,vy0=e.y-40*SC;
    for(let j=0;j<6;j++){const an=-Math.PI/2+(j-2.5)*.55;for(let k=0;k<7&&G.parts.length<600;k++){const v=rand(70,150);G.parts.push({x:vx0,y:vy0,vx:Math.cos(an)*v+rand(-10,10),vy:Math.sin(an)*v*.7+rand(-10,10),life:rand(.5,.9),col:k%3?'#6a9a3a':'#b8ff50',g:30});}}
    for(let k=0;k<4;k++)after(k*.15,()=>{if(!e.dead)smoke(e.x+rand(-20,20),e.y-rand(8,24),6,'#4a7a2a');});sparks(vx0,vy0,'#e8ffc0',8,80);return true;}
  if(e.kind==='brute'){skillUse(e);// 暴怒咆哮：仰天狂吼，口中喷出一股气浪向前横扫——气流线、飞沫、被刮起的尘土碎石，
    // 地面被犁出几道刮痕；被气浪吹中的人类向后滑出并震晕；它自己双眼发红、全身充血冒出蒸汽，进入狂暴
    sfx('rage_roar',.9,.3);e.rage=5;G.shake=Math.max(G.shake,.7);
    const mx=e.x+12*e.face,my=e.y-36*SC;G.fx.push({k:'blast',x:mx,y:my,gy:e.y,dir:e.face,life:.7,max:.7,seed:Math.random()*100});
    for(let k=0;k<5;k++)G.gfx.push({k:'drag',x:e.x+(16+k*4)*e.face,y:e.y+rand(-14,14),dir:e.face,len:rand(40,80),life:1.6,max:1.6});
    for(let k=0;k<16&&G.parts.length<600;k++){const a=rand(-.35,.35);const v=rand(160,300);G.parts.push({x:mx,y:my+rand(-3,3),vx:Math.cos(a)*v*e.face,vy:Math.sin(a)*v,life:rand(.2,.4),col:k%3?'#e8e0d8':'#ffb0a0',g:60});}
    for(let k=0;k<14&&G.parts.length<600;k++)G.parts.push({x:e.x+(10+rand(0,60))*e.face,y:e.y-rand(0,6),vx:e.face*rand(120,240),vy:-rand(10,60),life:rand(.4,.7),col:['#6a5a48','#8a7a62','#4a3a2a'][k%3]});
    for(let k=0;k<6&&G.parts.length<600;k++)G.parts.push({x:e.x+rand(-8,8),y:e.y-rand(30,48)*SC,vx:rand(-20,20),vy:-rand(40,70),life:rand(.6,.9),col:k%2?'#c8b8b0':'#ff8a6a',g:-10});
    for(const u of G.units){if(u.dead||!inFront(e,u,80,32))continue;hitUnit(u,e.dmg*.6);if(!u.dead){u.x+=26*e.face;u.stun=Math.max(u.stun||0,1.1);
      for(let k=0;k<4&&G.parts.length<600;k++)G.parts.push({x:u.x-8*e.face,y:u.y-rand(0,4),vx:-e.face*rand(10,40),vy:-rand(5,25),life:.5,col:'#8a7a62',g:0});sparks(u.x,u.y-14,'#ffffff',4,80);}}
    return true;}
  return false;}
function castOgre(e){skillUse(e);// 裂地重踏：高高跃起，砸向前方落点，冲击波震飞并震晕大片人类
  sfx('whoosh',.8,.3);const lx=Math.max(FENCE_X+WALL_W+70,e.x-60),ly=e.y;e.hop=.7;e.atkT=-1;radialCrack(lx,ly,7,70,'#ff5a3a');for(let k=0;k<5;k++)after(k*.13,()=>{for(let j=0;j<3&&G.parts.length<600;j++)G.parts.push({x:lx+rand(-60,60),y:ly+rand(-18,18),vx:rand(-10,10),vy:-rand(30,70),life:rand(.3,.45),col:j%2?'#6a5a48':'#8a7a62'});});dust(e.x,e.y,50,'#5a4a3a');
  after(.7,()=>{sfx('stomp',1,.2);if(!e.dead)e.x=lx;G.shake=1;G.flash=Math.max(G.flash,.22);fireParts(lx,ly-4,18,90);for(let k=0;k<8;k++){const a=k/8*6.283+rand(-.2,.2);G.gfx.push({k:'lava',x0:lx+Math.cos(a)*14,x1:lx+Math.cos(a)*rand(40,70),y:ly+Math.sin(a)*rand(6,18),life:1.6,max:1.6});}radialCrack(lx,ly,12,70,'#ff8a3a');dust(lx,ly,110,'#5a4a3a');boomFx(lx,ly-6,30);
    dust(lx-50,ly,60,'#5a4a3a');dust(lx+50,ly,60,'#5a4a3a');
    for(let k=0;k<16;k++){const a=k/16*6.283,x=lx+Math.cos(a)*rand(30,90),y=ly+Math.sin(a)*rand(12,30);G.gfx.push({k:'rock',x,y,life:.6,max:.6,h:rand(10,16),seed:Math.random()});}
    for(const u of G.units){if(u.dead)continue;const dx=u.x-lx,dy=(u.y-ly)*1.8,d=hyp(dx,dy);if(d>100)continue;hitUnit(u,e.dmg*1.3*(1-d/200));
      if(!u.dead){u.x+=(dx>=0?1:-1)*(40-d*.25);u.stun=Math.max(u.stun||0,.9);}}});}
function castBoss(e){skillUse(e);// 骨刺地狱：怒吼砸地，三道骨刺从地下依次破土而出向前蔓延
  sfx('roar',1,.5);G.shake=Math.max(G.shake,.9);G.flash=Math.max(G.flash,.12);radialCrack(e.x-20,e.y,8,40,'#ff5a3a');G.fx.push({k:'blast',x:e.x-34,y:e.y-112*SC,gy:e.y,dir:-1,life:.9,max:.9,big:1.6,seed:Math.random()*100});
  for(const dy of [-56,0,56])crackFx(e.x-30,e.y+dy*.15,-1,260,'#c0302a',2.2);after(.55,()=>sfx('spikes',.9,.2));after(.85,()=>sfx('spikes',.8,.2));dust(e.x-20,e.y,60,'#5a4a3a');
  for(const dy of [-56,0,56])for(let i=0;i<11;i++){const x=e.x-40-i*24,y=e.y+dy*(i+2)/12+rand(-4,4);if(x<FENCE_X+WALL_W+10)break;
    G.gfx.push({k:'mark',x,y,life:.55+i*.07,max:.55+i*.07});
    after(.55+i*.07,()=>{G.spikes.push({x,y,t:0,dur:1,h:rand(28,40),w:rand(9,12),lean:rand(-.25,.25)});dust(x,y,24,'#5a4a3a');for(let k=0;k<4&&G.parts.length<600;k++)G.parts.push({x,y:y-6,vx:rand(-50,50),vy:-rand(90,160),life:rand(.4,.6),col:k%2?'#e8e0cc':'#8a1a14'});
      for(let k=0;k<4&&G.parts.length<600;k++)G.parts.push({x,y,vx:rand(-40,40),vy:-rand(60,120),life:rand(.4,.6),col:k%2?'#4a3a2a':'#8a7a62'});
      for(const u of G.units){if(u.dead||Math.abs(u.x-x)>13||Math.abs(u.y-y)>12)continue;hitUnit(u,e.dmg*.9);if(!u.dead){u.stun=Math.max(u.stun||0,.6);burst(u.x,u.y-10,'#8a1a14',5,60);}}});}}
function updPools(dt){for(const p of G.pools){p.life-=dt;p.tk=(p.tk||0)-dt;
    if(p.tk<=0){p.tk=.5;for(const u of G.units)if(!u.dead&&Math.abs(u.x-p.x)<p.r&&Math.abs(u.y-p.y)<p.r*.5){hitUnit(u,p.dmg);if(G.parts.length<600)G.parts.push({x:u.x+rand(-4,4),y:u.y-6,vx:0,vy:-20,life:.5,col:'#6ad030',g:0});}}
    if(Math.random()<dt*4&&G.parts.length<600)G.parts.push({x:p.x+rand(-p.r*.7,p.r*.7),y:p.y-2,vx:rand(-4,4),vy:-rand(10,22),life:.6,col:'#4a8a2a',g:0});}
  G.pools=G.pools.filter(p=>p.life>0);
  for(const s of G.spikes)s.t+=dt;G.spikes=G.spikes.filter(s=>s.t<s.dur);
  for(const g of G.gfx)g.life-=dt;G.gfx=G.gfx.filter(g=>g.life>0);
  const tm=G.timers;G.timers=[];for(const a of tm){a.d-=dt;if(a.d<=0)a.f();else G.timers.push(a);}}

// —— 死亡动画 ——
const DSTYLE={miner:'flat',hazmat:'zfall',toxic:'kneel',ogre:'boss',chick:'fall',goose:'fall',rabbit:'fall',cow:'wreck',rat:'zfall',runner:'zfall',spitter:'zfall',crawler:'flat',beetle:'pop',crow:'crow',brute:'kneel',king:'boss'};
const DDUR={fall:1.15,wreck:1.7,zfall:1.35,flat:1,pop:1.1,crow:1.3,kneel:1.7,boss:3};
function addDying(o){{const k=o.kind;if(o.boss)sfx('boss_die',1,.5);else if(k==='crow')sfx('crow_die',.6,.08);else if(k==='beetle')sfx('pop',.7,.1);else if(k==='cow'){}else if(o.tier!==undefined)sfx('hdie',.5,.12);else sfx('zdie1',.5,.1);}
  if(G.dying.length>200)G.dying.shift();
  const SP=SPR[o.sk||o.kind],f=frameOf(o),st=DSTYLE[o.kind]||'fall';
  const g={c:f.c,w:f.w,gr:f.g,x:o.x,y:o.y,gy:o.y,flip:o.face<0,face:o.face,ax:SP.ax,ay:SP.ay,sc:(SP.sc||1)*(o.mut?1:1),t:0,dur:DDUR[st],st,kind:o.kind,mut:!!o.mut,fly:o.fly,ev:0,seed:Math.random()};
  if(o.fly)g.y=o.y-27*SC;
  G.dying.push(g);
  // 死亡瞬间的附加特效
  if(st==='fall'){sparks(o.x,o.y-14,'#ffd0a0',3,60);for(let k=0;k<3&&G.parts.length<600;k++)G.parts.push({x:o.x,y:o.y-16,vx:-o.face*rand(20,50),vy:-rand(50,90),life:rand(.4,.6),col:o.kind==='goose'?'#6a7a8a':o.kind==='rabbit'?'#3a4a2a':'#8a6a3a'});}
  if(st==='crow')for(let k=0;k<8&&G.parts.length<600;k++)G.parts.push({x:o.x+rand(-6,6),y:g.y-8,vx:rand(-30,30),vy:rand(-40,-5),life:rand(.7,1.1),col:k%3?'#2a2420':'#8a3a2e',g:50});
  if(st==='kneel')for(let k=0;k<3&&G.parts.length<600;k++)G.parts.push({x:o.x,y:o.y-44*SC,vx:rand(10,50)*-o.face,vy:-rand(90,130),life:.7,col:['#8a8e94','#5a5e64','#b0b4ba'][k]});
  if(o.mut){for(let k=0;k<10&&G.parts.length<600;k++)G.parts.push({x:o.x+rand(-8,8),y:o.y-rand(4,30)*SC,vx:rand(-8,8),vy:-rand(30,60),life:rand(.6,1),col:k%2?'#b4ff8a':'#8dff52',g:-10});G.rings.push({x:o.x,y:o.y-14,life:.4,max:.4,col:'#8dff52',rr:24});}
}
function updDying(dt){for(const g of G.dying){g.t+=dt;const t=g.t;
  if(g.st==='pop'&&g.ev===0&&t>=.42){g.ev=1;boomFx(g.x,g.y-16,28,'acid');G.gfx.push({k:'gas',x:g.x,y:g.y-10,life:1.6,max:1.6,r:34});addDecal('z',g.x+rand(-10,10),g.y+4,1);G.shake=Math.max(G.shake,.25);
    for(let k=0;k<6&&G.parts.length<600;k++)G.parts.push({x:g.x,y:g.y-14,vx:rand(-80,80),vy:-rand(60,140),life:rand(.5,.8),col:['#5a4a3a','#8a8e94','#b0bc8a'][k%3]});}
  if(g.st==='zfall'&&g.ev===0&&t>=.4){g.ev=1;dust(g.x-g.face*8,g.y,14,'#5a5040');if(g.kind==='spitter'){boomFx(g.x-g.face*4,g.y-14,14,'acid');G.pools.push({x:g.x,y:g.y+2,r:16,life:1.6,max:1.6,dmg:0});}}
  if(g.st==='zfall'&&t>.75&&Math.random()<dt*14&&G.parts.length<600)G.parts.push({x:g.x-g.face*rand(0,22)*SC,y:g.y-rand(0,6),vx:rand(-4,4),vy:-rand(14,30),life:.6,col:'#3a5a2a',g:0});
  if(g.st==='fall'&&g.ev===0&&t>=.36){g.ev=1;dust(g.x-g.face*10,g.y,14);}
  if(g.st==='kneel'&&g.ev===0&&t>=.35){g.ev=1;dust(g.x,g.y,18);}
  if(g.st==='kneel'&&g.ev===1&&t>=.85){g.ev=2;dust(g.x+g.face*20,g.y,36,'#5a5040');G.shake=Math.max(G.shake,.35);radialCrack(g.x+g.face*16,g.y,4,20,'#8a7a62');}
  if(g.st==='crow'&&g.ev===0&&t>=.5){g.ev=1;dust(g.x,g.gy,12);}
  if(g.st==='wreck'){if(g.ev===0&&t>=.5){g.ev=1;dust(g.x,g.y,30,'#3a3430');G.shake=Math.max(G.shake,.3);}
    if(Math.random()<dt*10)smoke(g.x+rand(-14,14),g.y-16,1,'#2a2a2a');if(t<1.3&&Math.random()<dt*14)fireParts(g.x+rand(-14,14),g.y-14,1,20);}
  if(g.st==='boss'){if(t<1.3&&Math.random()<dt*9){const bx=g.x+rand(-40,40),by=g.y-rand(30,130)*SC;boomFx(bx,by,rand(10,18),'acid');burst(bx,by,'#8ef04a',6,90);G.shake=Math.max(G.shake,.5);}
    if(t<1.3&&Math.random()<dt*3)G.flash=Math.max(G.flash,.15);
    if(g.ev===0&&t>=1.85){g.ev=1;G.shake=1;dust(g.x-g.face*60,g.y,90,'#4a4030');radialCrack(g.x-g.face*60,g.y,10,60,'#8ef04a');G.gfx.push({k:'gas',x:g.x-g.face*40,y:g.y-20,life:2,max:2,r:70});}}
}G.dying=G.dying.filter(g=>g.t<g.dur);}
const eo=q=>1-(1-q)*(1-q),ei=q=>q*q;
function drawDying(g){const t=g.t,k=K*g.sc,rr=g.c.r||1,w=g.c.width*k/rr,h=g.c.height*k/rr,f=g.face;
  let ang=0,dx=0,dy=0,sx=1,sy=1,a=1,wh=0,gl=0;
  const fade=(t0)=>t>t0?Math.max(0,1-(t-t0)/(g.dur-t0)):1;
  if(t<.07)wh=1;
  if(g.st==='fall'){const q=Math.min(1,t/.36);ang=-f*1.571*ei(q);dx=-f*10*eo(q);dy=-Math.sin(q*3.14)*6;if(q>=1){const b=Math.max(0,1-(t-.36)/.18);dy-=Math.sin(b*3.14)*2*b;}a=fade(.75);}
  else if(g.st==='zfall'){const q=Math.min(1,t/.4);ang=-f*1.571*ei(q);dx=-f*6*eo(q);dy=-Math.sin(q*3.14)*3;a=fade(.8);gl=t>.6?Math.min(1,(t-.6)/.4)*.5:0;dy+=t>.8?(t-.8)*8:0;}
  else if(g.st==='flat'){const q=Math.min(1,t/.22);sy=1-.62*eo(q);sx=1+.3*eo(q);a=fade(.55);gl=t>.4?.5:0;}
  else if(g.st==='pop'){if(t>=.42)return;const q=t/.42;sx=1+.28*q;sy=1+.2*q;dx=(Math.random()-.5)*2.5*q;gl=.5+.5*Math.sin(t*40);}
  else if(g.st==='crow'){const q=Math.min(1,t/.5);dy=(g.gy-g.y)*ei(q);ang=f*(q*8.5);if(q>=1)ang=f*3.14;a=fade(.8);}
  else if(g.st==='kneel'){if(t<.35){dx=-f*4*eo(t/.35);}else{const q=Math.min(1,(t-.35)/.5);dx=-f*4;dy=5*eo(Math.min(1,(t-.35)/.2));sy=1-.12*Math.min(1,(t-.35)/.2);ang=f*1.45*ei(q);}a=fade(1.15);}
  else if(g.st==='wreck'){const q=Math.min(1,t/.5);dy=-Math.sin(q*3.14)*18;ang=-f*.6*Math.sin(q*3.14)+(q>=1?-f*.08:0);a=fade(1.05);}
  else if(g.st==='boss'){if(t<1.3){dx=(Math.random()-.5)*4;wh=Math.sin(t*22)>.7?.6:0;gl=.4+.4*Math.sin(t*16);}
    else{const q=Math.min(1,(t-1.3)/.55);ang=-f*1.45*ei(q);dx=-f*14*eo(q);}a=fade(2.1);}
  ctx.save();ctx.translate(Math.round((g.x+dx)*2)/2,g.y+dy);if(ang)ctx.rotate(ang);ctx.scale(g.flip?-sx:sx,sy);
  ctx.globalAlpha=a*(g.st==='wreck'?.75:1);ctx.drawImage(g.c,-g.ax*k,-g.ay*k,w,h);
  if(gl>0&&g.gr){ctx.globalAlpha=a*gl;ctx.drawImage(g.gr,-g.ax*k,-g.ay*k,w,h);}
  if(wh>0&&g.w){ctx.globalAlpha=a*wh;ctx.drawImage(g.w,-g.ax*k,-g.ay*k,w,h);}
  ctx.restore();ctx.globalAlpha=1;}

// —— 特效绘制 ——
// 像素化的实心椭圆：按 1.5 像素（大尺寸时更粗）的网格逐行填充，保持与像素美术一致的颗粒感
function oval(col,x,y,rx,ry,a){if(rx<=0||ry<=0||a<=0)return;const st=Math.max(1.5,Math.round(Math.max(rx,ry)/14/1.5)*1.5);ctx.globalAlpha=Math.min(1,a);ctx.fillStyle=col;
  const y0=Math.round((y-ry)/st)*st;for(let yy=y0;yy<y+ry;yy+=st){const t=(yy+st/2-y)/ry;if(t<=-1||t>=1)continue;const hw=rx*Math.sqrt(1-t*t),xl=Math.round((x-hw)/st)*st,xr=Math.round((x+hw)/st)*st;if(xr>xl)ctx.fillRect(xl,yy,xr-xl,st);}}
function disk(col,x,y,r,a){oval(col,x,y,r,r,a);}
function seg(col,w,x0,y0,x1,y1,a){ctx.globalAlpha=Math.min(1,Math.max(0,a));ctx.strokeStyle=col;ctx.lineWidth=w;ctx.beginPath();ctx.moveTo(x0,y0);ctx.lineTo(x1,y1);ctx.stroke();}
// 敌人来向压暗：战场右侧逐渐变暗（像素化竖条渐变）并有缓慢飘动的暗雾，仍然看得见
function drawGloom(tt){const x0=FENCE_X+WALL_W+(W-FENCE_X-WALL_W)*.36,x1=W,top=FIELD_T,h=BAR_T-FIELD_T;
  if(GLOOM){ctx.globalAlpha=1;ctx.drawImage(GLOOM,x0,top,x1-x0,h);}
  for(let k=0;k<7;k++){const sp=6+k*1.7,x=x1-((tt*sp+k*97)%((x1-x0)*1.15))+40,y=top+((k*61)%h),r=46+(k%3)*18,f=Math.max(0,Math.min(1,(x-x0)/(x1-x0)));
    oval('#060a10',x,y+Math.sin(tt*.4+k)*8,r*1.6,r*.55,.05*f);}
  ctx.globalAlpha=1;}
function drawGroundFx(tt){
  drawAirGround(tt);
  for(const p of G.pools){gpuMaybe();const a=Math.min(1,p.life/.5,(p.max-p.life)/.25+.2),r=p.r;
    oval('#0e1a08',p.x,p.y,r+2,r*.5+1.5,.8*a);oval('#2a5a12',p.x,p.y,r,r*.5,.85*a);oval('#5aa828',p.x-1,p.y-.5,r*.7,r*.32,.75*a);oval('#a8f060',p.x-r*.3,p.y-r*.12,r*.25,r*.1,.6*a);
    for(let i=0;i<3;i++){const ph=(tt*1.6+i*.37+p.x*.01)%1,bx=p.x+Math.sin(i*2.4+p.x)*r*.55,by=p.y+Math.cos(i*1.7)*r*.18;if(ph<.8){ctx.strokeStyle='#c8ff80';ctx.lineWidth=.75;ctx.globalAlpha=a*(1-ph);ctx.beginPath();ctx.arc(bx,by-ph*2,1+ph*2.5,0,6.29);ctx.stroke();}}}
  for(const g of G.gfx){const q=1-g.life/g.max;gpuMaybe();
    if(g.k==='crack'){for(const s of g.segs){if(q*2<s[4]*.6)continue;seg('#0a0806',2.2,s[0],s[1],s[2],s[3],Math.min(1,g.life/.3));seg(g.col,.9,s[0],s[1],s[2],s[3],(1-q)*1.2);}}
    else if(g.k==='dust'){const r=g.r*(.4+.6*eo(q));oval(g.col,g.x,g.y,r,r*.32,(1-q)*.55);oval('#c8b898',g.x,g.y-1,r*.6,r*.18,(1-q)*.3);}
    else if(g.k==='shock'){ctx.strokeStyle=g.col||'#fff0c0';ctx.lineWidth=2.5*(1-q)+.5;ctx.globalAlpha=1-q;ctx.beginPath();ctx.ellipse(g.x,g.y,g.r*eo(q),g.r*eo(q)*.35,0,0,6.29);ctx.stroke();}
    else if(g.k==='warn'){const pl=.5+.5*Math.sin(tt*30),r=g.r*(.5+.5*eo(Math.min(1,q*1.6)));oval('#ff3a2a',g.x,g.y,r,r*.36,.12+.1*pl);ctx.globalAlpha=.6+.3*pl;ctx.strokeStyle='#ff3a2a';ctx.lineWidth=2;ctx.beginPath();ctx.ellipse(g.x,g.y,g.r,g.r*.36,0,0,6.29);ctx.stroke();ctx.lineWidth=1;ctx.beginPath();ctx.ellipse(g.x,g.y,r,r*.36,0,0,6.29);ctx.stroke();}
    else if(g.k==='airline'){const a=Math.min(1,g.life/.4,q*6);ctx.globalAlpha=a*.85;{const o=(tt*60)%18;for(let dx=g.x-18+o;dx<g.x1;dx+=18){const u0=Math.max(g.x,dx),u1=Math.min(g.x1,dx+10);if(u1>u0)P('#ff3a2a',u0,g.y-1,u1-u0,2);}ctx.globalAlpha=a*.85;}oval('#ff3a2a',(g.x+g.x1)/2,g.y,(g.x1-g.x)/2,10,a*.1);}
    else if(g.k==='laser'){const u=g.u;if(u&&!u.dead){const mz=MZ[2],sx=u.x+mz[0]*u.face,sy=u.y-mz[1],a=Math.min(1,g.life/.3)*(.6+.4*Math.sin(tt*20));seg('#ff3a2a',2,sx,sy,g.x,g.y-6,a*.35);seg('#ff8a7a',.75,sx,sy,g.x,g.y-6,a);P('#ffffff',g.x-1,g.y-7,2,2);}}
    else if(g.k==='splat'){const a=Math.min(1,g.life/.8)*.9,gr=Math.min(1,q*10);
      for(const [dx,dy,r,sd] of g.sp){const rr=r*gr,px=g.x+dx,py=g.y+dy;ctx.globalAlpha=a;
        P('#2a5a12',px-rr,py-rr*.5,rr*2,rr);P('#6ad030',px-rr*.7,py-rr*.4,rr*1.4,rr*.7);if(sd>.5)P('#c8ff80',px-rr*.3,py-rr*.35,rr*.5,rr*.25);if(r>3)P('#4a8a2a',px+rr,py-.5,rr*.8,1);}
      ctx.globalAlpha=1;}
    else if(g.k==='drag'){const a=Math.min(1,g.life/.6),l=g.len*Math.min(1,(1-g.life/g.max)*6);seg('#141210',1.6,g.x,g.y,g.x+l*g.dir,g.y+l*.04,a*.7);seg('#5a4a3a',.6,g.x,g.y-1,g.x+l*g.dir,g.y-1+l*.04,a*.6);}
    else if(g.k==='lava'){const a=Math.min(1,g.life/.5)*(.75+.25*Math.sin(tt*9+g.x));seg('#ff5a1e',3.2,g.x0,g.y,g.x1,g.y,a*.45);seg('#ffd84a',1.2,g.x0,g.y,g.x1,g.y,a);}
    else if(g.k==='skid'){const a=Math.min(1,g.life/.6)*.5;seg('#141210',2.5,g.x0,g.y-4,g.x1,g.y-4,a);seg('#141210',2.5,g.x0,g.y+4,g.x1,g.y+4,a);}
    else if(g.k==='scorch'){oval('#141210',g.x,g.y,7,2.5,.5*(1-q));if(q<.3)oval('#ff8a3a',g.x,g.y,4,1.5,.6*(1-q/.3));}
    else if(g.k==='mark'){const pl=.5+.5*Math.sin(tt*24);ctx.globalAlpha=.4+.4*pl;ctx.strokeStyle='#ff3a2a';ctx.lineWidth=1.2;
      ctx.beginPath();ctx.moveTo(g.x-5,g.y-2);ctx.lineTo(g.x-1,g.y);ctx.lineTo(g.x+5,g.y-1.5);ctx.moveTo(g.x-1,g.y);ctx.lineTo(g.x+1,g.y+2.5);ctx.moveTo(g.x+5,g.y-1.5);ctx.lineTo(g.x+7,g.y+1);ctx.stroke();ctx.globalAlpha=1;}
    else if(g.k==='lock'){const s2=18-8*eo(Math.min(1,q*2.5)),a=Math.min(1,g.life/.25),pl=.5+.5*Math.sin(tt*20);ctx.globalAlpha=a*(.6+.4*pl);ctx.strokeStyle='#ff3a2a';ctx.lineWidth=1.5;ctx.beginPath();
      for(const [sx,sy] of [[-1,-1],[1,-1],[1,1],[-1,1]]){const cx=g.x+sx*s2,cy=g.y-10+sy*s2*.8;ctx.moveTo(cx,cy-sy*5);ctx.lineTo(cx,cy);ctx.lineTo(cx-sx*5,cy);}ctx.stroke();P('#ff3a2a',g.x-1,g.y-11,2,2);ctx.globalAlpha=1;}
    else if(g.k==='reticle'){const r=22-12*eo(Math.min(1,q*2)),a=Math.min(1,g.life/.25),rot=tt*4;ctx.globalAlpha=a;ctx.strokeStyle='#ff3a2a';ctx.lineWidth=1.5;
      ctx.beginPath();ctx.ellipse(g.x,g.y,r,r*.45,0,0,6.29);ctx.stroke();ctx.lineWidth=1;ctx.beginPath();ctx.ellipse(g.x,g.y,r+6,(r+6)*.45,0,rot,rot+1.2);ctx.stroke();ctx.beginPath();ctx.ellipse(g.x,g.y,r+6,(r+6)*.45,0,rot+3.14,rot+4.34);ctx.stroke();
      for(const [ux,uy] of [[1,0],[-1,0],[0,1],[0,-1]])seg('#ff6a4a',1.5,g.x+ux*(r-4),g.y+uy*(r-4)*.45,g.x+ux*(r+4),g.y+uy*(r+4)*.45,a);oval('#ff3a2a',g.x,g.y,2,1,a);oval('#ff3a2a',g.x,g.y,r,r*.45,a*.12);}
    else if(g.k==='gas'){const r=g.r*(.5+.5*eo(Math.min(1,q*1.5)));for(let i=0;i<4;i++){const ox=Math.sin(i*1.9+q*3)*r*.35,oy=-q*12+Math.cos(i*2.3)*r*.12;oval(i%2?'#4a7a2a':'#6a9a3a',g.x+ox,g.y+oy,r*.6,r*.32,(1-q)*.5);}for(let i=0;i<3;i++){const ph=(q*3+i*.33)%1;oval('#8ab84a',g.x+Math.sin(i*2.1+q*5)*r*.4,g.y-ph*26,r*.3*(1-ph*.5),r*.16,(1-q)*(1-ph)*.35);}}
    else if(g.k==='rock'){const up=q<.25?q/.25:q>.7?Math.max(0,1-(q-.7)/.3):1,h=g.h*up;if(h>.5){ctx.globalAlpha=1;ctx.fillStyle='#2a2420';ctx.beginPath();ctx.moveTo(g.x-6,g.y+1);ctx.lineTo(g.x-3-g.seed*2,g.y-h);ctx.lineTo(g.x+2,g.y-h*.8);ctx.lineTo(g.x+6,g.y+1);ctx.closePath();ctx.fill();
      ctx.fillStyle='#6a5a48';ctx.beginPath();ctx.moveTo(g.x-4.5,g.y);ctx.lineTo(g.x-2.5-g.seed*2,g.y-h+1.5);ctx.lineTo(g.x+1.5,g.y-h*.8+1);ctx.lineTo(g.x+4.5,g.y);ctx.closePath();ctx.fill();P('#a89880',g.x-2.5-g.seed*2,g.y-h+1.5,2,1.5);}}}
  ctx.globalAlpha=1;
}
function drawSpikes(){for(const s of G.spikes){const q=s.t/s.dur,up=q<.1?eo(q/.1):q>.75?Math.max(0,1-(q-.75)/.25):1,h=s.h*up;if(h<1)continue;
  const tx=s.x+s.lean*h,ty=s.y-h;ctx.globalAlpha=1;
  ctx.fillStyle='#0a0806';ctx.beginPath();ctx.moveTo(s.x-s.w/2-1,s.y+1);ctx.lineTo(tx,ty-1.5);ctx.lineTo(s.x+s.w/2+1,s.y+1);ctx.closePath();ctx.fill();
  ctx.fillStyle='#b0a690';ctx.beginPath();ctx.moveTo(s.x-s.w/2,s.y);ctx.lineTo(tx,ty);ctx.lineTo(s.x+s.w/2,s.y);ctx.closePath();ctx.fill();
  ctx.fillStyle='#e8e0cc';ctx.beginPath();ctx.moveTo(s.x-s.w/2+1,s.y);ctx.lineTo(tx,ty+1);ctx.lineTo(s.x,s.y);ctx.closePath();ctx.fill();
  P('#8a1a14',tx-1,ty+2,2,Math.min(4,h*.2));P('#3a2a1a',s.x-s.w/2-2,s.y-1,s.w+4,2.5);P('#5a4a3a',s.x-s.w/2-1,s.y-1.5,3,1.5);}}
function drawDomes(tt){for(const d of G.domes){const q=d.t/d.max,ap=Math.min(1,d.t/.2)*(q>.85?.5+.5*Math.sin(tt*40):1),cx=d.x,cy=d.y-14,rx=36,ry=30;
  oval('#46e0e8',cx,cy,rx+3,ry+3,.07*ap);oval('#46e0e8',cx,cy,rx,ry,.16*ap);oval('#d0fcff',cx-10,cy-12,10,6,.2*ap);
  ctx.globalAlpha=.4*ap;ctx.strokeStyle='#46e0e8';ctx.lineWidth=.75;
  for(let j=-2;j<=2;j++)for(let i=-3;i<=3;i++){const hx=cx+i*10+(j%2?5:0),hy=cy+j*9;if(((hx-cx)/rx)**2+((hy-cy)/ry)**2>.8)continue;
    {const lit=Math.max(0,1-Math.abs(((tt*1.6+i*.13+j*.29)%1)-.5)*6);if(lit>0){ctx.globalAlpha=lit*.5*ap;ctx.fillStyle='#46e0e8';ctx.beginPath();for(let k=0;k<=6;k++){const a=k*1.047+.52;ctx[k?'lineTo':'moveTo'](hx+Math.cos(a)*4.5,hy+Math.sin(a)*4.5);}ctx.fill();ctx.globalAlpha=.4*ap;}}ctx.beginPath();for(let k=0;k<=6;k++){const a=k*1.047+.52,px=hx+Math.cos(a)*4.5,py=hy+Math.sin(a)*4.5;if(k)ctx.lineTo(px,py);else ctx.moveTo(px,py);}ctx.stroke();}
  ctx.globalAlpha=.9*ap;ctx.strokeStyle='#46e0e8';ctx.lineWidth=1.5;ctx.beginPath();ctx.ellipse(cx,cy,rx,ry,0,0,6.29);ctx.stroke();
  ctx.strokeStyle='#ffffff';ctx.lineWidth=1.2;ctx.beginPath();ctx.ellipse(cx,cy,rx,ry,0,tt*3,tt*3+.9);ctx.stroke();ctx.beginPath();ctx.ellipse(cx,cy,rx,ry,0,tt*3+3.14,tt*3+4);ctx.stroke();
  oval('#46e0e8',cx,d.y,rx,6,.25*ap);ctx.globalAlpha=1;}}
function drawTopFx(tt){
  for(const g of G.fx){const q=1-g.life/g.max;gpuMaybe();
    if(g.k==='boom'){const r=g.r;if(g.green){disk('#2a5a12',g.x,g.y,r*(.5+.6*eo(q)),.7*(1-q));disk('#8ef04a',g.x,g.y,r*(.35+.4*eo(q)),.8*(1-q*1.3));disk('#e8ffc0',g.x,g.y,r*.3*(1-q),1-q*2.5);continue;}
      if(q>.25)disk('#2a2624',g.x,g.y-q*14,r*(.5+.6*q),.55*(1-q));
      disk('#c0301a',g.x,g.y,r*(.45+.55*eo(Math.min(1,q*1.6))),.85*(1-q));disk('#ff8a2e',g.x,g.y-1,r*(.35+.45*eo(Math.min(1,q*1.8))),.95*(1-q*1.25));
      disk('#ffd84a',g.x,g.y-1.5,r*(.25+.3*eo(Math.min(1,q*2))),1-q*1.6);disk('#ffffff',g.x,g.y-1.5,r*.35*(1-q*3),1-q*3.5);}
    else if(g.k==='call'){const up=eo(Math.min(1,q*3))*14,pop=q<.12?1.3-q*2.5:1,a=q>.75?(1-q)/.25:1;ctx.globalAlpha=a;
      const sz=Math.round(20*pop);txt(g.s,g.x+1.5,g.y-up+1.5,'#05080a',sz,'center');txt(g.s,g.x,g.y-up,g.col,sz,'center');ctx.globalAlpha=1;}
    else if(g.k==='runlamp'){const on=Math.floor(q*8)%2===0;disk('#8ef04a',g.x,g.y,9+q*7,.3);disk(on?'#e8ffc0':'#8ef04a',g.x,g.y,on?5:3.5,.95);ctx.globalAlpha=1;}
    else if(g.k==='ghost'){ctx.globalAlpha=(1-q)*.45;drawSpr(g.img,g.x,g.y,g.flip,g.ax,g.ay,g.kk);ctx.globalAlpha=1;}
    else if(g.k==='blast'){// 气浪：一束锥形的高速气流线 + 被压扁的空气波前（锯齿短线），越远越散
      const d=g.dir,bg=g.big||1,R=(n)=>{const v=Math.sin(g.seed+n*12.9898)*43758.5453;return v-Math.floor(v);};
      for(let i=0;i<30;i++){const a=(R(i)-.5)*.8,dist=(20+q*200)*bg*(.55+R(i+50)*.6),L=(26*(1-q)+8)*bg*(.6+R(i+90)*.6),cx=g.x+Math.cos(a)*dist*d,cy=g.y+Math.sin(a)*dist*.55+(g.gy-g.y)*q*.5*R(i+7);
        seg(i%4===0?'#ffffff':i%2?'#ffc8b8':'#ff6a4a',i%4===0?2.2:1.4,cx-Math.cos(a)*L*d,cy-Math.sin(a)*L*.55,cx,cy,(1-q)*(.5+R(i+30)*.5));}
      for(let w=0;w<3;w++){const qw=q*1.4-w*.18;if(qw<0||qw>1)continue;const fx=g.x+(18+qw*170)*bg*d,h=(14+qw*46)*bg;
        ctx.globalAlpha=(1-qw)*.7;ctx.strokeStyle=w===0?'#ffffff':'#ffb0a0';ctx.lineWidth=w===0?2:1.4;ctx.beginPath();
        for(let k=0;k<=6;k++){const yy=g.y-h+k*h*2/6,xx=fx+(k%2?4:-2)*d-Math.abs(k-3)*3*d;if(k)ctx.lineTo(xx,yy);else ctx.moveTo(xx,yy);}ctx.stroke();}
      ctx.globalAlpha=1;}
    else if(g.k==='roar'){const bg=g.big||1;for(let i=0;i<5;i++){const qi=q*1.3-i*.12;if(qi<0||qi>1)continue;const r=(10+qi*60)*bg,a0=g.dir>0?-.8:3.14-.8;
      ctx.globalAlpha=(1-qi)*.95;ctx.strokeStyle=i%2?'#ff8a3a':'#ff3a2a';ctx.lineWidth=(4*(1-qi)+1)*bg;ctx.beginPath();ctx.arc(g.x,g.y,r,a0,a0+1.6);ctx.stroke();}
      ctx.globalAlpha=1;}
    else if(g.k==='shell'){const y0=FIELD_T-30,y=y0+(g.y-y0)*ei(q),x=g.x+(1-q)*30;
      for(let i=1;i<6;i++)seg(i<3?'#ffd84a':'#c8c0b0',2.5-i*.35,x+i*2.5,y-i*7,x+(i-1)*2.5,y-(i-1)*7,.8-i*.12);
      ctx.globalAlpha=1;P('#1e2024',x-2,y-5,4,8);P('#5a5e64',x-1,y-5,1.5,6);P('#c0302a',x-2,y-6,4,1.5);P('#fff0a0',x-1,y+2,2,1.5);}
    else if(g.k==='emp'){const R=40+eo(q)*640,ry=R*.5,a=1-q;ctx.save();ctx.beginPath();ctx.rect(FENCE_X+WALL_W,FIELD_T,W-FENCE_X-WALL_W,FIELD_B-FIELD_T);ctx.clip();ctx.globalAlpha=a*.12;ctx.fillStyle='#46e0e8';ctx.beginPath();ctx.ellipse(g.x,g.y,R,ry,0,0,6.29);ctx.fill();
      for(const [col,lw] of [['#46e0e8',4],['#ffffff',1.2]]){ctx.globalAlpha=a;ctx.strokeStyle=col;ctx.lineWidth=lw;ctx.beginPath();
        for(let i=0;i<=40;i++){const an=i/40*6.283,j=(i%2?1:-1)*rand(2,7),px=g.x+Math.cos(an)*(R+j),py=g.y+Math.sin(an)*(ry+j*.5);if(i)ctx.lineTo(px,py);else ctx.moveTo(px,py);}ctx.stroke();}
      disk('#ffffff',g.x,g.y,16*(1-q*2),1-q*2);ctx.restore();ctx.globalAlpha=1;}}}
function drawProd(x,y,b){if(!b.tm)return;const L=PROD[b.lvl-1],d=UNIT[b.type],bx=x+35,by=y+44;P('#0e1014',bx,by,19,L.length*3.5+1.5);
  for(let i=0;i<L.length;i++){const q=Math.min(1,b.tm[i]*(1+.1*T('brood')+.1*B('prod')+.01*GT('g_prod'))/(d.every*L[i][1])),yy=by+1.5+i*3.5;P('#2a3036',bx+1.5,yy,16,2);P(TIERC[L[i][0]-1],bx+1.5,yy,16*q,2);}}

// ====== 结算 ======
function finish(){
  SAVE.nightN=(SAVE.nightN||0)+1;/* 避难所升级界面的看广告领芯片：每打完一关可再领一次 */
  if(G.tut){state='result';TUTP=false;ENDLESS=false;const first=G.won&&!SAVE.tutDone;if(first){SAVE.tutDone=1;SAVE.seeds+=10;}persist();
    resultInfo=G.won?{title:'天亮了',tut:true,text:'尸潮退回了沙暴里。老鬼拍了拍你的肩：“守备长，第七避难所交给你了。” 教学完成！'+(first?'奖励 10 枚芯片。':'')+'正式游戏里：营房最高合并到 5 级，3 阶兵会随机释放专属技能；每守住一夜可以挑选一项增益；芯片用来在避难所升级，通关获得的天赋点永久有效。还可以试试没有终点的无尽模式。'}
      :{title:'壁垒被攻破了',tut:true,text:'老鬼把你从废墟里拽了出来：“没事，墙塌了还能再砌。再来一次！”'};show('result');return;}
  if(G.endless){endStat();state='result';const w=G.wave-1,dd=DF(),quit=!!G.quit,earned=quit?0:Math.round((Math.floor(G.kills/4)+w*2)*dd.rew*(1+.08*T('salvage'))),tpg=Math.floor(w/END_TP);/* 主动结束本局：不结算芯片 */
    SAVE.seeds+=earned;stAdd('chips',earned);if(tpg)SAVE.tp=(SAVE.tp||0)+tpg;if(!SAVE.endBest)SAVE.endBest={};const best=w>endBest(G.diff);if(best)SAVE.endBest[G.diff]=w;SAVE.ebattle=null;checkAch();persist();
    resultInfo={title:`无尽模式 · 撑过 ${w} 波`,endless:true,text:`${dd.name}难度，消灭敌人 ${G.kills} 个，`+(quit?'主动结束本局，不结算芯片':`回收芯片 ${earned} 枚`)+``+(tpg?`，获得天赋点 ${tpg} 点`:'')+`。${best?'刷新了最高纪录！':`最高纪录：${endBest(G.diff)} 波。`}每撑过 ${END_TP} 波可得 1 个天赋点。`,next:1,nextLabel:'再来一局'};
    ENDLESS=false;show('result');return;}
  state='result'; const L=G.L,ML=maxLv(), earned=Math.round((Math.floor(G.kills/4)+(G.won?3+L:0))*DF().rew*(1+.08*T('salvage'))),final=G.won&&L>=ML;
  SAVE.seeds+=earned; stAdd('chips',earned); if(G.won&&L>=SAVE.maxL&&L<ML)SAVE.maxL=L+1;
  const tpGain=final?tpClear(G.diff):0;if(tpGain)SAVE.tp=(SAVE.tp||0)+tpGain;if(final){if(!SAVE.clr)SAVE.clr={};SAVE.clr[G.diff]=(SAVE.clr[G.diff]||0)+1;}
  if(G.won){stMax('maxWin',L);SAVE.adGoldPass=Math.max(SAVE.adGoldPass||0,L);/* 守住的最远一夜 = 已守住的夜数，重打前面的夜不增加 */if(L>=3&&G.fence>=G.fenceMax)stMax('perfect',1);if(L>=10&&G.fence>=G.fenceMax)stMax('perfect10',1);if(G.diff==='hell'&&L>=15&&G.fence>=G.fenceMax)stMax('perfectHell',1);if(G.diff==='hell')stMax('winHell',L);if(L>=8&&!G.turEver&&turCount()===0)stMax('noTur',1);
    SAVE.camp={grid:G.grid.map(row=>row.map(b=>b?{type:b.type,lvl:b.lvl}:null)),bought:Object.assign({},G.bought),tur:G.tur.map(t=>t?{k:t.k,l:t.lvl}:0)};}
  SAVE.battle=null;checkAch(); persist();
  const next=G.won&&!final?L+1:L;
  resultInfo={title:G.won?(final?`全部 ${ML} 夜守住了！`:`第 ${L} 夜守住了`):'壁垒被攻破了',final,
    text:`消灭敌人 ${G.kills} 个，回收芯片 ${earned} 枚（共 ${SAVE.seeds} 枚）。`+(final?`你带着幸存者撑过了${DF().name}难度的全部 ${ML} 夜，获得天赋点 ${tpGain} 点${SAVE.clr[G.diff]>1?'（重复通关减半）':''}（共 ${SAVE.tp} 点，可在主菜单「天赋」中使用）。重新开始会清空本轮进度，从第 1 夜开始，天赋永久保留。`:G.won?`${campCount()} 座营房、${campTur()} 座炮塔原样保留到下一夜。`:'营房和炮塔恢复到这一夜开始时的样子。去避难所升级后再来，重打前几夜也能攒芯片。'),
    next,nextLabel:final?'重新开始':G.won?`开始第 ${next} 夜`:'再战一次'};
  if(G.won&&!final){buffOpts=rollBuffs();if(buffOpts.length){show('buff');return;}}
  show('result');
}
// 通关后重新开始：清空关卡进度、营房炮塔、本轮增益和看广告奖励的递增档位（保留芯片、避难所升级、成就）
function restartRun(){SAVE.maxL=1;SAVE.camp=null;SAVE.battle=null;SAVE.buffs={};/* 看广告领芯片/金币的递增档位也从头开始 */SAVE.chipAd={n:0,t:-1};SAVE.adGoldN=0;SAVE.adGoldPass=0;persist();pickL=1;startLevel(1);}
// ====== 过关三选一增益 ======
const BUFFS=[
  {id:'hp',name:'钢铁意志',desc:'全军生命 +12%',max:5,col:'#8ef04a'},
  {id:'dmg',name:'穿甲弹药',desc:'全军攻击 +12%',max:5,col:'#ff8a3a'},
  {id:'prod',name:'紧急征召',desc:'所有营房出兵速度 +10%',max:5,col:'#46e0e8'},
  {id:'atk',name:'战斗兴奋剂',desc:'全军攻击速度 +10%',max:5,col:'#ff5a4a'},
  {id:'move',name:'轻装急行',desc:'全军移动速度 +10%',max:3,col:'#c4ccd4'},
  {id:'armor',name:'复合护甲',desc:'全军受到的伤害 -8%',max:5,col:'#8a96a0'},
  {id:'fence',name:'加固壁垒',desc:'壁垒耐久上限 +15%',max:5,col:'#e8c040'},
  {id:'regen',name:'战地维修',desc:'壁垒每秒恢复 0.4% 耐久',max:3,col:'#e8c040'},
  {id:'tur',name:'炮塔超频',desc:'所有炮塔伤害 +15%',max:5,col:'#ffb040'},
  {id:'gold',name:'物资补给',desc:'每夜开局金币 +40',max:5,col:'#e8c040'},
  {id:'bounty',name:'赏金猎人',desc:'击杀获得的金币 +15%',max:5,col:'#e8c040'},
  {id:'cheap',name:'就地取材',desc:'营房造价 -8%',max:4,col:'#c0602e'},
  {id:'skill',name:'老兵本能',desc:'三级兵技能触发率 +30%，技能冷却 -15%',max:3,col:'#46e0e8'},
  {id:'cd',name:'快速装填',desc:'迫击炮、震爆弹和空袭冷却 -15%',max:3,col:'#ff8a3a',req:()=>T('pumpkin')>0||T('storm')>0||T('air')>0},
];
let buffOpts=[];
// ====== 激励视频广告（预留给 TapTap）======
// 平台接入点：PF_adMode() 返回 'sdk' 时调用 PF_showRewardedAd(位置, 回调(ok))；未接入时走游戏内的测试占位广告。
let AD=null;
/* 看广告领金币：每夜最多 3 次；第 1 次 100，之后每次比上一次多 20%（取整到 10）；累计次数存在存档里，跨夜继续累加（开始新游戏时清零） */
const AD_GOLD_MAX=3;   // 每夜看广告领金币的次数上限
const AD_GOLD_BASE=100,AD_GOLD_GROW=1.2;
/* 另外每守住一夜（战役：本轮第一次守住的夜才算，重打不加；无尽：本局每撑过一波），可领取的金币再多 50（不看广告也会涨）；这部分只是加在总数上，不参与 ×1.2 */
const AD_GOLD_PASS=50;
const adGold=cost=>Math.round(AD_GOLD_BASE*Math.pow(AD_GOLD_GROW,SAVE.adGoldN||0)/10)*10+AD_GOLD_PASS*adGoldPassN();
function adGoldPassN(){return G&&G.endless?Math.max(0,(G.wave||1)-1):(SAVE.adGoldPass||0);}
const adGoldLeft=()=>!!G&&!G.tut&&(G.adGold||0)<AD_GOLD_MAX;
// TapTap：直接调用引擎的 sdk:ShowRewardVideoAd（不依赖 main.lua 里的 PF_showRewardedAd，避免平台层的超时提示）
const hasSdk=()=>{try{return typeof sdk!=='undefined'&&!!sdk&&!!sdk.ShowRewardVideoAd;}catch(e){return false;}};
const adSdkMode=()=>PF_adMode()==='sdk'||hasSdk();
const AD_GRACE=30;   // SDK 先报失败后，再等多少秒看广告会不会晚到（有的设备先回调失败、过一会儿又把广告弹出来）
function showAd(place,cb){if(AD)return;
  // 接入真实广告时：先立刻显示「广告加载中」遮罩（让玩家知道点击生效了），隔两帧再调用 SDK，
  // 这样即使 SDK 拉取广告需要几秒、甚至卡住主线程，画面也不会像死机。
  if(adSdkMode()){AD={place,t:0,cb,ps:state,sc:GUI.screen,g:G,sdk:true,called:false,fr:0,failT:-1,paid:false};if(state==='play')state='adpause';show('adwait');return;}
  AD={place,t:0,cb,ps:state,sc:GUI.screen};if(state==='play')state='adpause';show('ad');}
// 统一处理 SDK 回调：同一次广告可能先回调失败、再回调成功，也可能回调两次，只发一次奖励
function adResult(a,ok,msg){console.log('[AdUI] result ok='+ok+' msg='+msg+' t='+(a.t||0).toFixed(1)+' active='+(AD===a));
  if(a.paid)return;
  if(ok){a.paid=true;adPreload();
    a.rewardGranted=true;/* GameGrowth 埋点据此记录领奖 */
    if(AD===a){finishAd(true);return;}
    // 遮罩已关（等太久判定为不可用）后广告才播完：仍在原来的界面就照常发奖励
    const same=a.ps==='play'?(G===a.g&&G&&!G.over):(GUI.screen===a.sc);
    if(same){sfx('coin',.8);a.cb();}else a.rewardGranted=false;return;}
  if(AD!==a)return;
  if(msg==='embed manual close'){finishAd(false);toast('需要完整观看广告才能获得奖励');adPreload();return;}
  if(msg==='unsupported platform'&&PF_adMode()!=='sdk'){AD=null;AD={place:a.place,t:0,cb:a.cb,ps:a.ps,sc:a.sc};show('ad');return;}
  // 其他失败：先不关遮罩，继续等一会儿，广告晚到也能领到奖励
  if(a.failT<0)a.failT=a.t;
  // GameGrowth 在广告还没加载好时会先回 request_rejected，随后广告加载完仍会自动播放：保持「广告加载中」界面等它
  // 刚发起 3 秒内就报失败，多半是广告还没加载好（随后仍会自动播放），同样继续等
  if(msg==='request_rejected'||(a.t<3&&['busy','timeout','sdk_error','duplicate','unsupported platform'].indexOf(msg)<0&&String(msg).indexOf('调用出错')!==0)){console.log('[AdUI] early fail, keep waiting: '+msg);return;}
  if(a.pf){finishAd(false);toast('广告暂时不可用，请稍后再试');}}
function adCall(){const a=AD;a.called=true;
  // 兼容两种回调写法：cb(nil, ok)（Lua 平台层约定）和 cb(ok)；sdk 的回调参数是 {success, msg}
  const onRes=(x,y)=>{const r=y===undefined?x:y;let ok=false,msg='';
    if(r!==null&&r!==undefined&&typeof r==='object'){ok=r.success===true;msg=r.msg?String(r.msg):'';}else ok=r===true;
    adResult(a,ok,msg);};
  const pfOk=(()=>{try{return typeof PF_AD_V==='number'&&PF_AD_V>=2;}catch(e){return false;}})();/* 新版平台层（main.lua）已修好回调，交给它；旧版平台层会把加载中误判为失败，直接调 sdk */
  a.pf=pfOk||!hasSdk();/* 新版平台层报失败就是真失败，直接提示；遮罩关后广告若仍播完，照样补发奖励 */
  if(!pfOk&&hasSdk()){try{sdk.ShowRewardVideoAd((x,y)=>onRes(x,y));}catch(e){adResult(a,false,'error');}}
  else PF_showRewardedAd(a.place,(x,y)=>onRes(x,y));}
// 预加载下一条广告（平台层提供 PF_preloadRewardedAd 时才调用）
function adPreload(){if(adSdkMode()&&typeof PF_preloadRewardedAd==='function')PF_preloadRewardedAd();}
function drawAdWaitUI(dt){
  if(!AD){hideAll();return;}AD.t+=dt||0;AD.fr++;if(!AD.called&&AD.fr>=2){AD.called=true;/* 在这里置位：外部包装的 adCall 不会替我们置位，否则每帧都会重新请求广告 */adCall();if(!AD)return;}
  if(AD.failT>=0&&AD.t-AD.failT>=AD_GRACE){finishAd(false);toast('广告暂时不可用，请稍后再试');return;}
  uRect('rgba(0,0,0,.6)',0,0,W,H);uHit('dim',0,0,W,H,null);const c=uCard(420,150);let y=c.y+46;
  const dots='.'.repeat(1+(Math.floor(AD.t*2)%3));uText('广告加载中'+dots,c.x+c.w/2,y,UC.ink,22,'center');y+=40;
  uText(AD.failT>=0?'广告还在准备，加载完成后会自动播放':'加载完成后会自动播放',c.x+c.w/2,y,UC.muted,14,'center');}
function finishAd(ok){const a=AD;AD=null;if(!a)return;
  if(a.ps==='play'){hideAll();state='play';}else{state=a.ps;show(a.sc);}
  if(ok){sfx('coin',.8);a.cb();}}
// 避难所升级：看广告领芯片。每关一次；第 n 次领 10×n 枚，100 枚封顶（次数累计，开始新游戏时清零，和芯片一起重来）
const CHIP_AD_STEP=10,CHIP_AD_MAX=100;
const chipAdSt=()=>{if(!SAVE.chipAd||typeof SAVE.chipAd!=='object')SAVE.chipAd={n:0,t:-1};return SAVE.chipAd;};
const chipAdAmt=()=>Math.min(CHIP_AD_MAX,CHIP_AD_STEP*(chipAdSt().n+1));
const chipAdAvail=()=>chipAdSt().t!==(SAVE.nightN||0);
function chipAdReward(){if(!chipAdAvail())return;showAd('chips',()=>{if(!chipAdAvail())return;const st=chipAdSt(),n=chipAdAmt();
  SAVE.seeds+=n;st.n++;st.t=SAVE.nightN||0;persist();checkAch();toast(`获得 <b>${n}</b> 枚芯片`);});}
function adGoldReward(cost){if(!adGoldLeft())return;const n=adGold(cost);showAd('gold',()=>{G.gold+=n;G.adGold=(G.adGold||0)+1;SAVE.adGoldN=(SAVE.adGoldN||0)+1;persist();toast(`获得 <b>${n}</b> 金币`);});}
function drawAdUI(dt){
  if(!AD){hideAll();return;}AD.t+=dt||0;const D=3,done=AD.t>=D;
  uRect('rgba(0,0,0,.85)',0,0,W,H);uHit('dim',0,0,W,H,null);const c=uCard(560,300);let y=c.y+40;
  uTitle('广告',c,y);y+=34;
  uPara('这里将播放 TapTap 激励视频广告。当前为测试占位，正式接入后替换为真实广告。',c.x+40,y,c.w-80,UC.muted,14,20,'center');y+=60;
  uRect(UC.edge,c.x+60,y,c.w-120,10);uRect(UC.leaf,c.x+61,y+1,(c.w-122)*Math.min(1,AD.t/D),8);y+=26;
  uText(done?'广告播放完毕':`${Math.ceil(D-AD.t)} 秒后可领取奖励`,c.x+c.w/2,y,done?UC.leaf:UC.ink,15,'center');y+=34;
  const bw=180,gap=14,tx=c.x+c.w/2-(bw*2+gap)/2;
  uBtn('adOk','领取奖励',tx,y,bw,40,()=>finishAd(true),null,20,!done);uBtn('adNo','关闭（不领取）',tx+bw+gap,y,bw,40,()=>finishAd(false),'ghost');}
function takeAllBuffs(){const bs=buffOpts.slice();for(const b of bs){if(ENDLESS&&G&&G.endless)EBUF[b.id]=(EBUF[b.id]||0)+1;else{if(!SAVE.buffs)SAVE.buffs={};SAVE.buffs[b.id]=B(b.id)+1;}}
  persist();sfx('buff');toast(`获得全部增益：<b>${bs.map(b=>b.name).join('、')}</b>`);
  if(ENDLESS&&G&&G.endless){hideAll();state='play';}else show('result');}
const buffPool=()=>BUFFS.filter(b=>B(b.id)<b.max&&(!b.req||b.req()));
// ex：刷新时尽量换掉当前的选项（可选的不够 3 个新的时，再从当前选项里补）
function rollBuffs(ex){const all=buffPool(),pool=all.filter(b=>!ex||ex.indexOf(b)<0),rest=all.filter(b=>ex&&ex.indexOf(b)>=0),out=[];
  if(!ex)BUFF_REF=0;
  while(out.length<3&&pool.length){const i=(Math.random()*pool.length)|0;out.push(pool[i]);pool.splice(i,1);}
  while(out.length<3&&rest.length){const i=(Math.random()*rest.length)|0;out.push(rest[i]);rest.splice(i,1);}return out;}
// 看广告刷新三选一：每次奖励最多刷新 BUFF_REF_MAX 次
const BUFF_REF_MAX=3;let BUFF_REF=0,BUFF_FX=0;
const canRefBuff=()=>BUFF_REF<BUFF_REF_MAX&&buffPool().length>buffOpts.length;
function refreshBuffs(){BUFF_REF++;buffOpts=rollBuffs(buffOpts);BUFF_FX=PF_now();sfx('buff',.6);toast('增益选项已刷新');}
function takeBuff(b){sfx('buff');if(ENDLESS&&G&&G.endless){EBUF[b.id]=(EBUF[b.id]||0)+1;toast(`获得增益：<b>${b.name}</b>`);hideAll();state='play';return;}if(!SAVE.buffs)SAVE.buffs={};SAVE.buffs[b.id]=B(b.id)+1;persist();toast(`获得增益：<b>${b.name}</b>`);show('result');}
function drawBuffUI(){
  uDim();const c=uCard(800,404);let y=c.y+40;uTitle(G&&G.endless?`撑过了第 ${G.wave-1} 波`:resultInfo?resultInfo.title:'守住了',c,y);y+=32;
  uText(G&&G.endless?'选择一项增益，本局无尽模式内一直生效':'选择一项增益，本轮之后的每一夜都生效',c.x+c.w/2,y,UC.muted,15,'center');y+=26;
  const cw=230,ch=230,gap=20,x0=c.x+c.w/2-(cw*3+gap*2)/2,tt=PF_now()/1000;
  buffOpts.forEach((b,i)=>{const x=x0+i*(cw+gap),n=B(b.id);
    uFrame(x,y,cw,ch,UC.dark,b.col,2);uRect(b.col,x+2,y+2,cw-4,4);uRect(shade(b.col,.45),x+2,y+2,cw-4,1);uRect(shade(b.col,-.45),x+2,y+6,cw-4,1);
    uRect('rgba(255,255,255,.035)',x+2,y+7,cw-4,80);uCorners(x+6,y+10,cw-12,ch-16,shade(b.col,-.15),12);
    for(let k=0;k<6;k++)uRect(`rgba(255,255,255,${(.02+k*.004).toFixed(3)})`,x+cw-30+k*4,y+10,2,14-k*2);
    uRect(UC.edge,x+16,y+112,cw-32,1);uRect(shade(b.col,-.55),x+16,y+113,cw-32,1);uRect(b.col,x+cw/2-3,y+111,7,3);
    const cx=x+cw/2,cy=y+58,pl=.5+.5*Math.sin(tt*3+i);
    for(let r=26;r>16;r-=3){ctx.globalAlpha=.06+.04*pl;ctx.fillStyle=b.col;ctx.beginPath();ctx.moveTo(cx,cy-r);ctx.lineTo(cx+r,cy);ctx.lineTo(cx,cy+r);ctx.lineTo(cx-r,cy);ctx.closePath();ctx.fill();}
    ctx.globalAlpha=1;ctx.fillStyle='#05080a';ctx.beginPath();ctx.moveTo(cx,cy-17);ctx.lineTo(cx+17,cy);ctx.lineTo(cx,cy+17);ctx.lineTo(cx-17,cy);ctx.closePath();ctx.fill();
    ctx.fillStyle=b.col;ctx.beginPath();ctx.moveTo(cx,cy-14);ctx.lineTo(cx+14,cy);ctx.lineTo(cx,cy+14);ctx.lineTo(cx-14,cy);ctx.closePath();ctx.fill();
    ctx.fillStyle='rgba(255,255,255,.35)';ctx.beginPath();ctx.moveTo(cx,cy-14);ctx.lineTo(cx+14,cy);ctx.lineTo(cx,cy);ctx.closePath();ctx.fill();
    uText(b.name.charAt(0),cx,cy+1,'#05080a',16,'center');
    uText(b.name,cx,y+102,b.col,20,'center');
    uPara(b.desc,x+16,y+122,cw-32,UC.ink,14,20,'center');
    for(let k=0;k<b.max;k++){const px=cx-(b.max*12-4)/2+k*12;uRect(UC.edge,px-1,y+175,10,10);uRect(k<n?shade(b.col,-.35):k===n?'#b8c0c8':'#1a2026',px,y+176,8,8);uRect(k<n?b.col:k===n?'#ffffff':UC.inner,px+1,y+177,6,5);if(k<=n)uRect('rgba(255,255,255,.5)',px+1,y+177,3,1);}
    uText(n?`已有 ${n} 层 → ${n+1} 层`:'新增益',cx,y+198,UC.muted,12,'center');
    uHit('buff'+i,x,y,cw,ch,()=>takeBuff(b));});
  {const fq=1-(PF_now()-BUFF_FX)/350;if(fq>0){ctx.globalAlpha=.5*fq;uRect('#ffffff',x0,y,cw*3+gap*2,ch);ctx.globalAlpha=1;}}
  y+=ch+14;const bts=[];
  if(buffOpts.length>1)bts.push(['buffAd',`看广告 · ${buffOpts.length} 项全部获得`,()=>showAd('buffs',takeAllBuffs),'cy',false]);
  if(buffPool().length>buffOpts.length){const left=BUFF_REF_MAX-BUFF_REF;bts.push(['buffRef',left>0?`看广告 · 刷新选项（剩 ${left} 次）`:'本次刷新次数已用完',()=>showAd('buffref',refreshBuffs),'alt',left<=0]);}
  if(bts.length){const bw=300,gp=16,bx=c.x+c.w/2-(bw*bts.length+gp*(bts.length-1))/2;bts.forEach((q,i)=>uBtn(q[0],q[1],bx+i*(bw+gp),y,bw,36,q[2],q[3],17,q[4]));}
  else uText('点击卡片选择',c.x+c.w/2,y+10,UC.dim,13,'center');
}
// ====== 界面（原 HTML 浮层，改为画布绘制；坐标 = 逻辑 1170×540）======
const UC={bg:'#0b0e12',ink:'#e6eef0',panel:'#1a2026',edge:'#05080a',inner:'#2a323a',gold:'#e8c040',rust:'#c0602e',leaf:'#8ef04a',muted:'#8a96a0',dim:'#46505a',cyan:'#46e0e8',dark:'#11161b'};
const BTNC={'':UC.gold,alt:UC.leaf,cy:UC.cyan,ghost:UC.dim};
const GUI={screen:null,hits:[],press:null,scrollY:0,scrollMax:0,view:null,toastQ:[],toastT:0,toastCur:null,ask:null,codexFi:0,codexAcc:0};
const OVS=['menu','select','shop','result','buff','gtal','endsel','ad','codex','ach','help','settings','pause','slots'];
let pickL=1,backTo='menu',resultInfo=null;
function hideAll(){GUI.screen=null;GUI.press=null;}
function show(id){/* 每次打开避难所升级 / 图鉴都从第一栏开始 */if(id!==GUI.screen){if(id==='shop')shopCat=CATS[0][0];if(id==='codex')codexTab=CTABS[0][0];}GUI.screen=id;GUI.scrollY=0;GUI.press=null;GUI.codexFi=0;GUI.pcw=0;GUI.pch=0;}
function goMenu(){state='menu';ENDLESS=false;TUTP=false;G=null;drag=null;show('menu');}
const hasProg=()=>!!(SAVE.battle||SAVE.camp||SAVE.maxL>1||SAVE.seeds>0||Object.keys(SAVE.tal).some(k=>SAVE.tal[k]>0));
// ---- 每日签到：每天一次；连续签到第 1 天领 1 点天赋点，之后每天多 1 点，7 天一轮（第 8 天又从 1 点开始）。
// 必须连续：上次签到不是昨天（也不是今天）就算断签，从第 1 天重新开始。n=累计签到天数，c=当前连续天数
const dayKey=t=>String(PF_fmtTime(t)).split(' ')[0];// 本地日期（只用来比较是不是同一天）
const todayKey=()=>dayKey(PF_time()),yestKey=()=>dayKey(PF_time()-864e5);
const signAvail=()=>SAVE.sign.last!==todayKey();
const signStreak=()=>{const l=SAVE.sign.last;return l&&(l===todayKey()||l===yestKey())?(SAVE.sign.c||0):0;};
const signBroken=()=>(SAVE.sign.c||0)>0&&signStreak()===0;
const signRew=()=>signStreak()%7+1;
// 距上次签到过了几天（1=昨天签过；超过 8 天或从没签过记 99）
const signGap=()=>{const l=SAVE.sign.last;if(!l)return 99;for(let k=0;k<=8;k++)if(dayKey(PF_time()-k*864e5)===l)return k;return 99;};
// 补签：今天还没签、之前有连续记录、漏签不超过 6 天时，每看一次广告补上最早漏掉的那一天（照常发那天的天赋点，连续天数 +1）
const SIGN_FIX_MAX=6;
const signMissed=()=>{const g=signGap();return signAvail()&&(SAVE.sign.c||0)>0&&g>=2&&g-1<=SIGN_FIX_MAX?g-1:0;};
function doSignFix(){if(!signMissed())return;showAd('signfix',()=>{const m=signMissed();if(!m)return;const g=m+1,r=(SAVE.sign.c||0)%7+1;
  SAVE.tp=(SAVE.tp||0)+r;SAVE.sign.c=(SAVE.sign.c||0)+1;SAVE.sign.n++;SAVE.sign.last=dayKey(PF_time()-(g-1)*864e5);persist();
  toast(m>1?`补签成功：+${r} 天赋点，还漏 ${m-1} 天`:`补签成功：+${r} 天赋点，连续签到已接上`);});}
function doSign(){if(!signAvail())return;const r=signRew();SAVE.tp=(SAVE.tp||0)+r;SAVE.sign.c=signStreak()+1;SAVE.sign.n++;SAVE.sign.last=todayKey();persist();sfx('coin',.9);sfx('ach',.6);toast(`签到成功：获得天赋点 <b>${r}</b> 点`);}
function newGame(){setCurSlot(0);/* 新一轮不沿用旧存档位，第一次保存时让玩家重新选，避免悄悄覆盖旧档 */const k=DEF();for(const f of ['ach','achC','seen','seenV','st','opt','tp','gtal','endBest','sign'])k[f]=SAVE[f];SAVE=k;persist();pickL=1;}
function toast(html){/* 外部广告 SDK 会抢先弹「广告暂不可用」，随后广告照样加载播放，这条提示会误导玩家，一律不显示（游戏自己的提示用的是「暂时不可用」） */if(String(html).indexOf('广告暂不可用')>=0){console.log('[AdUI] hid toast: '+html);return;}GUI.toastQ.push(html);}
function tickToast(dt){
  if(GUI.toastT>0){GUI.toastT-=dt;if(GUI.toastT<=0)GUI.toastCur=null;}
  if(GUI.toastQ.length&&GUI.toastT<=0){GUI.toastCur=GUI.toastQ.shift();GUI.toastT=2.6;}
}
function ask(title,msg,yes,fn){GUI.ask={title,msg,yes:yes||'确定',fn};GUI.press=null;}

// ---- 绘制原语
function uFont(size){ctx.font=`${size}px ${FONT}`;}
function uText(s,x,y,col,size,align='left',shadow=0,base='middle'){uFont(size);ctx.textAlign=align;ctx.textBaseline=base;
  if(shadow){ctx.fillStyle=UC.edge;ctx.fillText(s,x+shadow,y+shadow);}ctx.fillStyle=col;ctx.fillText(s,x,y);}
function uRect(col,x,y,w,h){ctx.fillStyle=col;ctx.fillRect(x,y,w,h);}
// 颜色明暗：f>0 往白里提亮，f<0 压暗（结果缓存）
const _SHC={};const _HX='0123456789abcdef';
function shade(c,f){const k=c+'|'+f;const o=_SHC[k];if(o)return o;const v=i=>_HX.indexOf(c.charAt(i).toLowerCase())*16+_HX.indexOf(c.charAt(i+1).toLowerCase());// 用 charAt：Lua 运行时不支持 str[i]
  const t=x=>{x=Math.round(f>0?x+(255-x)*f:x*(1+f));x=x<0?0:x>255?255:x;return _HX.charAt((x/16)|0)+_HX.charAt(x%16);};const r='#'+t(v(1))+t(v(3))+t(v(5));_SHC[k]=r;return r;}
// 铆钉：深色底座 + 金属钉帽 + 高光点
function uRivet(x,y){uRect(UC.edge,x-1,y-1,4,4);uRect('#6a747e',x,y,2,2);uRect('#c8d0d8',x,y,1,1);}
// 金色转角护条
function uCorners(x,y,w,h,col,len=12){uRect(col,x,y,len,2);uRect(col,x,y,2,len);uRect(col,x+w-len,y,len,2);uRect(col,x+w-2,y,2,len);
  uRect(col,x,y+h-2,len,2);uRect(col,x,y+h-len,2,len);uRect(col,x+w-len,y+h-2,len,2);uRect(col,x+w-2,y+h-len,2,len);}
function uFrame(x,y,w,h,fill,edge=UC.edge,bw=2){uRect(edge,x,y,w,h);uRect(fill,x+bw,y+bw,w-bw*2,h-bw*2);
  if(w>14&&h>14){uRect('rgba(255,255,255,.06)',x+bw,y+bw,w-bw*2,1);uRect('rgba(0,0,0,.28)',x+bw,y+h-bw-1,w-bw*2,1);}}
// 内容格：深色底 + 左侧色条 + 顶部亮带 + 右上切角 + 右下螺丝；glow=true 时边框呼吸发光（可购买/可领取）
function uCell(x,y,w,h,accent,glow){x=Math.round(x);y=Math.round(y);w=Math.round(w);
  if(glow){const a=.35+.3*Math.sin(PF_now()/260);ctx.globalAlpha*=1;uRect(accent,x-2,y-2,w+4,h+4);uRect(UC.edge,x-1,y-1,w+2,h+2);uRect(`rgba(0,0,0,${(1-a).toFixed(2)})`,x-2,y-2,w+4,h+4);}
  uRect(UC.edge,x,y,w,h);uRect(UC.dark,x+2,y+2,w-4,h-4);
  uRect('rgba(255,255,255,.045)',x+2,y+2,w-4,Math.min(20,Math.round(h*.32)));uRect('rgba(255,255,255,.08)',x+5,y+2,w-7,1);uRect('rgba(0,0,0,.32)',x+2,y+h-3,w-4,1);
  uRect(accent,x+2,y+2,3,h-4);uRect(shade(accent,.4),x+2,y+2,3,2);uRect(shade(accent,-.4),x+4,y+2,1,h-4);
  uRect(UC.edge,x+w-9,y+2,7,2);uRect(UC.edge,x+w-7,y+4,5,2);uRect(UC.edge,x+w-5,y+6,3,2);uRect(shade(accent,-.2),x+w-11,y+2,2,1);uRect(shade(accent,-.2),x+w-3,y+10,1,2);
  uRect('#262e36',x+w-8,y+h-8,4,4);uRect('#5a646e',x+w-8,y+h-8,2,2);uRect('#0b0e12',x+w-6,y+h-6,1,1);}
// 凹槽进度条：segs>1 时按等级画分段刻度
function uBar(x,y,w,h,frac,col,segs){x=Math.round(x);y=Math.round(y);w=Math.round(w);uRect(UC.edge,x,y,w,h);uRect('#12171c',x+1,y+1,w-2,h-2);uRect('rgba(0,0,0,.45)',x+1,y+1,w-2,1);
  const fw=Math.round((w-2)*clamp(frac,0,1));if(fw>0){uRect(shade(col,-.38),x+1,y+1,fw,h-2);uRect(col,x+1,y+1,fw,Math.max(1,h-3));uRect(shade(col,.5),x+1,y+1,fw,1);}
  if(segs>1&&segs<=40)for(let k=1;k<segs;k++)uRect('rgba(5,8,10,.75)',x+1+Math.round((w-2)*k/segs),y+1,1,h-2);}
// 分隔饰线：两段金线 + 中间菱形
function uRule(cx,y,len){cx=Math.round(cx);y=Math.round(y);for(const sg of [-1,1]){const x0=sg>0?cx+8:cx-8-len;uRect(UC.edge,x0,y-1,len,3);uRect('#8a6a20',x0,y-1,len,1);uRect(UC.gold,x0+(sg>0?0:len-len*.5),y,len*.5,1);}
  uRect(UC.edge,cx-5,y-5,11,11);uRect(UC.gold,cx-3,y-1,7,3);uRect(UC.gold,cx-1,y-3,3,7);uRect('#fff0b0',cx-1,y-1,1,1);}
// 头像背景（图鉴卡、出征准备的敌人头像）
function uBackdrop(x,y,w,h,seed){x=Math.round(x);y=Math.round(y);w=Math.round(w);h=Math.round(h);
  uRect('#141a21',x,y,w,h);uRect('#1a2129',x,y+Math.round(h*.3),w,Math.round(h*.25));uRect('#20282f',x,y+Math.round(h*.55),w,Math.round(h*.25));
  let r=seed*9301+49297;const rnd=()=>{r=(r*9301+49297)%233280;return r/233280;};
  for(let bx=x;bx<x+w;){const bw=4+Math.round(rnd()*10),bh=Math.round(h*(.12+rnd()*.3)),gy=y+Math.round(h*.8);uRect('#10151a',bx,gy-bh,Math.min(bw,x+w-bx),bh);if(rnd()<.35&&bw>5)uRect('rgba(232,192,64,.35)',bx+2,gy-bh+3,1,1);bx+=bw+Math.round(rnd()*3);}
  const gy=y+Math.round(h*.8);uRect('#2a3139',x,gy,w,h-(gy-y));uRect('#3a434c',x,gy,w,1);for(let k=0;k<w;k+=9)uRect('#232a31',x+k,gy+3,5,1);
  uRect('rgba(255,255,255,.05)',x+w/2-w*.28,gy-2,w*.56,4);uRect('rgba(255,255,255,.04)',x+w/2-w*.18,gy-5,w*.36,3);}
// 芯片图标（货币）与天赋星图标
function uChipIco(x,y){x=Math.round(x);y=Math.round(y);for(let k=0;k<3;k++){uRect('#c8a040',x+2+k*3,y-1,1,2);uRect('#c8a040',x+2+k*3,y+9,1,2);uRect('#c8a040',x-1,y+2+k*3,2,1);uRect('#c8a040',x+9,y+2+k*3,2,1);}
  uRect(UC.edge,x,y,10,10);uRect('#2e4a3a',x+1,y+1,8,8);uRect('#4a7a5a',x+1,y+1,8,1);uRect('#8ef04a',x+3,y+3,4,4);uRect('#d8ffb0',x+3,y+3,1,1);}
// 天赋点图标：多面青色晶体（O 描边 W 闪光 L 亮面 M 中间 D 暗面）
const GEM11=['....OOO....','...OWLMO...','..OWLLMMO..','.OLLLLMMMO.','OLLLLLMMMDO','OMMMMMDDDDO','.OMMMMDDDO.','..OMMMDDO..','...OMMDO...','....ODO....','.....O.....'],
  GEMC={O:'#05080a',W:'#ffffff',L:'#9af6ff',M:'#46e0e8',D:'#1a8a96'};
function uTalIco(x,y,k=1){x=Math.round(x);y=Math.round(y);for(let r=0;r<11;r++){const row=GEM11[r];for(let c=0;c<11;c++){const ch=row.charAt(c);if(ch!=='.')uRect(GEMC[ch],x+c*k,y+r*k,k,k);}}
  const tw=(PF_now()/700)%3;if(tw<.35){uRect('#ffffff',x+9*k,y,k,k*3);uRect('#ffffff',x+8*k,y+k,k*3,k);}}
// 难度图标（11×11）：简单=急救箱，普通=盾牌，困难=骷髅，噩梦=长角的恶魔骷髅（头顶火苗会跳动）
const DICO={
  easy:{p:['...OOOOO...','...O...O...','OOOOOOOOOOO','OLLLLLLLLLO','OGGGWWWGGgO','OGGGWWWGGgO','OGWWWWWWWgO','OGGGWWWGGgO','OGGGWWWGGgO','OggggggggdO','OOOOOOOOOOO'],c:{O:'#05080a',L:'#a8e070',G:'#5ab02a',g:'#3a7a1a',d:'#24500e',W:'#ffffff'}},
  normal:{p:['OOOOOOOOOOO','OLLLLCCCCcO','OLCCCCCCCcO','OLCWCCCWCcO','OLCCWCWCCcO','OLCCCWCCCcO','.OCCCCCCcO.','.OCCCCCCcO.','..OCCCCcO..','...OCCcO...','....OOO....'],c:{O:'#05080a',L:'#c0fcff',C:'#46e0e8',c:'#1a8a96',W:'#0b3a40'}},
  hard:{p:['...OOOOO...','..OLLLLKO..','.OLLLLLKKO.','OLLLLLLKKKO','OLOOOLOOOKO','OLOOOLOOOKO','OLLLOOLLKKO','.OLLLLLKKO.','..OLOLOKO..','..OLOLOKO..','...OOOOO...'],c:{O:'#05080a',L:'#ffe0b0',K:'#d88a28'}},
  hell:{p:['OO.......OO','OHO.....OHO','.OHOOOOOHO.','.OLLLLLLKO.','OLOOOLOOOKO','OLOROLOROKO','OLLLOOLLLKO','.OLLLLLLKO.','..OLOLOLO..','..OOOOOOO..','...........'],c:{O:'#05080a',H:'#e8d8c0',L:'#ff9a8a',K:'#c03a2a',R:'#ffd84a'}}};
function uDiffIco(k,x,y,s=1){const d=DICO[k];if(!d)return;x=Math.round(x);y=Math.round(y);
  for(let r=0;r<11;r++){const row=d.p[r];for(let c=0;c<11;c++){const ch=row.charAt(c);if(ch!=='.')uRect(d.c[ch],x+c*s,y+r*s,s,s);}}
  if(k==='hell'){const f=((PF_now()/120)|0)%2;uRect('#ff5a4a',x+(f?2:3)*s,y-(f?2:1)*s,s,s*(f?2:1));uRect('#ffb040',x+(f?8:7)*s,y-(f?1:2)*s,s,s*(f?1:2));uRect('#ffd84a',x+5*s,y+(f?0:-1)*s,s,s);}}
// 难度按钮里的图标：外加一圈深色底框，选中时（按钮底色是难度色）也看得清
function uDiffBadge(k,x,y,s){x=Math.round(x);y=Math.round(y);uRect(UC.edge,x-2,y-2,11*s+4,11*s+4);uRect('#141a20',x-1,y-1,11*s+2,11*s+2);uDiffIco(k,x,y,s);}
// 按钮小图标（9×9 单色像素）
const ICO={play:['.#.......','.##......','.###.....','.####....','.#####...','.####....','.###.....','.##......','.#.......'],
  inf:['.........','.........','.##...##.','#..#.#..#','#...#...#','#..#.#..#','.##...##.','.........','.........'],
  book:['.........','##.....##','#.##.##.#','#...#...#','#...#...#','#...#...#','#.##.##.#','##..#..##','.........'],
  medal:['.#.....#.','..#...#..','...#.#...','..#####..','.##...##.','.#..#..#.','.##...##.','..#####..','.........'],
  disk:['########.','#.#####.#','#.#####.#','#.......#','#.......#','#.#####.#','#.#...#.#','#.#####.#','#########'],
  q:['..####...','.##..##..','.....##..','....##...','...##....','...##....','.........','...##....','...##....'],
  gear:['....#....','.#.###.#.','..#####..','.##...##.','###...###','.##...##.','..#####..','.#.###.#.','....#....'],
  home:['....#....','...###...','..#####..','.#######.','#########','.##...##.','.##.#.##.','.##.#.##.','.#######.'],
  up:['....#....','...###...','..#####..','.#######.','...###...','...###...','...###...','...###...','.........'],
  back:['.........','...#.....','..##.....','.########','#########','.########','..##.....','...#.....','.........'],
  warn:['....#....','...#.#...','...#.#...','..#.#.#..','..#.#.#..','.#..#..#.','.#.....#.','#...#...#','#########'],
  retry:['...####..','..#....##','.#....###','.#.......','.#.......','.#.......','..#....#.','...####..','.........'],
  ok:['.........','........#','.......##','......##.','#....##..','##..##...','.####....','..##.....','.........'],
  x:['.........','.##...##.','..##.##..','...###...','...###...','..##.##..','.##...##.','.........','.........'],
  cal:['.#.....#.','#########','#########','#.......#','#.#.#.#.#','#.......#','#.#.#.#.#','#.......#','#########'],
  lock:['..###..','.#...#.','.#...#.','#######','###.###','###.###','#######']};
function uIco(n,x,y,col,k=1){const P0=ICO[n];if(!P0)return;x=Math.round(x);y=Math.round(y);for(let r=0;r<P0.length;r++){const row=P0[r];for(let c=0;c<row.length;c++)if(row.charAt(c)==='#')uRect(col,x+c*k,y+r*k,k,k);}}
const BTN_ICO={signFix:'retry',signGo:'ok',mResume:'play',mStart:'play',mEndless:'inf',mTut:'book',mCodex:'book',mAch:'medal',mSlots:'disk',mHelp:'q',mSet:'gear',bStart:'play',rNext:'play',rHome:'home',bSelBack:'home',bSelShop:'up',rShop:'up',pResume:'play',pSet:'gear',pSave:'disk',pSlots:'disk',pRestart:'retry',pHome:'home',askY:'ok',askN:'x',adOk:'ok',adNo:'x',esBack:'back'};
function uStarIco(x,y,col=UC.cyan){x=Math.round(x);y=Math.round(y);uRect(UC.edge,x-1,y-1,9,9);for(let r=0;r<7;r++)for(let c=0;c<7;c++)if(STAR7[r][c]==='#')uRect(r<2?'#e8ffff':col,x+c,y+r,1,1);}
function uWrap(s,size,maxW){return PF_wrapText(s,size,maxW);}
function uPara(s,x,y,maxW,col,size,lh,align='left'){const ls=uWrap(s,size,maxW);ls.forEach((l,i)=>uText(l,align==='center'?x+maxW/2:x,y+i*lh+lh/2,col,size,align));return ls.length*lh;}
function uHit(key,x,y,w,h,fn,o){GUI.hits.push(Object.assign({key,x,y,w,h,fn},o||{}));}
function uPressed(key){return GUI.press&&GUI.press.key===key&&!GUI.press.moved;}
function uBtn(key,label,x,y,w,h,fn,cls='',size=18,disabled=false){
  const pr=uPressed(key)&&!disabled,dy=pr?3:0;
  ctx.globalAlpha=disabled?.45:1;
  const base=BTNC[cls]||UC.gold,iy=y+3+dy,ih=h-6;
  uRect(UC.edge,x,y+4,w,h);uRect(UC.edge,x,y+dy,w,h);uRect(base,x+3,iy,w-6,ih);
  // 斜面：亮顶边、左亮边、暗底边；按下时去掉高光，像被压进去
  if(!pr){uRect(shade(base,.38),x+3,iy,w-6,2);uRect(shade(base,.16),x+3,iy+2,2,ih-5);}else uRect(shade(base,-.18),x+3,iy,w-6,2);
  uRect(shade(base,-.3),x+3,iy+ih-3,w-6,3);uRect(shade(base,-.12),x+w-5,iy+2,2,ih-5);
  if(w>70){const ry=Math.round(iy+ih/2-1);uRect(shade(base,-.45),x+8,ry,3,3);uRect(shade(base,.3),x+8,ry,2,2);uRect(shade(base,-.45),x+w-11,ry,3,3);uRect(shade(base,.3),x+w-11,ry,2,2);}
  const tcol=cls==='ghost'?UC.ink:'#0b0e12',ico=key==='esGo'?'diff':key==='mGtal'?'gem':BTN_ICO[key]||(key.endsWith('Back')?'back':'');
  if(ico&&w>=80){uFont(size);const tw=ctx.measureText(label).width,k=h>=34?2:1,iw=(ico==='gem'||ico==='diff'?11:9)*k,gx=Math.round(x+w/2-(tw+iw+8)/2),gy=Math.round(y+h/2+dy-iw/2+1);
    if(ico==='gem')uTalIco(gx,gy,k);else if(ico==='diff')uDiffIco(endDiff(),gx,gy,k);else{uIco(ico,gx+1,gy+1,cls==='ghost'?'rgba(0,0,0,.5)':shade(BTNC[cls]||UC.gold,.45),k);uIco(ico,gx,gy,tcol,k);}
    uText(label,gx+iw+8,y+h/2+dy+1,tcol,size,'left');}
  else uText(label,x+w/2,y+h/2+dy+1,tcol,size,'center');
  ctx.globalAlpha=1;
  if(!disabled&&fn)uHit(key,x,y,w,h+4,fn);
}
function uChip(key,label,x,y,w,h,fn,on,onCol,txtCol,size=16,disabled=false){
  ctx.globalAlpha=disabled?.35:1;
  uFrame(x,y,w,h,on?onCol:UC.dark);
  if(on){uRect(shade(onCol,.4),x+2,y+2,w-4,2);uRect(shade(onCol,-.3),x+2,y+h-4,w-4,2);uRect(UC.edge,x+w/2-3,y+h,7,2);uRect(onCol,x+w/2-2,y+h,5,1);}
  uText(label,x+w/2,y+h/2+1,on?'#0b0e12':txtCol,size,'center');
  ctx.globalAlpha=1;if(!disabled&&fn)uHit(key,x,y,w,h,fn);
}
function uStripe(x,y,w,h){ctx.save();ctx.beginPath();ctx.rect(x,y,w,h);ctx.clip();uRect(UC.edge,x,y,w,h);ctx.fillStyle=UC.gold;
  for(let i=-h;i<w+h;i+=16){ctx.beginPath();ctx.moveTo(x+i,y+h);ctx.lineTo(x+i+h,y);ctx.lineTo(x+i+h+8,y);ctx.lineTo(x+i+8,y+h);ctx.closePath();ctx.fill();}
  ctx.restore();}
function uCard(w,h,bg=UC.panel){GUI.ncw=Math.max(GUI.ncw||0,w);GUI.nch=Math.max(GUI.nch||0,h+5);const x=Math.round((W-w)/2),y=Math.round((H-h)/2);
  // 投影 → 黑边 → 带斜面的金属边框 → 内衬 → 面板（上亮下暗、拉丝纹）→ 金色护角 + 铆钉 → 顶部警示条
  uRect('rgba(0,0,0,.45)',x+5,y+9,w,h);uRect(UC.edge,x,y,w,h);
  uRect('#3a434c',x+2,y+2,w-4,h-4);uRect('#5c6670',x+2,y+2,w-4,1);uRect('#4a545e',x+2,y+3,1,h-6);uRect('#1e242a',x+2,y+h-3,w-4,1);uRect('#262c32',x+w-3,y+3,1,h-6);
  uRect(UC.edge,x+5,y+5,w-10,h-10);uRect(bg,x+6,y+6,w-12,h-12);
  const ih=h-12;uRect('rgba(255,255,255,.035)',x+6,y+6,w-12,Math.round(ih*.42));uRect('rgba(0,0,0,.14)',x+6,y+h-6-Math.round(ih*.22),w-12,Math.round(ih*.22));
  for(let yy=y+15;yy<y+h-9;yy+=7)uRect('rgba(255,255,255,.016)',x+8,yy,w-16,1);
  uRect('rgba(255,255,255,.05)',x+6,y+12,w-12,1);
  uCorners(x+8,y+12,w-16,h-20,'rgba(232,192,64,.5)',14);
  uRivet(x+14,y+18);uRivet(x+w-16,y+18);uRivet(x+14,y+h-16);uRivet(x+w-16,y+h-16);
  uStripe(x,y,w,6);uRect('#6a5418',x,y+6,w,1);
  return{x,y,w,h};}
function uTitle(s,c,y){if(!s)return;uFont(28);const tw=ctx.measureText(s).width,cx=c.x+c.w/2,L=Math.min(150,(c.w-tw)/2-60);
  // 标题两侧的金色饰线 + 菱形
  if(L>20)for(const sg of [-1,1]){const x0=cx+sg*(tw/2+18),x1=x0+sg*L,xa=Math.min(x0,x1);
    uRect(UC.edge,xa,y-1,L,4);uRect(UC.gold,xa,y-1,L,2);uRect('#7a6220',xa,y+1,L,1);
    const dx=x0-(sg>0?0:0);uRect(UC.edge,dx-4,y-4,9,9);uRect(UC.gold,dx-3,y-1,7,3);uRect(UC.gold,dx-1,y-3,3,7);uRect('#fff0b0',dx-1,y-1,1,1);
    uRect(UC.gold,x1-(sg>0?2:0),y-3,2,7);}
  uText(s,cx,y,UC.gold,28,'center',3);}
function uDim(){uRect('rgba(5,6,10,.74)',0,0,W,H);for(let k=0;k<4;k++){const a=.07,d=18*(k+1);uRect(`rgba(0,0,0,${a})`,0,0,W,d*.6);uRect(`rgba(0,0,0,${a})`,0,H-d*.6,W,d*.6);uRect(`rgba(0,0,0,${a})`,0,0,d,H);uRect(`rgba(0,0,0,${a})`,W-d,0,d,H);}
  for(let yy=0;yy<H;yy+=4)uRect('rgba(0,0,0,.05)',0,yy,W,1);uHit('dim',0,0,W,H,null);}
// 可滚动区域：fn(y0) 画内容并返回内容高度
function uScroll(x,y,w,h,fn){
  ctx.save();ctx.beginPath();ctx.rect(x,y,w,h);ctx.clip();
  const hits0=GUI.hits.length;
  const ch=fn(y-GUI.scrollY);
  ctx.restore();
  // 只保留视口内的点击区域
  for(let i=hits0;i<GUI.hits.length;i++){const hb=GUI.hits[i];const y0=Math.max(hb.y,y),y1=Math.min(hb.y+hb.h,y+h);if(y1<=y0){hb.dead=true;}else{hb.y=y0;hb.h=y1-y0;}}
  GUI.hits=GUI.hits.filter(hb=>!hb.dead);
  GUI.scrollMax=Math.max(0,ch-h);GUI.scrollY=clamp(GUI.scrollY,0,GUI.scrollMax);GUI.view={x,y,w,h};
  if(GUI.scrollMax>0){const th=Math.max(24,h*h/ch),ty=Math.round(y+(h-th)*GUI.scrollY/GUI.scrollMax);
    uRect(UC.edge,x+w-7,y,7,h);uRect('#12171c',x+w-6,y+1,5,h-2);uRect('rgba(0,0,0,.4)',x+w-6,y+1,5,2);
    uRect('#5a646e',x+w-6,ty,5,th);uRect('#8a96a0',x+w-6,ty,5,1);uRect('#3a424a',x+w-6,ty+th-1,5,1);for(let k=-1;k<=1;k++)uRect('#2a3036',x+w-5,Math.round(ty+th/2+k*3),3,1);}
}
function uMini(img,x,y,w,h,flip,maxK){ctx.save();if(flip){ctx.translate(x*2+w,0);ctx.scale(-1,1);}fitDraw(ctx,img,x+4,y+3,w-8,h-6,maxK||2);ctx.restore();}

// ---- 各界面
function drawMenuUI(){
  ctx.fillStyle='rgba(5,6,10,.3)';ctx.fillRect(W*.25,0,W*.5,H);ctx.fillStyle='rgba(5,6,10,.15)';ctx.fillRect(W*.12,0,W*.13,H);ctx.fillRect(W*.75,0,W*.13,H);
  const pr=hasProg(),cw=560,ch=pr?470:420,c=uCard(cw,ch,'rgba(26,32,38,.9)');let y=c.y+60;
  PF_letterSpacing(ctx,6);uText('终焉壁垒',c.x+c.w/2+8,y,UC.edge,66,'center');uText('终焉壁垒',c.x+c.w/2+4,y-4,UC.rust,66,'center');uText('终焉壁垒',c.x+c.w/2,y-8,UC.gold,66,'center');
  PF_letterSpacing(ctx,22);uText('亡潮',c.x+c.w/2+11,y+52,UC.leaf,26,'center',2);PF_letterSpacing(ctx,0);
  uRule(c.x+c.w/2,y+70,150);
  {// 右上角：每日签到（可签到时红点跳动）
    const av=signAvail(),bw2=58,bh2=56,sx=c.x+c.w-bw2-18,sy=c.y+20,pr2=GUI.press&&GUI.press.key==='mSign'?2:0,bob=av?Math.round(Math.sin(PF_now()/180)*1.5):0;
    uRect(UC.edge,sx,sy+3,bw2,bh2);uRect(UC.edge,sx,sy+pr2,bw2,bh2);uRect('#2a323a',sx+2,sy+2+pr2,bw2-4,bh2-4);uRect('#4a545e',sx+2,sy+2+pr2,bw2-4,1);uRect('#161b20',sx+2,sy+bh2-4+pr2,bw2-4,2);
    uIco('cal',sx+bw2/2-8,sy+8+pr2+bob,UC.edge,2);uIco('cal',sx+bw2/2-9,sy+7+pr2+bob,av?UC.gold:'#8a96a0',2);uRect(av?'#c0302a':'#5a646e',sx+bw2/2-7,sy+9+pr2+bob,14,2);
    uText('签到',sx+bw2/2,sy+bh2-11+pr2,av?UC.gold:UC.muted,13,'center');
    if(av){const r=3+Math.round((Math.sin(PF_now()/150)+1));uRect(UC.edge,sx+bw2-9-r,sy-3-r,2*r+4,2*r+4);uRect('#ff3a3a',sx+bw2-7-r,sy-1-r,2*r,2*r);uRect('#ffa0a0',sx+bw2-7-r,sy-1-r,2,2);}
    uHit('mSign',sx,sy,bw2,bh2+3,()=>{show('sign');if(signMissed())adPreload();});}// 有漏签可补时提前预加载广告，点补签时少等
  y+=86;uText('2049 年，灰烬瘟疫烧光了文明。尸潮夜夜冲击荒原上的第七避难所。',c.x+c.w/2,y,UC.muted,14,'center');
  y+=22;const bx=c.x+(c.w-440)/2,bw=215;
  if(pr){const bt=SAVE.battle;uBtn('mResume',bt?`继续战斗 · 第 ${bt.L} 夜`:`继续征程 · 最远第 ${SAVE.maxL} 夜`,bx,y,440,44,()=>{if(SAVE.battle)resumeBattle();else{pickL=SAVE.maxL;show('select');}},'',22);y+=50;}
  uBtn('mStart','开始游戏',bx,y,440,44,()=>{const go=()=>{newGame();show('select');};if(hasProg())ask('开始新游戏','开始新游戏会把一切重置：营房、炮塔、芯片、避难所升级、已解锁的夜晚和未完成的战斗都会清空（成就、图鉴、天赋和存档槽里的存档保留）。','重新开始',go);else go();},'',22);y+=50;
  uBtn('mEndless','无尽模式',bx,y,215,44,()=>show('endsel'),'cy',20);uBtn('mTut',SAVE.tutDone?'新手教学':'新手教学（推荐）',bx+225,y,215,44,startTutorial,'cy',20);y+=50;
  const grid=[['mGtal',`天赋${SAVE.tp?'（'+SAVE.tp+' 点）':''}`,'alt',()=>{backTo='menu';show('gtal');}],['mCodex','图鉴','cy',()=>show('codex')],['mAch',achUnclaimed().length?`成就（${achUnclaimed().length} 个待领取）`:'成就',achUnclaimed().length?'alt':'cy',()=>show('ach')],['mSlots','存档','ghost',()=>{slotsFrom='menu';slotsThenHome=false;slotsPick=false;show('slots');}],
    ['mHelp','玩法说明','ghost',()=>show('help')],['mSet','设置','ghost',()=>{setFrom='menu';show('settings');}]];
  grid.forEach(([k,l,cl,fn],i)=>uBtn(k,l,bx+(i%2)*(bw+10),y+Math.floor(i/2)*42,bw,36,fn,cl,17));
  y+=134;const done=ACH.filter(achOk).length;
  {// 底部信息牌：凹槽底 + 图标
    const s1=`${SAVE.seeds} 枚　·　`,s2=`天赋点 ${SAVE.tp||0}　·　成就 ${done}/${ACH.length}　·　最远第 ${SAVE.maxL} 夜`;uFont(14);const w1=ctx.measureText(s1).width,w2=ctx.measureText(s2).width,tw=w1+w2+42,px=Math.round(c.x+c.w/2-tw/2);
    uRect(UC.edge,px-10,y-12,tw+20,24);uRect('#10151a',px-9,y-11,tw+18,22);uRect('rgba(0,0,0,.4)',px-9,y-11,tw+18,2);uRect('rgba(255,255,255,.05)',px-9,y+10,tw+18,1);
    uChipIco(px,y-5);uText(s1,px+16,y,UC.muted,14);uTalIco(px+18+w1,y-6);uText(s2,px+34+w1,y,UC.muted,14);}
}
function drawSignUI(){
  uDim();const c=uCard(760,372);let y=c.y+36;uTitle('每日签到',c,y);y+=32;
  uText('连续签到：第 1 天 1 点天赋点，之后每天多 1 点，第 7 天 7 点，7 天一轮。断签就从第 1 天重新开始。',c.x+c.w/2,y,UC.muted,14,'center');y+=20;
  const av=signAvail(),mis=signMissed(),stk=mis?(SAVE.sign.c||0):signStreak();let cp=stk%7;if(!av&&cp===0&&stk>0)cp=7;const misN=mis?Math.max(0,Math.min(mis,6-cp)):0;
  uText(mis?`漏签了 ${mis} 天：看广告可以逐天补签接上连续；直接签到会从第 1 天重新开始`:signBroken()?'上次断签了，这一轮从第 1 天重新开始':`已连续签到 ${stk} 天　·　累计签到 ${SAVE.sign.n} 天`,c.x+c.w/2,c.y+c.h-24,mis?'#ffb040':signBroken()?'#ff8a7a':UC.muted,13,'center');const today=av?cp+misN:cp-1;
  const dw=92,dh=146,gap=8,x0=Math.round(c.x+c.w/2-(dw*7+gap*6)/2),t=PF_now()/1000;
  for(let i=0;i<7;i++){const x=x0+i*(dw+gap),yy=y,got=i<cp,miss=!got&&i<cp+misN,isT=i===today,big=i===6,acc=got?UC.leaf:miss?'#ff5a4a':isT?UC.gold:big?'#ff9a3a':UC.dim;
    if(isT&&av){const a=.45+.35*Math.sin(t*4);uRect(UC.gold,x-3,yy-3,dw+6,dh+6);uRect(`rgba(5,8,10,${(1-a).toFixed(2)})`,x-3,yy-3,dw+6,dh+6);}
    uCell(x,yy,dw,dh,acc,false);
    if(big){uRect('rgba(255,154,58,.08)',x+5,yy+2,dw-7,dh-4);for(let k=0;k<5;k++)uRect('rgba(255,216,74,.35)',x+12+k*16,yy+dh-12,8,2);}
    uText(`第 ${i+1} 天`,x+dw/2+2,yy+18,got?UC.leaf:isT?UC.gold:UC.ink,15,'center');
    const k=big?4:3,iw=11*k;uTalIco(Math.round(x+dw/2+2-iw/2),yy+(big?36:42),k);
    uText(`+${i+1}`,x+dw/2+2,yy+dh-28,got?UC.muted:UC.cyan,big?22:20,'center',2);
    if(got){ctx.globalAlpha=.55;uRect('#05080a',x+2,yy+2,dw-4,dh-4);ctx.globalAlpha=1;
      // 绿色“已领”印章
      const sx=x+dw/2-18,sy=yy+56;uRect(UC.edge,sx-2,sy-2,40,36);uRect('#2a6a1a',sx,sy,36,32);uRect(UC.leaf,sx+2,sy+2,32,28);uRect('#2a6a1a',sx+4,sy+4,28,24);uIco('ok',sx+5,sy+5,UC.leaf,2);uText('已领',x+dw/2+2,yy+dh-28,UC.leaf,15,'center');}
    if(miss){// 漏签：红色叉章，可看广告补
      ctx.globalAlpha=.6;uRect('#05080a',x+2,yy+2,dw-4,dh-4);ctx.globalAlpha=1;uRect('rgba(255,90,74,.08)',x+5,yy+2,dw-7,dh-4);
      const sx=x+dw/2-18,sy=yy+56;uRect(UC.edge,sx-2,sy-2,40,36);uRect('#7a1e18',sx,sy,36,32);uRect('#ff5a4a',sx+2,sy+2,32,28);uRect('#7a1e18',sx+4,sy+4,28,24);uIco('x',sx+5,sy+5,'#ff8a7a',2);
      uText('漏签',x+dw/2+2,yy+dh-28,'#ff8a7a',15,'center');if(i===cp)uText('可补签',x+dw/2+2,yy+dh+12,'#ffb040',13,'center');}
    if(isT&&av)uText('今天',x+dw/2+2,yy+dh+12,UC.gold,13,'center');}
  y+=dh+34;
  if(mis){const bw=226,x1=c.x+c.w/2-bw*1.5-10;
    uBtn('signFix',`看广告补签 · +${(SAVE.sign.c||0)%7+1} 点`,x1,y,bw,44,()=>doSignFix(),'cy',17);
    uBtn('signGo',`直接签到 · +1 点`,x1+bw+10,y,bw,44,()=>ask('放弃补签','直接签到会中断连续签到，从第 1 天重新开始（只领 1 点）。确定不补签吗？','直接签到',()=>doSign()),'alt',17);
    uBtn('signBack','返回',x1+(bw+10)*2,y,bw,44,()=>show('menu'),'ghost',17);}
  else{const bw=260;
  uBtn('signGo',av?`签到 · 领取 ${signRew()} 天赋点`:'今日已签到 · 明天再来',c.x+c.w/2-bw-6,y,bw,44,()=>doSign(),av?'alt':'ghost',18,!av);
  uBtn('signBack','返回',c.x+c.w/2+6,y,bw,44,()=>show('menu'),'ghost',18);}}
function drawSelectUI(){
  uDim();if(!DIFF[SAVE.diff])SAVE.diff='normal';const ML=maxLv(SAVE.diff);pickL=clamp(pickL,1,Math.min(SAVE.maxL,ML));
  const c=uCard(860,512);let y=c.y+34;uTitle('出征准备',c,y);y+=34;
  uPara('选择要守的夜晚。守住一夜，营房和炮塔原样保留到下一夜；重打前几夜也能攒芯片。',c.x+40,y-10,c.w-80,UC.muted,14,20,'center');y+=26;
  // 难度
  const dw=78,dg=6,dx0=c.x+c.w/2-(dw*4+dg*3)/2+24;uText('难度：',dx0-8,y+16,UC.muted,14,'right');
  DK.forEach((k,i)=>{const d=DIFF[k],on=k===SAVE.diff,x=dx0+i*(dw+dg);uRect(d.col,x,y,dw,32);uRect(on?d.col:UC.dark,x+2,y+2,dw-4,28);if(on){uRect(shade(d.col,.4),x+2,y+2,dw-4,2);uRect(shade(d.col,-.3),x+2,y+28,dw-4,2);}else uRect('rgba(255,255,255,.05)',x+2,y+2,dw-4,1);
    uDiffBadge(k,x+7,y+5,2);uText(d.name,x+dw/2+13,y+17,on?'#0b0e12':d.col,15,'center');
    uHit('d'+k,x,y,dw,32,()=>{SAVE.diff=k;persist();});});
  y+=40;
  const lg=ML>12?4:6,lw=Math.min(40,Math.floor((c.w-60)/ML)-lg),lx0=c.x+c.w/2-(lw*ML+lg*(ML-1))/2;
  for(let i0=1;i0<=ML;i0++){const i=i0;const x=lx0+(i-1)*(lw+lg);uChip('lv'+i,i>SAVE.maxL?'':`${i}`,x,y,lw,34,()=>{pickL=i;},i===pickL,UC.cyan,UC.ink,16,i>SAVE.maxL);if(i>SAVE.maxL){uIco('lock',x+lw/2-6,y+11,UC.edge,2);uIco('lock',x+lw/2-7,y+10,'#6a747e',2);uRect('#9aa4ae',x+lw/2-3,y+11,2,1);}}
  y+=44;
  const L=pickL,dd=DIFF[SAVE.diff],total=waveTotal(L,dd),kinds=['rat'];if(L>=2)kinds.push('runner','crawler');if(L>=3)kinds.push('beetle');if(L>=4)kinds.push('crow');if(L>=5)kinds.push('spitter');if(L>=3)kinds.push('miner');if(L>=4)kinds.push('hazmat');if(L>=6)kinds.push('toxic');if(L>=7)kinds.push('brute');for(const t of bossOf(L,SAVE.diff))if(!kinds.includes(t))kinds.push(t);
  const bw=640,bh=196,bxx=c.x+(c.w-bw)/2;uFrame(bxx,y,bw,bh,UC.dark);
  uFont(17);const p1=`第 ${L} 夜 · `,p3=` · 预计尸潮约 ${total} 只`,w1=ctx.measureText(p1).width,w2=ctx.measureText(dd.name).width,w3=ctx.measureText(p3).width,sx=bxx+bw/2-(w1+w2+w3)/2;
  uText(p1,sx-8,y+18,UC.gold,17);uDiffIco(SAVE.diff,sx+w1-6,y+12);uText(dd.name,sx+w1+8,y+18,dd.col,17);uText(p3,sx+w1+w2+8,y+18,UC.gold,17);
  uText(dd.desc,bxx+bw/2,y+40,UC.muted,13,'center');
  const n=kinds.length,cg=n>9?5:8,cw=Math.min(66,Math.floor((640-20)/n)-cg),cx0=bxx+bw/2-(cw*n+cg*(n-1))/2;
  kinds.forEach((t,i)=>{const x=cx0+i*(cw+cg);uFrame(x,y+54,cw,54,'#262d34');uBackdrop(x+2,y+56,cw-4,50,i+3);let img=trimC(SPR[t].idle[0].c);if(!SAVE.seen[t])img=darkOf(img);uMini(img,x+1,y+55,cw-2,52,true,t==='king'||t==='ogre'?1:2);
    uText(SAVE.seen[t]?ENEMY[t].name:'？？？',x+cw/2,y+118,UC.muted,12,'center');});
  uPara(isBossL(L,SAVE.diff)?bossLine(L,SAVE.diff):BANTER[clamp(L,1,BANTER.length)-1],bxx+16,y+132,bw-32,UC.muted,14,20,'center');
  if(isBossL(L,SAVE.diff))uText(`警告：${bossNames(L,SAVE.diff)}将在今夜出现！`,bxx+bw/2,y+176,'#ff5a4a',14,'center');
  y+=bh+12;
  const b1=190,b2=150,b3=150,gap=10,tx=c.x+c.w/2-(b1+b2+b3+gap*2)/2;
  uBtn('bStart',`出发 · 第 ${pickL} 夜`,tx,y,b1,40,()=>startLevel(pickL));
  uBtn('bSelShop','避难所升级',tx+b1+gap,y,b2,40,()=>{backTo='select';show('shop');},'alt');
  uBtn('bSelBack','返回主菜单',tx+b1+b2+gap*2,y,b3,40,()=>show('menu'),'ghost');
  const n2=campCount(),nt=campTur();uText(`芯片：${SAVE.seeds} 枚`+(n2||nt?`　·　已保留营房 ${n2} 座、炮塔 ${nt} 座`:''),c.x+c.w/2,y+58,UC.muted,14,'center');
}
const CATS=[['build','建筑'],['troop','兵员'],['def','防御'],['logi','后勤'],['skill','技能']],CATC={build:'#46e0e8',troop:'#46e0e8',def:'#46e0e8',logi:'#46e0e8',skill:'#46e0e8'};// 各分类统一用兵员栏的青蓝色
let shopCat='build';
const canBuy=t=>{const r=T(t.id);return r<t.max&&(!t.req||T(t.req)>0)&&SAVE.seeds>=t.cost*(r+1);};
function drawGtalUI(){
  uDim();const c=uCard(980,520);let y=c.y+34;uTitle('天赋',c,y);y+=30;
  {uFont(14);const t0=`天赋点：${SAVE.tp||0}　·　首次通关（简单 ${TP_REW.easy} · 普通 ${TP_REW.normal} · 困难 ${TP_REW.hard} · 噩梦 ${TP_REW.hell}，重复通关减半），无尽每 ${END_TP} 波 1 点，成就也能领取`;uTalIco(c.x+c.w/2-ctx.measureText(t0).width/2-16,y-6);}uText(`天赋点：${SAVE.tp||0}　·　首次通关（简单 ${TP_REW.easy} · 普通 ${TP_REW.normal} · 困难 ${TP_REW.hard} · 噩梦 ${TP_REW.hell}，重复通关减半），无尽每 ${END_TP} 波 1 点，成就也能领取`,c.x+c.w/2,y,UC.muted,14,'center');y+=24;
  const cols=4,gap=8,vx=c.x+22,vw=c.w-44,gw=(vw-gap*(cols-1))/cols,gh=84;
  GTAL.forEach((t,i)=>{const x=vx+(i%cols)*(gw+gap),yy=y+Math.floor(i/cols)*(gh+gap),r=GT(t.id),max=r>=t.max,cost=gtCost(r),can=!max&&(SAVE.tp||0)>=cost;
    ctx.globalAlpha=can||max?1:.6;uCell(x,yy,gw,gh,max?UC.leaf:can?UC.cyan:UC.dim,can);
    uText(t.name,x+12,yy+16,UC.cyan,16);uText(t.desc,x+12,yy+38,UC.muted,12);
    uBar(x+12,yy+50,gw-26,8,r/t.max,max?UC.leaf:UC.cyan,t.max);
    if(max)uText('已满级',x+12,yy+70,UC.leaf,13);else{uText(`${r}/${t.max}　升级需`,x+12,yy+70,UC.ink,13);uFont(13);const tw=ctx.measureText(`${r}/${t.max}　升级需`).width;uTalIco(x+16+tw,yy+64);uText(`${cost}`,x+31+tw,yy+70,can?UC.cyan:UC.muted,13);}ctx.globalAlpha=1;
    uHit('gt'+t.id,x,yy,gw,gh,()=>{if(!can)return;SAVE.tp=(SAVE.tp||0)-cost;if(!SAVE.gtal)SAVE.gtal={};SAVE.gtal[t.id]=r+1;persist();sfx('upgrade');});});
  uBtn('bGtBack','返回',c.x+c.w/2-60,c.y+c.h-54,120,40,()=>show(backTo));
}
function drawShopUI(){
  uDim();const c=uCard(980,520);let y=c.y+34;uTitle('避难所升级',c,y);y+=30;
  {const s1=`芯片：${SAVE.seeds} 枚。消灭敌人、过关都能拿芯片。`;uFont(14);const tw=ctx.measureText(s1).width;uChipIco(c.x+c.w/2-tw/2-18,y-5);uText(s1,c.x+c.w/2,y,UC.muted,14,'center');}y+=18;
  uFont(16);const tws=CATS.map(([id,nm])=>ctx.measureText(nm).width+30),tot=tws.reduce((a,b)=>a+b,0)+6*(CATS.length-1);let tx=c.x+c.w/2-tot/2;
  CATS.forEach(([id,nm],i)=>{const on=id===shopCat;uChip('t'+id,nm,tx,y,tws[i],30,()=>{shopCat=id;GUI.scrollY=0;},on,CATC[id],UC.muted);if(!on)uRect(CATC[id],tx+3,y+26,tws[i]-6,1);
    if(TAL.some(t=>t.cat===id&&canBuy(t))){uRect(UC.edge,tx+tws[i]-11,y+3,8,8);uRect(UC.leaf,tx+tws[i]-10,y+4,6,6);}tx+=tws[i]+6;});
  y+=40;
  const vx=c.x+22,vw=c.w-44,vh=c.y+c.h-y-64;
  uScroll(vx,y,vw,vh,y0=>{const list=TAL.filter(t=>t.cat===shopCat),cols=4,gw=(vw-8-8*(cols-1))/cols;let rowH=[],hs=[];
    list.forEach((t,i)=>{const lines=uWrap(t.desc,13,gw-16).length;hs.push(52+lines*17);});
    for(let r=0;r*cols<list.length;r++)rowH.push(Math.max(...hs.slice(r*cols,r*cols+cols)));
    let yy=y0;
    list.forEach((t,i)=>{const col=i%cols,row=Math.floor(i/cols);if(col===0&&row>0)yy+=rowH[row-1]+8;
      const x=vx+col*(gw+8),hh=rowH[row],r=T(t.id),max=r>=t.max,cost=t.cost*(r+1),reqOk=!t.req||T(t.req)>0,can=!max&&reqOk&&SAVE.seeds>=cost;
      ctx.globalAlpha=can||max?1:.55;uCell(x,yy,gw,hh,CATC[t.cat]||UC.cyan,can);
      uText(t.name,x+12,yy+16,UC.cyan,16);const lh=uPara(t.desc,x+12,yy+28,gw-18,UC.muted,13,17);
      if(max||!reqOk)uText(max?'已满级':`需先解锁${(TAL.find(q=>q.id===t.req)||{name:''}).name.replace('解锁','')}`,x+12,yy+40+lh,max?UC.leaf:UC.ink,13);
      else{uChipIco(x+12,yy+35+lh);uText(`${cost}`,x+27,yy+40+lh,can?UC.cyan:UC.muted,13);if(t.max>1)uBar(x+gw-14-Math.min(90,t.max*9),yy+36+lh,Math.min(90,t.max*9),8,r/t.max,CATC[t.cat]||UC.gold,t.max);else uText(`${r}/${t.max}`,x+gw-14,yy+40+lh,UC.ink,13,'right');}ctx.globalAlpha=1;
      uHit('tal'+t.id,x,yy,gw,hh,()=>{if(!can)return;SAVE.seeds-=cost;SAVE.tal[t.id]=r+1;persist();checkAch();sfx('upgrade');},{scroll:true});});
    return list.length?(yy-y0)+rowH[rowH.length-1]:0;});
  {const av=chipAdAvail(),bw=300,gap=12,x0=c.x+c.w/2-(bw+gap+120)/2,by=c.y+c.h-54;
    uBtn('shopAd',av?`看广告 · 领 ${chipAdAmt()} 枚芯片`:'本关已领取，打完下一关再来',x0,by,bw,40,chipAdReward,'cy',av?17:15,!av);
    uBtn('bShopBack','返回',x0+bw+gap,by,120,40,()=>show(backTo));}
}
function drawEndSelUI(){
  uDim();const c=uCard(660,380);let y=c.y+34;uTitle('无尽模式',c,y);y+=30;
  uText('从空营地开始，一波接一波守下去，没有终点。',c.x+c.w/2,y,UC.muted,14,'center');y+=24;
  const ed=endDiff(),dw=110,dg=10,dx0=c.x+c.w/2-(dw*4+dg*3)/2;
  DK.forEach((k,i)=>{const d=DIFF[k],on=k===ed,x=dx0+i*(dw+dg);uRect(d.col,x,y,dw,40);uRect(on?d.col:UC.dark,x+2,y+2,dw-4,36);if(on){uRect(shade(d.col,.4),x+2,y+2,dw-4,2);uRect(shade(d.col,-.3),x+2,y+36,dw-4,2);}else uRect('rgba(255,255,255,.05)',x+2,y+2,dw-4,1);
    uDiffBadge(k,x+9,y+9,2);uText(d.name,x+dw/2+15,y+15,on?'#0b0e12':d.col,16,'center');
    uText(`最高 ${endBest(k)} 波`,x+dw/2+15,y+31,on?'#0b0e12':UC.muted,11,'center');uHit('ed'+k,x,y,dw,40,()=>{SAVE.endDiff=k;persist();});});
  y+=52;const d=DIFF[ed];uCell(c.x+40,y,c.w-80,150,d.col,false);uDiffBadge(ed,c.x+52,y+12,3);uDiffBadge(ed,c.x+c.w-52-33,y+12,3);
  uPara(d.desc.split('。').slice(1).join('。'),c.x+100,y+12,c.w-200,UC.ink,14,20,'center');
  uPara('每 5 波出现 Boss，越往后越多；每撑过 3 波挑选一项本局增益。避难所升级和天赋生效，战役的营房、炮塔和增益不带入。失守后按撑过的波数结算芯片，每 15 波另得 1 个天赋点。',c.x+56,y+62,c.w-112,UC.muted,13,19,'center');
  y+=166;const b1=200,b2=140,gap=12,tx=c.x+c.w/2-(b1+b2+gap)/2;
  const eb=SAVE.ebattle;
  if(eb){const bw=196,g2=10,x0=c.x+c.w/2-(bw*2+b2+g2*2)/2;
    uBtn('esResume',`继续 · 第 ${eb.wave} 波（${(DIFF[eb.diff]||d).name}）`,x0,y,bw,40,resumeEndless,'',16);
    uBtn('esGo',`新开一局 · ${d.name}`,x0+bw+g2,y,bw,40,()=>ask('新开一局','新开一局会丢弃保存的无尽进度（第 '+eb.wave+' 波，不结算）。确定吗？','新开一局',startEndless),'alt',16);
    uBtn('esBack','返回',x0+(bw+g2)*2,y,b2,40,()=>show('menu'),'ghost');}
  else{uBtn('esGo',`开始 · ${d.name}`,tx,y,b1,40,startEndless);uBtn('esBack','返回',tx+b1+gap,y,b2,40,()=>show('menu'),'ghost');}
}
function drawResultUI(){
  uDim();const R=resultInfo||{title:'',text:'',next:1,nextLabel:'再战一次'};const nl=uWrap(R.text,16,540).length;const c=uCard(620,170+nl*24);let y=c.y+40;
  if(R.title){// 横幅：守住是金色，失守是暗红，两端带燕尾
    const win=!!(G&&G.won),bc=win?'#8a6a18':'#7a1e18',bh2=win?'#c8a040':'#b03a2a',bd=win?'#4a3808':'#3a0c08';uFont(28);const tw=ctx.measureText(R.title).width,bw2=Math.round(tw+90),bx2=Math.round(c.x+c.w/2-bw2/2),by2=y-18;
    for(const sg of [-1,1]){const tx2=sg<0?bx2-26:bx2+bw2-6;uRect(UC.edge,tx2,by2+6,32,30);uRect(bd,tx2+2,by2+8,28,26);uRect(bc,tx2+2,by2+8,28,2);
      for(let k=0;k<30;k++){const d=Math.round(11-Math.abs(k-14.5)*11/15);if(d>0)uRect(UC.panel,sg<0?tx2:tx2+32-d,by2+6+k,d,1);if(d>=0)uRect(UC.edge,sg<0?tx2+d:tx2+31-d,by2+6+k,1,1);}}
    uRect(UC.edge,bx2,by2,bw2,36);uRect(bc,bx2+2,by2+2,bw2-4,32);uRect(bh2,bx2+2,by2+2,bw2-4,2);uRect(bd,bx2+2,by2+31,bw2-4,3);
    for(const ex of [bx2+10,bx2+bw2-14]){uRect(UC.edge,ex,by2+14,5,5);uRect(bh2,ex+1,by2+15,3,3);}
    uText(R.title,c.x+c.w/2,y,win?UC.gold:'#ffb0a0',28,'center',3);}
  y+=34;
  const lh=uPara(R.text,c.x+40,y,c.w-80,UC.ink,16,24,'center');y+=lh+20;
  if(R.tut){const b1=170,b3=120,gap=10,tx=c.x+c.w/2-(b1+b3+gap)/2;
    uBtn('rNext',G&&G.won?'开始游戏':'重新教学',tx,y,b1,40,()=>{if(G&&G.won){G=null;state='menu';pickL=SAVE.maxL;show('select');}else startTutorial();});uBtn('rHome','主菜单',tx+b1+gap,y,b3,40,goMenu,'ghost');return;}
  if(R.endless){const b1=170,b3=120,gap=10,tx=c.x+c.w/2-(b1+b3+gap)/2;
    uBtn('rNext','再来一局',tx,y,b1,40,startEndless);uBtn('rHome','主菜单',tx+b1+gap,y,b3,40,goMenu,'ghost');return;}
  if(R.final){const b1=170,b3=120,gap=10,tx=c.x+c.w/2-(b1+b3+gap)/2;
    uBtn('rNext','重新开始',tx,y,b1,40,restartRun);uBtn('rHome','主菜单',tx+b1+gap,y,b3,40,goMenu,'ghost');return;}
  const b1=170,b2=150,b3=120,gap=10,tx=c.x+c.w/2-(b1+b2+b3+gap*2)/2;
  uBtn('rNext',R.nextLabel,tx,y,b1,40,()=>startLevel(R.next));
  uBtn('rShop','避难所升级',tx+b1+gap,y,b2,40,()=>{backTo='result';show('shop');},'alt');
  uBtn('rHome','主菜单',tx+b1+b2+gap*2,y,b3,40,goMenu,'ghost');
}
// ---- 图鉴
const ELIST=['rat','runner','crawler','miner','hazmat','beetle','crow','spitter','toxic','brute','king','ogre'];
const CTABS=[['unit','我方'],['enemy','敌方'],['tur','炮塔'],['hut','营房']];
let codexTab='unit';
const darkCache=new Map(),trimCache=new Map();
const trimC=c=>{if(!trimCache.has(c))trimCache.set(c,trim(c));return trimCache.get(c);};
const darkOf=c=>{if(!darkCache.has(c))darkCache.set(c,tint(c,'#05080a'));return darkCache.get(c);};
const spdTag=v=>v>=45?'极快':v>=28?'快':v>=17?'中等':v>=10?'慢':'极慢';
// 开发阶段：图鉴全部显示（正式发布前改为 false，恢复按解锁/遭遇收录）
const DEV_CODEX_ALL=false;
// 我方角色按等级记录是否在战场上出现过（u_<兵种><等级>）
const uSeen=(t,l)=>!!SAVE.seen['u_'+t+l],uSeenAny=t=>uSeen(t,1)||uSeen(t,2)||uSeen(t,3);
// 老存档迁移：图鉴改为「出现过才收录」之前已经玩过的玩家，把已解锁兵种视为见过
function migSeen(){if(SAVE.seenV)return;SAVE.seenV=1;if(st('kills')>0)for(const t of TYPES)if(unlocked(t))for(let l=1;l<=3;l++)SAVE.seen['u_'+t+l]=1;persist();}
function codexEntries(){
  if(codexTab==='unit')return TYPES.map(t=>{const u=UNIT[t],ok=DEV_CODEX_ALL||uSeenAny(t),S1=SPR[t+'1'];const seq=[],lvs=[];for(let l=1;l<=3;l++){if(!DEV_CODEX_ALL&&ok&&!uSeen(t,l))continue;lvs.push(l);const SP=SPR[t+l];for(const f of SP.idle)seq.push(f.c);for(const f of SP.walk)seq.push(f.c);for(const f of SP.walk)seq.push(f.c);for(const f of SP.atk)seq.push(f.c);}
    const st3=a=>TM.map(m=>+(a*m).toFixed(1)).join('/');return{name:ok?u.cn:'？？？',
    desc:ok?u.desc:'尚未在战场上出现。',stats:ok?`1/2/3 级 生命 ${st3(u.hp)} · 攻击 ${st3(u.dmg)} · 移速 ${spdTag(u.spd)}${u.ranged?' · 远程':''}`:'',lock:!ok,
    seq,lvs,ax:S1.ax,ay:S1.ay,k:t==='cow'?.9:1.3,tl:16};});
  if(codexTab==='enemy')return ELIST.map(t=>{const e=ENEMY[t],SP=SPR[t],ok=DEV_CODEX_ALL||!!SAVE.seen[t];const seq=[];for(const a of [SP.idle,SP.idle,SP.walk,SP.walk,SP.atk])for(const f of a)seq.push(f.c);return{name:ok?e.name:'？？？',
    desc:ok?e.desc:'尚未遭遇。',stats:ok?`生命 ${e.hp} · 攻击 ${e.dmg} · 移速 ${spdTag(e.spd)}${e.fly?' · 飞行':''}`:'',lock:!ok,flip:true,
    seq,ax:SP.ax,ay:SP.ay,k:t==='king'||t==='ogre'?.45:t==='beetle'||t==='brute'||t==='toxic'?1.05:1.3,fy:t==='crow'?-10:0};});
  if(codexTab==='tur')return TKS.map(k=>({name:TT[k].name,desc:TT[k].desc,stats:`造价 ${TT[k].cost} 起 · 射程 ${TT[k].range}`,seq:[0,0,0,0,0,0,1,1,1,1,1,1,2,2,2,2,2,2].map(l=>TCOMP[k][l]),fit:true,tur:true}));
  return TYPES.map(t=>({name:UNIT[t].name,desc:'1 级 → 2 级 → 3 级，外观随等级变化。',stats:`造价 ${UNIT[t].cost} 起 · 每 ${UNIT[t].every} 秒出兵`,seq:[0,0,0,0,0,0,1,1,1,1,1,1,2,2,2,2,2,2].map(l=>HUT[t][l][0]),ax:40,ay:84,k:1,hut:true}));
}
function drawCodexCard(e,x,y,w){
  const fi=GUI.codexFi;uCell(x,y,w,0+e._h,e.lock?UC.dim:{unit:UC.cyan,enemy:'#ff5a4a',tur:'#ffb040',hut:UC.gold}[codexTab]||UC.gold,false);
  const cx=x+(w-136)/2,cy=y+6;uFrame(cx-2,cy-2,140,104,'#262d34');
  ctx.save();ctx.beginPath();ctx.rect(cx,cy,136,100);ctx.clip();
  uBackdrop(cx,cy,136,100,(e.k||1)*7+(e.ax||3));uRect('rgba(0,0,0,.35)',cx+48,cy+84,40,3);
  let img=e.seq[fi%e.seq.length];
  if(e.lock){uText('？',cx+68,cy+44,'#3a444e',56,'center');}else{
  const ek=e.k||1,eax=e.ax||0,eay=e.ay||0,rr=img.r||1,iw=img.width*ek/rr,ih=img.height*ek/rr,X=cx+68-eax*ek,Y=cy+86+(e.fy||0)-eay*ek;
  if(e.fit)fitDraw(ctx,img,cx+14,cy+8,108,78,2);
  else if(e.flip){ctx.save();ctx.translate(cx+68,0);ctx.scale(-1,1);ctx.drawImage(img,-eax*ek,Y,iw,ih);ctx.restore();}else ctx.drawImage(img,X,Y,iw,ih);
  }
  if(!e.lock&&(e.tur||e.hut||e.tl)){const li=Math.floor((fi%e.seq.length)/(e.tl||6)),lv=e.lvs?e.lvs[li]||e.lvs[0]:li+1;uRect('#05080a',cx+4,cy+4,40,19);uText(`${lv} 级`,cx+8,cy+14,UC.gold,16);}
  ctx.restore();
  let yy=cy+114;uText(e.name,x+10,yy,e.lock?UC.dim:UC.cyan,20);yy+=15;
  yy+=uPara(e.desc,x+10,yy,w-28,UC.muted,15,21);
  if(e.stats)uPara(e.stats,x+10,yy+3,w-28,e.lock?UC.dim:UC.gold,15,21);
}
function drawCodexUI(){
  migSeen();
  uDim();const c=uCard(1136,524);let y=c.y+34;uTitle('图鉴',c,y);y+=30;
  const seen=ELIST.filter(t=>DEV_CODEX_ALL||SAVE.seen[t]).length,un=TYPES.filter(t=>DEV_CODEX_ALL||uSeenAny(t)).length;
  uText(`已收录：我方 ${un}/4 · 敌方 ${seen}/${ELIST.length} · 炮塔 4/4 · 营房 4/4`,c.x+c.w/2,y,UC.muted,16,'center');y+=18;
  uFont(18);const tws=CTABS.map(([id,nm])=>ctx.measureText(nm).width+34),tot=tws.reduce((a,b)=>a+b,0)+6*(CTABS.length-1);let tx=c.x+c.w/2-tot/2;
  CTABS.forEach(([id,nm],i)=>{uChip('c'+id,nm,tx,y,tws[i],30,()=>{codexTab=id;GUI.scrollY=0;GUI.codexFi=0;},id===codexTab,UC.gold,UC.muted,18);tx+=tws[i]+6;});
  y+=40;const vx=c.x+22,vw=c.w-44,vh=c.y+c.h-y-64;
  uScroll(vx,y,vw,vh,y0=>{const list=codexEntries(),cols=4,gw=(vw-8-8*(cols-1))/cols;
    for(const e of list){const d=uWrap(e.desc,15,gw-28).length,s2=e.stats?uWrap(e.stats,15,gw-28).length:0;e._h=132+(d+s2)*21+8;}
    let yy=y0,rowH=0;
    list.forEach((e,i)=>{const col=i%cols;if(col===0&&i>0){yy+=rowH+8;rowH=0;}
      let rh=0;for(let j=i-col;j<Math.min(list.length,i-col+cols);j++)rh=Math.max(rh,list[j]._h);e._h=rh;rowH=rh;
      drawCodexCard(e,vx+col*(gw+8),yy,gw);});
    return (yy-y0)+rowH;});
  uBtn('bCodexBack','返回',c.x+c.w/2-60,c.y+c.h-54,120,40,()=>show('menu'));
}
function drawAchUI(){
  uDim();const c=uCard(820,520);let y=c.y+34;uTitle('成就',c,y);y+=30;const done=ACH.filter(achOk).length;
  const un=achUnclaimed();uText(`已达成 ${done}/${ACH.length}。达成后在这里点「领取」获得天赋点（在主菜单「天赋」里使用）。`,c.x+c.w/2,y,UC.muted,14,'center');y+=20;
  const vx=c.x+22,vw=c.w-44,vh=c.y+c.h-y-64;
  uScroll(vx,y,vw,vh,y0=>{const gw=(vw-8-6)/2,rh=60;
    ACH.forEach((a,i)=>{const x=vx+(i%2)*(gw+6),yy=y0+Math.floor(i/2)*(rh+6),v=Math.min(a.goal,achVal(a)),ok=achOk(a);
      const cl=ok&&!SAVE.achC[a.id];uCell(x,yy,gw,rh,ok?UC.leaf:UC.dim,cl);
      {// 奖章：两条绶带 + 像素圆章，达成后变金色
        const mx=x+25,my=yy+33,mc=ok?UC.gold:'#3a424a',md=ok?'#8a6a18':'#20262c',ml=ok?'#fff0a0':'#56606a';
        uRect(UC.edge,mx-9,yy+5,8,16);uRect(UC.edge,mx+1,yy+5,8,16);uRect(ok?'#c0302a':'#2a3036',mx-8,yy+6,6,14);uRect(ok?'#2a6ac0':'#2a3036',mx+2,yy+6,6,14);
        uRect(ok?'#ff6a5a':'#343c44',mx-7,yy+6,1,14);uRect(ok?'#6aa0ff':'#343c44',mx+3,yy+6,1,14);
        const disc=(r,col)=>{for(let d=-r;d<=r;d++){const hw=Math.round(Math.sqrt(r*r-d*d+.5));uRect(col,mx-hw,my+d,hw*2,1);}};
        disc(10,UC.edge);disc(9,md);disc(8,mc);uRect(ml,mx-5,my-6,4,1);uRect(ml,mx-6,my-5,1,3);disc(5,md);disc(4,shade(mc,ok?.15:0));
        uText(ok?'✓':'?',mx,my+1,ok?'#5a3a08':UC.dim,11,'center');}
      uText(a.name,x+50,yy+15,UC.ink,16);uText(a.desc,x+50,yy+33,UC.muted,12);
      const bw=gw-150;uBar(x+50,yy+44,bw,8,v/a.goal,ok?UC.leaf:UC.cyan,a.goal<=12?a.goal:0);
      if(ok&&!SAVE.achC[a.id])uBtn('achC_'+a.id,`领取 +${a.rew}`,x+gw-98,yy+14,88,32,()=>achClaim([a]),'alt',15);
      else{uText(ok?'已领取':`${v}/${a.goal}`,x+gw-14,yy+20,UC.gold,13,'right');uText(`+${a.rew}`,x+gw-14,yy+38,UC.cyan,13,'right');uFont(13);uTalIco(x+gw-30-ctx.measureText(`+${a.rew}`).width,yy+32);}});
    return Math.ceil(ACH.length/2)*(rh+6);});
  if(un.length){uBtn('bAchAll',`全部领取（+${un.reduce((s,a)=>s+a.rew,0)} 天赋点）`,c.x+c.w/2-200,c.y+c.h-54,260,40,()=>achClaim(achUnclaimed()),'alt',17);uBtn('bAchBack','返回',c.x+c.w/2+80,c.y+c.h-54,120,40,()=>show('menu'));}
  else uBtn('bAchBack','返回',c.x+c.w/2-60,c.y+c.h-54,120,40,()=>show('menu'));
}
const HELP=[['无尽模式：','主菜单进入，从零开始一波接一波守下去，没有终点。每 5 波出现 Boss，每撑过 3 波挑选一项本局增益；失守后按撑过的波数结算芯片，每 15 波另得 1 个天赋点。'],['建营房：','在底栏选营房类型，点左侧空地基建造。营房会定时派兵出门迎战。'],['广告奖励：','建造营房或炮塔时，可以在确认窗或炮塔菜单里看广告领取金币：每夜最多 3 次，第 1 次 100，之后每次多 20%，跨夜继续累加；战役每守住新的一夜（无尽模式每撑过一波），可领金额再多 50；每夜结算的三选一增益，看广告可以三项全部拿走；避难所升级界面每打完一关可以看广告领一次芯片。'],['建造营房：','在底栏选好营房种类，点一块空地基会弹出确认窗，显示造价和出兵速度，点「确认建造」才会建造。'],['合并升级：','把营房拖到同类同级的营房上合并，最高 5 级。升级后原来的低阶兵照常生产、速度更快，同时额外生产更强的高阶兵（较慢）；3 级兵会随机释放专属技能。合并到 2、3 级不花金币；4 级营房（合并时付 480 金币）出的兵属性 +50%，5 级（付 840 金币）再加出兵速度 +50%。'],['炮塔升级：','点炮塔可升级，最高 5 级。4 级射程 +50%，5 级攻击 +50%，造型保持 3 级的样子，靠右上角的金星区分。'],
  ['拆除：','点营房或炮塔查看属性，可在面板里拆除（返还一半造价）。'],
  ['炮塔：','点围墙上的黄黑条纹空位，从机枪塔、火焰塔、电弧塔、火箭塔里选一座，最多 5 座。点已有炮塔查看属性、升级（最高 5 级）或拆除。'],
  ['技能：','迫击炮点战场呼叫炮击，范围爆炸；震爆弹让全场敌人减速受伤；地毯轰炸选一条航线，轰炸机投下整排炸弹并留下火海。需先在避难所升级里解锁。'],
  ['每日签到：','主菜单右上角的日历按钮。每天能签到一次，必须连续签到：第 1 天领 1 点天赋点，之后每天多 1 点，第 7 天 7 点，7 天一轮；断签就从第 1 天重新开始；漏签 6 天以内可以看广告逐天补签。'],['尸潮：','顶栏右侧的红条是今夜剩余的丧尸数量（还没出场的加上场上活着的），打光就守住这一夜。'],['跨夜保留：','守住一夜，营房和炮塔都保留到下一夜；失守则恢复到这一夜开始时的样子。'],['芯片：','消灭敌人、过关都能拿芯片，用于避难所升级。'],['天赋点：','首次通关各难度（重复通关减半）、无尽模式每撑过 15 波、领取成就都能拿天赋点。天赋等级越高，升级所需点数越多。']];
function drawHelpUI(){
  uDim();const c=uCard(820,500);let y=c.y+34;uTitle('玩法说明',c,y);y+=24;
  const vx=c.x+40,vw=c.w-80,vh=c.y+c.h-y-64;
  uScroll(vx,y,vw,vh,y0=>{let yy=y0+4;for(const [b,t] of HELP){uRect(UC.edge,vx+2,yy+8,8,8);uRect(UC.gold,vx+3,yy+10,6,4);uRect(UC.gold,vx+5,yy+9,2,6);uRect('#fff0b0',vx+5,yy+10,1,1);yy+=PF_drawRich(ctx,[[b,UC.gold],[t,UC.ink]],vx+16,yy,vw-24,15,24)+6;}return yy-y0;});
  uBtn('bHelpBack','返回',c.x+c.w/2-60,c.y+c.h-54,120,40,()=>show('menu'));
}
let setFrom='menu';
function drawSettingsUI(){
  uDim();const c=uCard(460,setFrom==='pause'?352:404);let y=c.y+34;uTitle('设置',c,y);y+=28;
  const row=(label,key,btnLabel,fn,cls)=>{const x=c.x+40,w=c.w-80;uCell(x,y,w,44,cls==='ghost'?'#c0302a':UC.gold,false);uText(label,x+14,y+22,UC.ink,16);uBtn(key,btnLabel,x+w-84,y+6,74,30,fn,cls,15);y+=52;};
  row('背景音乐','oBgm',SAVE.opt.bgm!==false?'开':'关',()=>{SAVE.opt.bgm=SAVE.opt.bgm===false;persist();});
  row('音效','oSfx',SAVE.opt.sfx!==false?'开':'关',()=>{SAVE.opt.sfx=SAVE.opt.sfx===false;persist();});
  row('屏幕震动','oShake',SAVE.opt.shake?'开':'关',()=>{SAVE.opt.shake=!SAVE.opt.shake;persist();});
  row('开局默认两倍速','oFast',SAVE.opt.fast?'开':'关',()=>{SAVE.opt.fast=!SAVE.opt.fast;persist();});
  if(setFrom!=='pause')row('清空全部进度','oReset','清空',()=>ask('清空进度','清空所有芯片、升级、天赋、营房、成就、图鉴、签到记录和 3 个存档槽？会同步清空云端存档，此操作无法撤销。','清空',()=>{const opt=SAVE.opt;SAVE=DEF();SAVE.opt=opt;persist();for(let n=1;n<=3;n++)PF_storeRemove(slotKey(n));setCurSlot(0);pickL=1;toast('进度已清空，现在和新玩家第一次进入一样');}),'ghost');
  uBtn('bSetBack','返回',c.x+c.w/2-60,y+6,120,40,()=>{show(setFrom==='pause'?'pause':'menu');setFrom='menu';});
}
function drawPauseUI(){
  uDim();const c=uCard(360,G.tut?306:G.endless?446:398);let y=c.y+34;uTitle('暂停',c,y);y+=28;
  uText(G.tut?'新手教学':G.endless?`无尽模式 · 第 ${G.wave} 波 · 已消灭 ${G.kills} 个`:`第 ${G.L} 夜 · 已消灭 ${G.kills} 个敌人`,c.x+c.w/2,y,UC.muted,14,'center');y+=18;
  const x=c.x+24,w=c.w-48;
  uBtn('pResume','继续战斗',x,y,w,40,()=>{hideAll();state='play';});y+=48;
  uBtn('pSet','设置',x,y,w,40,()=>{setFrom='pause';show('settings');},'cy');y+=48;
  if(G.tut){uBtn('pRestart','重新开始教学',x,y,w,40,()=>startTutorial(),'ghost');y+=48;
    uBtn('pHome','退出教学',x,y,w,40,()=>goMenu(),'ghost');return;}
  if(G.endless){uBtn('pSave','保存游戏',x,y,w,40,()=>pauseSave(false),'alt');y+=48;
    uBtn('pSlots','存档',x,y,w,40,()=>{slotsFrom='pause';slotsThenHome=false;slotsPick=false;show('slots');},'cy');y+=48;
    uBtn('pRestart','重新开始本局',x,y,w,40,()=>ask('重新开始本局','放弃当前这局无尽模式（不结算），从第 1 波重新开始？','重新开始',()=>startEndless()),'ghost');y+=48;
    uBtn('pHome','保存并返回主菜单',x,y,w,40,()=>pauseSave(true),'ghost');y+=48;
    uBtn('pGiveUp','结束本局',x,y,w,40,()=>ask('结束本局','结束这局无尽模式？主动结束不结算芯片（天赋点、最高纪录和成就照常计算）。','结束',()=>{if(!G.over){G.quit=true;G.fence=0;G.over=true;G.won=false;finish();}}),'ghost');return;}
  uBtn('pSave','保存游戏',x,y,w,40,()=>pauseSave(false),'alt');y+=48;
  uBtn('pSlots','存档',x,y,w,40,()=>{slotsFrom='pause';slotsThenHome=false;slotsPick=false;show('slots');},'cy');y+=48;
  uBtn('pRestart','重开本夜',x,y,w,40,()=>startLevel(G.L),'ghost');y+=48;
  uBtn('pHome','保存并返回主菜单',x,y,w,40,()=>pauseSave(true),'ghost');
}
// ---- 保存游戏 / 存档
const SLOTN=3,slotKey=n=>KEY+'-slot'+n;
let slotsFrom='menu',slotsThenHome=false,slotsPick=false;
const readSlot=n=>{const s=PF_storeGet(slotKey(n));if(!s)return null;try{return JSON.parse(s);}catch(e){return null;}};
/* 当前存档位：上一次保存到或读取的存档位。暂停菜单的「保存游戏」「保存并返回主菜单」直接写进这个存档位；还没有时先让玩家选一个 */
const CUR_KEY=KEY+'-curslot';
const curSlot=()=>{const v=parseInt(PF_storeGet(CUR_KEY)||'0',10);return v>=1&&v<=SLOTN?v:0;};
const setCurSlot=n=>{if(n)PF_storeSet(CUR_KEY,String(n));else PF_storeRemove(CUR_KEY);};
const inBattle=()=>!!G&&!G.over&&!G.tut&&(state==='paused'||state==='play'||state==='adpause');
function writeSlot(n){const ib=inBattle();if(ib)saveBattle();PF_storeSet(slotKey(n),JSON.stringify({save:SAVE,time:PF_time(),mode:ib&&G.endless?'endless':'camp'}));setCurSlot(n);}
function loadSlot(n){const sl=readSlot(n);if(!sl)return;const o=sl.save;SAVE=Object.assign(DEF(),o);SAVE.achC=o.achC||Object.assign({},o.ach||{});SAVE.opt=Object.assign(DEF().opt,o.opt||{});if(SAVE.tal&&SAVE.tal.mix){const r=SAVE.tal.mix;SAVE.seeds=(SAVE.seeds||0)+7*r*(r+1)/2;SAVE.tal.mix=0;}persist();setCurSlot(n);toast(`已读取存档 ${n}`);
  if(sl.mode==='endless'&&SAVE.ebattle)resumeEndless();else if(SAVE.battle)resumeBattle();else{pickL=SAVE.maxL;startLevel(SAVE.maxL);}}
function pauseSave(home){if(!saveBattle()){toast('当前模式不能保存战斗进度');return;}const n=curSlot();
  if(n){writeSlot(n);toast(`已保存到存档 ${n}`);if(home)goMenu();return;}
  slotsFrom='pause';slotsThenHome=home;slotsPick=true;show('slots');}
function drawSlotsUI(){
  uDim();const c=uCard(820,440);let y=c.y+34;uTitle('存档',c,y);y+=28;
  uText(slotsPick?'选择一个存档位保存当前进度，之后点「保存游戏」会直接存到这里。':slotsFrom==='pause'?'保存会把当前这一夜的战斗进度一起写进存档；读取存档会结束当前战斗。':'把当前进度保存到存档位，或读取以前的存档。共 3 个存档位，互不影响。',c.x+c.w/2,y,UC.muted,14,'center');y+=20;
  const x=c.x+30,w=c.w-60;
  for(let n0=1;n0<=SLOTN;n0++){const n=n0;const sl=readSlot(n),sv=sl&&sl.save,rh=86;
    uFrame(x,y,w,rh,UC.dark,sl?UC.leaf:UC.edge);uFrame(x+10,y+28,30,30,sl?UC.leaf:'#262d34');uText(`${n}`,x+25,y+43,sl?'#0b0e12':UC.dim,18,'center');
    uText(`存档 ${n}${curSlot()===n?'（当前）':''}`,x+52,y+20,curSlot()===n?UC.leaf:UC.ink,16);
    if(sv){uText(`最远第 ${sv.maxL} 夜 · 芯片 ${sv.seeds} · 成就 ${Object.keys(sv.ach||{}).length}/${ACH.length}${sv.battle?` · 含进行中的第 ${sv.battle.L} 夜`:''}${sv.ebattle?` · 含无尽第 ${sv.ebattle.wave} 波`:''}`,x+52,y+44,UC.muted,12);
      uText(`保存于 ${PF_fmtTime(sl.time)}`,x+52,y+62,UC.muted,12);}
    else uText('空',x+52,y+44,UC.muted,12);
    const bx=x+w-96;
    const save=()=>{const go=()=>{const pick=slotsPick;writeSlot(n);slotsPick=false;toast(`已保存到存档 ${n}`);if(slotsThenHome){slotsThenHome=false;goMenu();}else if(pick)show('pause');};
      if(sl)ask('覆盖存档',`覆盖存档 ${n}？`,'覆盖',go);else go();};
    if(sl){uBtn('s'+n,'保存',bx,y+5,84,24,save,'',14);
      uBtn('l'+n,'读取',bx,y+31,84,24,()=>ask('读取存档',`读取存档 ${n}？当前进度会被替换。`,'读取',()=>loadSlot(n)),'alt',14);
      uBtn('x'+n,'删除',bx,y+57,84,24,()=>ask('删除存档',`删除存档 ${n}？`,'删除',()=>{PF_storeRemove(slotKey(n));if(curSlot()===n)setCurSlot(0);}),'ghost',14);}
    else uBtn('s'+n,'保存',bx,y+30,84,26,save,'',14);
    y+=rh+8;}
  uBtn('bSlotBack','返回',c.x+c.w/2-60,c.y+c.h-54,120,40,()=>{slotsThenHome=false;slotsPick=false;show(slotsFrom==='pause'?'pause':'menu');});
}
function drawAskUI(){
  const a=GUI.ask;uRect('rgba(5,6,10,.76)',0,0,W,H);GUI.hits=[];uHit('dim',0,0,W,H,null);
  const lines=uWrap(a.msg,14,380),c=uCard(440,150+lines.length*24);let y=c.y+36;{uFont(28);const tw=ctx.measureText(a.title).width;for(const sg of [-1,1]){const ix=Math.round(c.x+c.w/2+sg*(tw/2+26)-9);uIco('warn',ix+1,y-8,UC.edge,2);uIco('warn',ix,y-9,'#ffb040',2);}uText(a.title,c.x+c.w/2,y,UC.gold,28,'center',3);}y+=30;
  lines.forEach((l,i)=>uText(l,c.x+c.w/2,y+i*24,UC.muted,14,'center'));y+=lines.length*24+8;
  uBtn('askY',a.yes,c.x+c.w/2-130,y,120,40,()=>{const f=a.fn;GUI.ask=null;if(f)f();});
  uBtn('askN','取消',c.x+c.w/2+10,y,120,40,()=>{GUI.ask=null;},'ghost');
}
function drawToast(){
  if(!GUI.toastCur)return;const k=Math.min(1,GUI.toastT/.3,(2.6-GUI.toastT)/.3),y=40+8*Math.min(1,(2.6-GUI.toastT)/.3);
  uFont(16);const segs=PF_parseRich(GUI.toastCur,UC.ink,UC.leaf),w=PF_richWidth(ctx,segs,16)+32;
  ctx.globalAlpha=k;const x=Math.round(W/2-w/2);uRect('rgba(0,0,0,.4)',x+3,y+6,w,38);uRect(UC.edge,x,y,w,38);uRect(UC.leaf,x+3,y+3,w-6,32);uRect(shade(UC.leaf,.45),x+3,y+3,w-6,1);uRect(shade(UC.leaf,-.35),x+3,y+34,w-6,1);
  uRect(UC.edge,x+5,y+5,w-10,28);uRect(UC.panel,x+6,y+6,w-12,26);uRect('rgba(255,255,255,.05)',x+6,y+6,w-12,1);uRect(UC.leaf,x+9,y+16,4,6);uRect(UC.leaf,x+w-13,y+16,4,6);
  PF_drawRich(ctx,segs,x+16,y+7,w,16,24);ctx.globalAlpha=1;
}
let UIDT=0;
function drawUI(dt){UIDT=dt||0;
  GUI.hits=[];GUI.view=null;
  // 界面放大：按上一帧面板尺寸，在不超出屏幕的前提下最多放大 1.22 倍（手机上更易读）
  // 面板尺寸记在 pcw/pch 里跨帧保留：引擎在点击时可能额外渲染一帧，若用刚清零的尺寸会算出不同的放大倍数，整个面板就会跳一下
  if(GUI.ncw){GUI.pcw=GUI.ncw;GUI.pch=GUI.nch;}
  const cw=GUI.pcw||0,chh=GUI.pch||0,tz=cw>0&&GUI.screen!=='menu'?clamp(Math.min((W-24)/cw,(H-14)/chh),1,1.22):1;
  GUI.uz=tz;GUI.ncw=0;GUI.nch=0;
  const uz=GUI.uz;ctx.save();ctx.translate(W/2,H/2);ctx.scale(uz,uz);ctx.translate(-W/2,-H/2);
  drawUIInner(dt);ctx.restore();
}
function drawUIInner(dt){
  if(GUI.screen==='codex'){GUI.codexAcc+=dt;if(GUI.codexAcc>=.14){GUI.codexAcc=0;GUI.codexFi++;}}
  const s=GUI.screen;
  if(s==='menu')drawMenuUI();else if(s==='select')drawSelectUI();else if(s==='shop')drawShopUI();else if(s==='result')drawResultUI();else if(s==='buff')drawBuffUI();else if(s==='gtal')drawGtalUI();else if(s==='endsel')drawEndSelUI();else if(s==='ad')drawAdUI(UIDT);else if(s==='adwait')drawAdWaitUI(UIDT);
  else if(s==='codex')drawCodexUI();else if(s==='ach')drawAchUI();else if(s==='sign')drawSignUI();else if(s==='help')drawHelpUI();else if(s==='settings')drawSettingsUI();
  else if(s==='pause'&&G)drawPauseUI();else if(s==='slots')drawSlotsUI();
  if(GUI.ask)drawAskUI();
  drawToast();
}
// ---- 界面输入
function uiActive(){return !!(GUI.screen||GUI.ask);}
function uiDown(p){let hit=null;for(let i=GUI.hits.length-1;i>=0;i--){const h=GUI.hits[i];if(p.x>=h.x&&p.x<h.x+h.w&&p.y>=h.y&&p.y<h.y+h.h){hit=h;break;}}
  const inView=GUI.view&&p.x>=GUI.view.x&&p.x<GUI.view.x+GUI.view.w&&p.y>=GUI.view.y&&p.y<GUI.view.y+GUI.view.h;
  GUI.press={key:hit?hit.key:null,fn:hit?hit.fn:null,x:p.x,y:p.y,sy:GUI.scrollY,scroll:inView,moved:false};}
function uiMove(p){const pr=GUI.press;if(!pr)return;if(Math.abs(p.y-pr.y)>8||Math.abs(p.x-pr.x)>8)pr.moved=true;if(pr.scroll&&pr.moved)GUI.scrollY=clamp(pr.sy-(p.y-pr.y),0,GUI.scrollMax);}
function uiUp(p){const pr=GUI.press;GUI.press=null;if(!pr||pr.moved||!pr.fn)return;
  let still=false;for(const h of GUI.hits)if(h.key===pr.key&&p.x>=h.x&&p.x<h.x+h.w&&p.y>=h.y&&p.y<h.y+h.h)still=true;
  if(still){sfx('ui_click',.7,.03);pr.fn();}}
function uiWheel(d){if(GUI.view)GUI.scrollY=clamp(GUI.scrollY+d,0,GUI.scrollMax);}

function snapshot(){const strip=o=>{const c={};for(const k in o){const v=o[k];if(v!==null&&typeof v==='object')continue;c[k]=v;}c.atkT=-1;c.hf=0;return c;};
  return{L:G.L,diff:G.diff,t:G.t,events:G.events,evI:G.evI,gold:G.gold,fence:G.fence,fenceMax:G.fenceMax,total:G.total,kills:G.kills,slow:G.slow,cdP:G.cdP,cdS:G.cdS,cdA:G.cdA,speed:G.speed,
    bought:Object.assign({},G.bought),grid:G.grid.map(r=>r.map(h=>h?{type:h.type,lvl:h.lvl,timer:h.timer,tm:h.tm}:null)),tur:G.tur.map(t=>t?{k:t.k,lvl:t.lvl}:null),
    units:G.units.map(strip),enemies:G.enemies.map(strip)};}
function saveBattle(){if(!G||G.over||G.tut)return false;const s=snapshot();s.adGold=G.adGold||0;
  if(G.endless){s.endless=true;s.wave=G.wave;s.ebuf=Object.assign({},EBUF);s.stW=G.stW||0;SAVE.ebattle=s;}else SAVE.battle=s;persist();return true;}
/* 继续上次保存的无尽模式：按保存时的难度重建，再还原波数、本局增益和战场 */
function resumeEndless(){const b=SAVE.ebattle;if(!b)return;if(DIFF[b.diff])SAVE.endDiff=b.diff;startLevel(1,true,true);applySnap(b);
  EBUF=Object.assign({},b.ebuf||{});G.wave=b.wave||1;G.L=G.wave;G.stW=b.stW||0;}
function resumeBattle(){const b=SAVE.battle;if(!b)return;startLevel(b.L,true);applySnap(b);}
function applySnap(b){G.adGold=b.adGold||0;
  Object.assign(G,{t:b.t,events:b.events,evI:b.evI,gold:b.gold,fence:b.fence,fenceMax:b.fenceMax,total:b.total,kills:b.kills,slow:b.slow,cdP:b.cdP,cdS:b.cdS,cdA:b.cdA||0,speed:b.speed,banter:0,bought:Object.assign({},b.bought)});
  G.grid=b.grid.map(r=>r.map(h=>h?{type:h.type,lvl:h.lvl,timer:h.timer||0,tm:h.tm,pulse:0}:null));G.tur=b.tur.map(t=>t?newTur(t.k,t.lvl):null);
  G.units=b.units.map(u=>Object.assign(u,{tgt:null,pend:null,rt:0}));G.enemies=b.enemies.map(e=>Object.assign(e,{tgt:null,pend:null,rt:0}));}

function openPause(){if(state!=='play'||!G||G.over)return;state='paused';drag=null;show('pause');}

// ====== 输入 ======
const dockBtn=i=>({x:6+i*146,y:BAR_T+4,w:140,h:46});
const BTN={build:TYPES.map((t,i)=>Object.assign({t},dockBtn(i))),
  pumpkin:dockBtn(4),storm:dockBtn(5),air:dockBtn(6),menu:{x:1034,y:4,w:38,h:22},pause:{x:1078,y:4,w:38,h:22},speed:{x:1122,y:4,w:42,h:22}};
const inR=(p,b)=>p.x>=b.x&&p.x<b.x+b.w&&p.y>=b.y&&p.y<b.y+b.h;
function cellAt(p){
  for(let r=0;r<ROWS;r++)for(let c=0;c<COLS;c++){const x=GX[c],y=CY(r);if(p.x>=x-3&&p.x<=x+CS+3&&p.y>=y-6&&p.y<=y+CS+6)return{r,c};}
  return null;
}
const refundOf=b=>Math.round(UNIT[b.type].cost*(1<<(b.lvl-1))*.5);
const turAdNeed=()=>{const mx=Math.max(...TKS.map(turCost));return adGoldLeft()?mx:0;};/* 不管金币够不够都给看广告领金币的选项（本夜次数用完或教学关不显示） */
function menuRect(i){const h=turAdNeed()?112:82,x=FENCE_X+WALL_W+12,y=clamp(laneY(i)-40,FIELD_T+4,FIELD_B-h-4);return{x,y,w:278,h};}
const menuAdBtn=m=>({x:m.x+5,y:m.y+82,w:m.w-10,h:25});
const menuBtn=(m,k)=>({x:m.x+5+k*68,y:m.y+5,w:64,h:72});
function gameDown(p){
  if(state!=='play'||!G||G.over)return;
  if(inR(p,BTN.menu)){openPause();return;}
  if(inR(p,BTN.pause)){G.paused=!G.paused;return;}
  if(inR(p,BTN.speed)){G.speed=G.speed===1?2:1;return;}
  if(G.tut&&TUT[G.step]&&TUT[G.step].tap&&!inR(p,BTN.menu)&&!inR(p,BTN.pause)&&!inR(p,BTN.speed)){tutNext();return;}
  if(G.confirm&&confClick(p))return;
  if(G.info&&infoClick(p))return;
  if(G.turMenu>=0){const m=menuRect(G.turMenu),i=G.turMenu;G.turMenu=-1;
    if(inR(p,m)){const need=turAdNeed();if(need&&inR(p,menuAdBtn(m))){G.turMenu=i;adGoldReward(need);return;}TKS.forEach((k,j)=>{if(inR(p,menuBtn(m,j))){const c=turCost(k);if(G.gold<c)sfx('deny');if(!G.tur[i]&&turCount()<TUR_MAX&&G.gold>=c){G.gold-=c;G.tur[i]=newTur(k,1);G.tur[i].spent=c;sfx('build');
      burst(TURX,laneY(i),'#9aa2aa',14,70);burst(TURX,laneY(i),TPAL[k][3],8,50);}}});}
    return;}
  for(const b of BTN.build)if(inR(p,b)){if(unlocked(b.t)){G.sel=b.t;G.armed=false;G.armA=false;}return;}
  if(inR(p,BTN.pumpkin)){if(T('pumpkin')&&G.cdP<=0){G.armed=!G.armed;G.armA=false;}return;}
  if(inR(p,BTN.air)){if(T('air')&&G.cdA<=0){G.armA=!G.armA;G.armed=false;}return;}
  if(inR(p,BTN.storm)){if(T('storm')&&G.cdS<=0)storm();return;}
  if(G.armed&&p.x>FENCE_X+WALL_W&&p.y>FIELD_T&&p.y<FIELD_B){throwPumpkin(p.x,p.y);return;}
  if(G.armA&&p.x>FENCE_X+WALL_W&&p.y>FIELD_T&&p.y<FIELD_B){airRaid(p.y);return;}
  const ts=turSlotAt(p);
  if(ts>=0){const tu=G.tur[ts],y=laneY(ts);
    if(!tu){if(turCount()<TUR_MAX)G.turMenu=ts;}
    else G.info={k:'tur',i:ts};
    return;}
  const cell=cellAt(p); if(!cell)return; const b=G.grid[cell.r][cell.c];
  if(b){drag={from:cell,x:p.x,y:p.y,sx:p.x,sy:p.y,moved:false};}
  else if(G.sel){G.info=null;G.confirm={r:cell.r,c:cell.c,type:G.sel};sfx('ui_click',.6,.03);}
}
// ====== 建造确认窗 ======
/* 建造确认窗：确认/取消一行；本夜还有广告次数时，下面多一行「看广告领金币」（不管金币够不够） */
function confRect(){const C=G.confirm,h=adGoldLeft()?132:100;return{x:GX[COLS-1]+CS+10,y:clamp(CY(C.r)+CS/2-50,FIELD_T+4,FIELD_B-h-4),w:250,h};}
function confBtns(m){const bs=[{id:'ok',x:m.x+12,y:m.y+62,w:108,h:28},{id:'no',x:m.x+m.w-120,y:m.y+62,w:108,h:28}];
  if(adGoldLeft())bs.push({id:'ad',x:m.x+12,y:m.y+97,w:m.w-24,h:26});return bs;}
function confClick(p){const C=G.confirm,m=confRect();for(const b of confBtns(m)){if(!inR(p,b))continue;
    if(b.id==='ad'){adGoldReward(costOf(C.type));return true;}
    if(b.id==='ok'){const cost=costOf(C.type);if(G.gold<cost){sfx('deny');toast('金币不足');return true;}
      if(!G.grid[C.r][C.c]){G.gold-=cost;G.bought[C.type]++;sfx('build');G.grid[C.r][C.c]={type:C.type,lvl:1,timer:UNIT[C.type].every*.7,pulse:.3};burst(GX[C.c]+27,rowY(C.r)+15,'#9aa2aa',10,60);}}
    G.confirm=null;return true;}
  if(inR(p,m))return true;G.confirm=null;return false;}
function drawConfirm(tt){const C=G.confirm;if(!C)return;const m=confRect(),d=UNIT[C.type],cost=costOf(C.type),ok=G.gold>=cost,pl=.5+.5*Math.sin(tt*6);
  ctx.globalAlpha=.6+.4*pl;ctx.strokeStyle='#e8c040';ctx.lineWidth=2;ctx.strokeRect(GX[C.c]-2,CY(C.r)-2,CS+4,CS+4);ctx.globalAlpha=1;
  P('rgba(0,0,0,.4)',m.x+2,m.y+4,m.w+4,m.h+4);P('#05080a',m.x-2,m.y-2,m.w+4,m.h+4);P('#3a434c',m.x,m.y,m.w,m.h);P('#5c6670',m.x,m.y,m.w,1);P('#1e242a',m.x,m.y+m.h-1,m.w,1);
  P('#05080a',m.x+3,m.y+3,m.w-6,m.h-6);P('#1a2026',m.x+4,m.y+4,m.w-8,m.h-8);P('rgba(255,255,255,.03)',m.x+4,m.y+4,m.w-8,Math.round(m.h*.4));
  P('#e8c040',m.x,m.y,m.w,2);P('#6a5418',m.x,m.y+2,m.w,1);
  for(const [rx,ry] of [[m.x+6,m.y+m.h-9],[m.x+m.w-8,m.y+m.h-9]]){P('#05080a',rx-1,ry-1,4,4);P('#6a747e',rx,ry,2,2);P('#c8d0d8',rx,ry,1,1);}P('#05080a',m.x-8,CY(C.r)+CS/2-4,8,8);
  txt(`建造${d.name}？`,m.x+12,m.y+17,'#e8c040',16);
  ctx.drawImage(ICON.coin,m.x+12,m.y+34,11,11);txt(`${cost} 金币`,m.x+27,m.y+40,ok?'#e6eef0':'#ff5a4a',14);txt(`每 ${(d.every/prodSpd()).toFixed(1)} 秒出 1 个${d.cn}`,m.x+108,m.y+40,'#8a96a0',12);
  for(const b of confBtns(m)){const isOk=b.id==='ok',isAd=b.id==='ad',col=isAd?'#1f5a62':isOk?(ok?'#3a5a2a':'#2a3036'):'#2a323a';
    P('#05080a',b.x-1,b.y-1,b.w+2,b.h+2);P(col,b.x,b.y,b.w,b.h);P('rgba(255,255,255,.1)',b.x,b.y,b.w,2);txt(isAd?`看广告 +${adGold(cost)} 金币（本夜还剩 ${AD_GOLD_MAX-(G.adGold||0)} 次）`:isOk?'确认建造':'取消',b.x+b.w/2,b.y+b.h/2,isOk&&!ok?'#6a747e':'#e6eef0',isAd?12:14,'center');}
  if(!ok&&!adGoldLeft()&&!G.tut)txt('本夜广告次数已用完',m.x+m.w-12,m.y+17,'#6a747e',11,'right');}
function gameMove(p){if(drag){drag.x=p.x;drag.y=p.y;if(hyp(p.x-drag.sx,p.y-drag.sy)>8)drag.moved=true;}}
function gameUp(p){
  if(!drag)return; const f=drag.from,moved=drag.moved; drag=null; if(!G||G.over||state!=='play')return;
  const a=G.grid[f.r][f.c]; if(!a)return;
  const to=cellAt(p); if(!moved){G.info={k:'hut',r:f.r,c:f.c};return;} if(!to||(to.r===f.r&&to.c===f.c))return;
  const b=G.grid[to.r][to.c];
  if(b&&b.type===a.type&&b.lvl===a.lvl&&a.lvl<HUT_MAX){const fee=mergeFee(a.lvl+1);
    if(fee&&G.gold<fee){sfx('deny');toast(`合并成 ${a.lvl+1} 级营房需要 <b>${fee}</b> 金币`);return;}G.gold-=fee;b.lvl++;b.pulse=.4;G.grid[f.r][f.c]=null;burst(GX[to.c]+27,rowY(to.r),'#46e0e8',18,80);sfx('merge');}
  else{G.grid[to.r][to.c]=a;G.grid[f.r][f.c]=b;}
}
// ====== 营房 / 炮塔信息面板 ======
const unitStat=(t,tier,pw=1)=>{const d=UNIT[t],tm=TM[tier-1],gt=1+.01*GT('g_'+t);return{hp:d.hp*tm*(1+.15*T('hp'))*(1+.12*B('hp'))*gt*pw,dmg:d.dmg*tm*(1+.15*T('dmg'))*(1+.12*B('dmg'))*gt*pw};};
const prodSpd=()=>1+.1*T('brood')+.1*B('prod')+.01*GT('g_prod');
const tuSpent=tu=>{if(tu.spent)return tu.spent;let c=TT[tu.k].cost;for(let l=1;l<tu.lvl;l++)c+=upCost(tu.k,l);return c;};
const tuRefund=tu=>Math.round(tuSpent(tu)*.5);
function tuStats(tu){const k=tu.k,m=turMult(tu.lvl,k);
  if(k==='gun')return[`单发伤害 ${(3*m).toFixed(1)}`,`射速 每 0.6 秒 1 发`,`射程 ${Math.round(turRng(tu))}`,`对地 / 对空`];
  if(k==='flame')return[`灼烧伤害 ${(.7*m/.15).toFixed(1)} / 秒`,`扇形持续喷火${tu.lvl>=3?'（双喷口）':''}`,`射程 ${Math.round(turRng(tu))}`,`只能打地面`];
  if(k==='tesla')return[`电弧伤害 ${(7*m).toFixed(1)}`,`每 1.3 秒 · 连锁 ${2+Math.min(tu.lvl,3)} 个`,`射程 ${Math.round(turRng(tu))}`,`对地 / 对空`];
  return[`单枚伤害 ${(7*m).toFixed(1)}（范围）`,`每 3.2 秒齐射 ${Math.min(tu.lvl,3)*2} 枚`,`射程 ${Math.round(turRng(tu))}`,`对地 / 对空`];}
function infoRect(){const I=G.info;if(!I)return null;
  if(I.k==='hut'){const L=PROD[G.grid[I.r][I.c].lvl-1].length;const h=96+L*36;return{x:FENCE_X+WALL_W+12,y:clamp(CY(I.r)+27-h/2,FIELD_T+4,FIELD_B-h-4),w:330,h};}
  return{x:FENCE_X+WALL_W+12,y:clamp(laneY(I.i)-62,FIELD_T+4,FIELD_B-128),w:300,h:124};}
function infoBtns(m){const I=G.info,bs=[];
  if(I.k==='hut')bs.push({id:'del',x:m.x+m.w-118,y:m.y+m.h-34,w:108,h:26});
  else{const tu=G.tur[I.i];if(tu.lvl<TUR_MAX_LV)bs.push({id:'up',x:m.x+m.w-232,y:m.y+m.h-34,w:112,h:26});bs.push({id:'del',x:m.x+m.w-112,y:m.y+m.h-34,w:102,h:26});}
  bs.push({id:'x',x:m.x+m.w-24,y:m.y+4,w:20,h:20});return bs;}
function infoValid(){const I=G.info;if(!I)return false;if(I.k==='hut'?!G.grid[I.r][I.c]:!G.tur[I.i]){G.info=null;return false;}return true;}
function infoClick(p){if(!infoValid())return false;const m=infoRect();if(!inR(p,m)){G.info=null;return false;}
  const I=G.info;for(const b of infoBtns(m)){if(!inR(p,b))continue;
    if(b.id==='x')G.info=null;
    else if(b.id==='del'&&I.k==='hut'){const a=G.grid[I.r][I.c],n=1<<(a.lvl-1);G.gold+=refundOf(a);G.bought[a.type]=Math.max(0,G.bought[a.type]-n);G.grid[I.r][I.c]=null;burst(GX[I.c]+27,rowY(I.r)+9,'#ff5a4a',14,70);G.info=null;sfx('demolish');sfx('coin',.6);}
    else if(b.id==='del'){const tu=G.tur[I.i];G.gold+=tuRefund(tu);G.tur[I.i]=null;burst(TURX,laneY(I.i),'#ff5a4a',14,70);G.info=null;sfx('demolish');sfx('coin',.6);}
    else if(b.id==='up'){const tu=G.tur[I.i],c=upCost(tu.k,tu.lvl);if(G.gold<c)sfx('deny');if(G.gold>=c){G.gold-=c;tu.spent=tuSpent(tu)+c;tu.lvl++;sfx('upgrade');burst(TURX,laneY(I.i)-4,'#e8c040',16,70);}}}
  return true;}
function drawInfo(){if(!infoValid())return;const m=infoRect(),I=G.info;
  P('rgba(0,0,0,.4)',m.x+2,m.y+4,m.w+4,m.h+4);P('#05080a',m.x-2,m.y-2,m.w+4,m.h+4);P('#3a434c',m.x,m.y,m.w,m.h);P('#5c6670',m.x,m.y,m.w,1);P('#1e242a',m.x,m.y+m.h-1,m.w,1);
  P('#05080a',m.x+3,m.y+3,m.w-6,m.h-6);P('#1a2026',m.x+4,m.y+4,m.w-8,m.h-8);P('rgba(255,255,255,.03)',m.x+4,m.y+4,m.w-8,Math.round(m.h*.4));
  P('#e8c040',m.x,m.y,m.w,2);P('#6a5418',m.x,m.y+2,m.w,1);
  for(const [rx,ry] of [[m.x+6,m.y+m.h-9],[m.x+m.w-8,m.y+m.h-9]]){P('#05080a',rx-1,ry-1,4,4);P('#6a747e',rx,ry,2,2);P('#c8d0d8',rx,ry,1,1);}
  if(I.k==='hut'){const b=G.grid[I.r][I.c],d=UNIT[b.type],L=PROD[b.lvl-1],ps=prodSpd();P('#05080a',m.x-8,CY(I.r)+23,8,8);
    txt(`${d.name} · ${b.lvl} 级`,m.x+10,m.y+15,'#e8c040',16);txt(b.lvl>=HUT_MAX?'已满级（属性 +50%，出兵 +50%）':b.lvl>=3?`再合并一座同级营房升 ${b.lvl+1} 级：需 ${mergeFee(b.lvl+1)} 金币，${b.lvl+1===4?'兵种属性 +50%':'出兵速度 +50%'}${b.lvl===4?'（已有属性 +50%）':''}`:'拖到同类同级营房上可合并升级（免费）',m.x+10,m.y+33,b.lvl>=3&&b.lvl<HUT_MAX&&G.gold<mergeFee(b.lvl+1)?'#c0705a':'#8a96a0',12);
    L.forEach((l,j)=>{const y=m.y+48+j*36,tier=l[0],st=unitStat(b.type,tier,HUT_PW(b.lvl)),iv=d.every*l[1]/ps,q=Math.min(1,b.tm?b.tm[j]/iv:0);
      P('#11161b',m.x+8,y,m.w-16,32);P(TIERC[tier-1],m.x+8,y,3,32);
      txt(`${tier} 阶${d.cn}`,m.x+18,y+9,TIERC[tier-1],14);txt(`每 ${iv.toFixed(1)} 秒出 ${l[2]} 个`,m.x+120,y+9,'#e6eef0',13);
      txt(`生命 ${st.hp.toFixed(1)} · 攻击 ${st.dmg.toFixed(1)}`,m.x+18,y+24,'#8a96a0',12);uBar(m.x+200,y+19,m.w-216,7,q,TIERC[tier-1],0);});}
  else{const tu=G.tur[I.i],st=tuStats(tu);P('#05080a',m.x-8,laneY(I.i)-4,8,8);
    txt(`${TT[tu.k].name} · ${tu.lvl} 级`,m.x+10,m.y+15,'#e8c040',16);if(tu.lvl<TUR_MAX_LV)txt(tu.lvl===3?'下一级：射程 +50%':tu.lvl===4?'下一级：攻击 +50%':'',m.x+150,m.y+15,'#8a96a0',12);
    st.forEach((s,j)=>txt(s,m.x+10+(j%2)*146,m.y+38+Math.floor(j/2)*20,j<2?'#e6eef0':'#8a96a0',13));}
  for(const b of infoBtns(m)){if(b.id==='x'){P('#2a323a',b.x,b.y,b.w,b.h);txt('×',b.x+b.w/2,b.y+b.h/2,'#e6eef0',16,'center');continue;}
    let label,col,ok=true;
    if(b.id==='up'){const tu=G.tur[I.i],c=upCost(tu.k,tu.lvl);ok=G.gold>=c;label=`升级 ${c} 金币`;col=ok?'#3a5a2a':'#2a3036';}
    else{label=`拆除 +${I.k==='hut'?refundOf(G.grid[I.r][I.c]):tuRefund(G.tur[I.i])} 金币`;col='#5a2a24';}
    P('#05080a',b.x-1,b.y-1,b.w+2,b.h+2);P(col,b.x,b.y,b.w,b.h);P('rgba(255,255,255,.1)',b.x,b.y,b.w,2);txt(label,b.x+b.w/2,b.y+b.h/2,ok?'#e6eef0':'#6a747e',13,'center');}}
// ====== 站位分散：同阵营（以及敌我之间较弱）互相推开，避免叠在一起 ======
const AB=Array.from({length:BW*BH},()=>[]);
// 角色脚底最高能到的位置：保证整个身体（含飞行高度）都在顶栏下面，不被 UI 挡住
function minY(o){if(o.mny===undefined){const SP=SPR[o.sk||o.kind];o.mny=FIELD_T+4+(SP?SP.ay*K*(SP.sc||1):40)+(o.fly?27*SC:0);}return o.mny;}
const sepR=o=>Math.max(7,ANIM[o.kind].sh*SC*.72);
// 单位间推挤（防重叠）。性能要点（后期几百个单位时这是最耗时的部分，Lua 端尤甚）：
// 地面/空中分两张网格互不检测；每个单位的推挤半径等属性缓存在对象上；先比平方距离再开方；
// 只查左右各 1 格（推挤距离 < 一格 48）；每两帧做一次、步长加倍，效果相同、开销减半。
const AG=Array.from({length:BW*BH},()=>[]),AF=Array.from({length:BW*BH},()=>[]);
function sepPrep(o){if(o._sr===undefined){o._sr=sepR(o);o._ti=o.tier!==undefined?1:0;o._bs=o.boss===true?1:0;}}
function separate(dt){
  G.sepF=G.sepF===1?0:1;if(G.sepF===1)return;
  const dd=dt*2;
  for(let i=0;i<AG.length;i++){AG[i]=[];AF[i]=[];}
  const all=[];
  for(const u of G.units){if(u.dead===true)continue;sepPrep(u);all.push(u);const B=u.fly===true?AF:AG;B[clamp(u.x/CELL|0,0,BW-1)+clamp(u.y/CELL|0,0,BH-1)*BW].push(u);}
  for(const e of G.enemies){if(e.dead===true||e.hop>0)continue;sepPrep(e);all.push(e);const B=e.fly===true?AF:AG;B[clamp(e.x/CELL|0,0,BW-1)+clamp(e.y/CELL|0,0,BH-1)*BW].push(e);}
  const k=Math.min(1,dd*10);
  for(let n=0;n<all.length;n++){const o=all[n];if(o.chg>0)continue;
    const ro=o._sr*1,oti=o._ti,obs=o._bs,ox=o.x,oy=o.y,B=o.fly===true?AF:AG;
    const cx=clamp(ox/CELL|0,0,BW-1),cy=clamp(oy/CELL|0,0,BH-1);let px=0,py=0;
    const y0=cy>0?cy-1:0,y1=cy<BH-1?cy+1:BH-1,x0=cx>0?cx-1:0,x1=cx<BW-1?cx+1:BW-1;
    for(let yy=y0;yy<=y1;yy++)for(let xx=x0;xx<=x1;xx++){const arr=B[xx+yy*BW];
      for(let j=0;j<arr.length;j++){const v=arr[j];if(v===o)continue;
        const mn=(ro+v._sr*1)*(v._ti===oti?1:.6),dx=ox-v.x,dy=(oy-v.y)*1.4,d2=dx*dx+dy*dy;if(d2>=mn*mn)continue;
        if(d2<.0001){const a=(o.seed*7.3)%6.283;px+=Math.cos(a)*mn*.5;py+=Math.sin(a)*mn*.5;continue;}
        const d=Math.sqrt(d2),f=(mn-d)/d*.5*(v._bs===1&&obs===0?1.6:obs===1&&v._bs===0?.25:1);px+=dx*f;py+=dy*f*.9286;}}
    if(px!==0||py!==0){o.x+=clamp(px,-6,6)*k;o.y=clamp(o.y+clamp(py,-6,6)*k,minY(o),FIELD_B-6);}}}
// 平台输入入口（逻辑坐标）
function uiP(x,y){const z=GUI.uz||1;return{x:(x-W/2)/z+W/2,y:(y-H/2)/z+H/2};}
function GAME_down(x,y){const p={x,y};if(uiActive()){uiDown(uiP(x,y));return;}gameDown(p);}
function GAME_move(x,y){const p={x,y};if(uiActive()){uiMove(uiP(x,y));return;}gameMove(p);}
function GAME_up(x,y){const p={x,y};if(uiActive()){uiUp(uiP(x,y));return;}gameUp(p);}
function GAME_wheel(d){if(uiActive())uiWheel(d);}
function GAME_key(k){if(k==='escape'||k==='back'){if(GUI.ask){GUI.ask=null;return;}if(state==='play')openPause();else if(state==='paused'){hideAll();state='play';}}}

// ====== 背景（静态绘制一次：底层 BG + 前景遮挡层 FG）======
let BG=null,FG=null,PROPS=[],WALLOV=null;
function kit(g,R){
  const px=(c,x,y,w=1,h=1)=>{g.fillStyle=c;g.fillRect(Math.round(x),Math.round(y),Math.max(1,Math.round(w)),Math.max(1,Math.round(h)));};
  const ell=(c,cx,cy,rx,ry)=>{for(let j=-ry;j<=ry;j++){const w=Math.round(rx*Math.sqrt(Math.max(0,1-(j*j)/(ry*ry))));px(c,cx-w,cy+j,w*2+1,1);}};
  const ln2=(c,x0,y0,x1,y1,t)=>{const n=Math.ceil(Math.max(Math.abs(x1-x0),Math.abs(y1-y0)))||1;for(let i=0;i<=n;i++)px(c,x0+(x1-x0)*i/n-t/2,y0+(y1-y0)*i/n-t/2,t,t);};
  const shadow=(x,y,w)=>px('rgba(0,0,0,.35)',x,y,w,3);
  // 随机水平镜像：让同一种道具朝向不同
  const M=(x,w,fn)=>{if(R()<.5){g.save();g.translate(Math.round(x)*2+Math.round(w),0);g.scale(-1,1);fn();g.restore();}else fn();};
  const PALC=[['#5a2a14','#7a3a1c','#9a5028','#b86a3a','#3e1c0c'],['#1e2a3a','#2e4058','#46607e','#6a86a4','#141e2a'],['#3a3e44','#5a6068','#7a8088','#9aa0a8','#26292e'],
    ['#4a4a20','#6a6a2e','#8a8a40','#a8a858','#2e2e14'],['#5a1a14','#8a2a20','#b04030','#d06048','#3a0e0a'],['#2a2420','#3a302a','#4a3e34','#5a4a3e','#1c1814']];
  const car=(x,y,fl,burnt)=>M(x,60,()=>{const C=burnt?PALC[5]:PALC[R()*5|0];
    if(R()<.18){shadow(x+2,y+25,58);px('#0e1014',x,y+10,60,15);px(C[1],x+1,y+11,58,9);px(C[2],x+2,y+11,56,2);px(C[0],x+12,y+20,32,7);px('#1c2026',x+14,y+21,12,5);px('#1c2026',x+28,y+21,12,5);
      for(const wx of [8,42]){px('#0e1014',x+wx,y+3,12,8);px('#1c2026',x+wx+1,y+4,10,6);px('#454a52',x+wx+4,y+6,4,2);}
      for(let k=0;k<6;k++)px(C[4],x+4+R()*50,y+13+R()*5,3,2);return;}
    const short=R()<.3,L=short?44:60;
    shadow(x+2,y+25,L-2);px('#0e1014',x,y+8,L,17);px('#0e1014',x+12,y,short?22:32,10);
    px(C[0],x+13,y+1,short?20:30,9);px(C[1],x+14,y+1,short?18:28,2);px('#1c2026',x+16,y+3,short?16:11,6);if(!short)px('#1c2026',x+29,y+3,12,6);
    if(!burnt){px('#46606a',x+17,y+3,3,1);px('#6a8a9a',x+30,y+4,2,1);}
    px(C[1],x+1,y+9,L-2,13);px(C[2],x+2,y+9,L-4,3);px(C[3],x+4,y+9,L*.35,1);px(C[0],x+1,y+19,L-2,3);
    for(let k=0;k<7;k++){const hx=4+R()*(L-10),hy=11+R()*6;px(C[4],x+hx,y+hy,2+R()*3,1+R()*2);px(C[3],x+hx,y+hy-1,2,1);}
    px('#2a1208',x+22,y+10,1,10);if(!short)px('#2a1208',x+40,y+10,1,10);
    px('#c4ccd4',x+L-4,y+11,3,2);px('#8a1a1a',x+1,y+11,2,2);px('#454a52',x,y+20,6,2);px('#454a52',x+L-6,y+20,6,2);
    const wl=R()<.25;for(const wx of [8,L-18]){if(wl&&wx>10){px('#454a52',x+wx+2,y+22,8,3);continue;}px('#0e1014',x+wx,y+20,12,6);px('#1c2026',x+wx+1,y+21,10,4);px('#454a52',x+wx+4,y+22,4,2);}
    if(burnt){px('#ff8a3a',x+20,y+6,2,1);px('#5a5e64',x+30,y-4,3,3);}else if(R()<.5){px('#3f7a2a',x+30,y+22,1,3);px('#5aa83a',x+31,y+21,1,3);}});
  const cone=(x,y)=>M(x,14,()=>{const v=R();
    if(v<.35){shadow(x-2,y+11,16);px('#0e1014',x-1,y+3,14,8);px('#c0602e',x,y+4,12,6);px('#e8ece8',x+4,y+4,2,6);px('#e8ece8',x+8,y+4,2,6);px('#7a3a1c',x,y+9,12,1);px('#1c2026',x+12,y+3,3,8);return;}
    const s=v<.7?1:.75,o=(1-s)*7;
    shadow(x-1,y+13,16);px('#0e1014',x+4+o,y-1+o*2,6*s,2);px('#0e1014',x+1+o,y+1+o*2,12*s,13*s);
    px('#c0602e',x+5+o,y+o*2,4*s,3*s);px('#c0602e',x+3+o,y+3+o*1.6,8*s,4*s);px('#e8ece8',x+3+o,y+5+o*1.4,8*s,2*s);px('#c0602e',x+2+o,y+7+o*1.2,10*s,4*s);px('#e8ece8',x+2+o,y+8+o,10*s,1);
    px('#7a3a1c',x+2+o,y+3+o*1.5,1,8*s);px('#1c2026',x+o,y+11,14*s,3);px('#3a3f46',x+o,y+11,14*s,1);});
  const tire=(x,y)=>M(x,18,()=>{const v=R();
    if(v<.45){shadow(x+1,y+14,16);ell('#0e1014',x+8,y+8,8,7);ell('#1c2026',x+8,y+8,7,6);ell('#2a2e34',x+8,y+7,6,4);ell('#0e1014',x+8,y+8,3,2);for(let k=0;k<6;k++)px('#3a3f46',x+3+k*2,y+2,1,1);}
    else if(v<.85){shadow(x,y+13,20);ell('#0e1014',x+9,y+10,10,5);ell('#1c2026',x+9,y+9,9,4);ell('#2a2e34',x+9,y+9,7,3);ell('#0e1014',x+9,y+10,4,2);for(let k=0;k<5;k++)px('#3a3f46',x+3+k*3,y+6,1,1);}
    else{shadow(x+1,y+14,18);ell('#0e1014',x+6,y+9,6,7);ell('#1c2026',x+6,y+9,5,6);ell('#0e1014',x+6,y+9,2,3);ell('#0e1014',x+13,y+10,6,6);ell('#2a2e34',x+13,y+10,5,5);ell('#0e1014',x+13,y+10,2,2);}});
  const barrel=(x,y)=>M(x,22,()=>{const T=[['#a07a20','#e8c040','#6a4c10'],['#7a2a18','#b04a2a','#4a1a0e'],['#2e4058','#46607e','#1e2a3a']][R()*3|0],v=R();
    if(v<.6){shadow(x,y+18,16);px('#0e1014',x,y,14,19);px(T[0],x+1,y+1,12,17);px(T[1],x+3,y+1,4,17);px(T[2],x+11,y+1,2,17);
      px(T[2],x+1,y+5,12,1);px(T[2],x+1,y+13,12,1);if(T[0]==='#a07a20'){px('#14161a',x+4,y+7,6,5);px('#8ef04a',x+6,y+8,2,3);px('#8ef04a',x+5,y+9,4,1);}px('#7a3a1c',x+2,y+15,3,2);return;}
    shadow(x,y+18,24);px('#0e1014',x,y+6,20,13);px(T[0],x+1,y+7,18,11);px(T[1],x+1,y+8,18,3);px(T[2],x+1,y+15,18,2);px(T[2],x+6,y+7,1,11);px(T[2],x+13,y+7,1,11);
    ell('#0e1014',x+20,y+12,3,6);ell(T[2],x+20,y+12,2,5);
    if(T[0]==='#a07a20'){ell('#3f7a2a',x+26,y+17,6,2);px('#8ef04a',x+23,y+16,3,1);}else ell('rgba(14,10,8,.7)',x+26,y+17,6,2);});
  const skull=(x,y)=>M(x,22,()=>{px('#0e1014',x,y,10,9);px('#0e1014',x+2,y+9,6,2);px('#d8d0b8',x+1,y+1,8,7);px('#f0ead8',x+2,y+1,4,1);px('#a8a088',x+1,y+6,8,2);
    px('#1c1814',x+2,y+3,2,2);px('#1c1814',x+6,y+3,2,2);px('#1c1814',x+4,y+6,2,1);px('#d8d0b8',x+3,y+9,4,1);px('#1c1814',x+4,y+9,1,1);
    if(R()<.7){px('#0e1014',x+11,y+6,10,3);px('#d8d0b8',x+12,y+7,8,1);px('#f0ead8',x+12,y+6,2,1);px('#f0ead8',x+18,y+6,2,1);}
    if(R()<.4){ln2('#d8d0b8',x-6,y+10,x-1,y+6,1);px('#f0ead8',x-7,y+10,2,1);}});
  const hedge=(x,y)=>{const a=R()*Math.PI,cx=x+11,cy=y+10;shadow(x-2,y+20,26);
    const arms=[a,a+Math.PI/3,a+Math.PI*2/3];
    for(const t of arms)ln2('#0e1014',cx-Math.cos(t)*12,cy-Math.sin(t)*10,cx+Math.cos(t)*12,cy+Math.sin(t)*10,5);
    arms.forEach((t,k)=>{ln2(['#5a6068','#6e747c','#8a929a'][k],cx-Math.cos(t)*12,cy-Math.sin(t)*10,cx+Math.cos(t)*12,cy+Math.sin(t)*10,3);});
    ln2('#a8b0b8',cx-Math.cos(a)*11,cy-Math.sin(a)*9-1,cx+Math.cos(a)*11,cy+Math.sin(a)*9-1,1);if(R()<.6)px('#7a3a1c',cx+R()*8-4,cy+R()*6-3,3,2);};
  const block=(x,y)=>M(x,42,()=>{const v=R();
    if(v<.3){shadow(x+2,y+16,20);px('#0e1014',x,y,18,17);px('#7e8288',x+1,y+1,16,15);px('#a0a4aa',x+1,y+1,16,3);px('#5a5e64',x+1,y+13,16,3);px('#c0602e',x+4,y+6,4,4);px('#e8ece8',x+9,y+6,3,4);return;}
    const L=v<.65?40:26;shadow(x+2,y+16,L);px('#0e1014',x,y,L,17);px('#7e8288',x+1,y+1,L-2,15);px('#a0a4aa',x+1,y+1,L-2,3);px('#5a5e64',x+1,y+13,L-2,3);
    for(let k=0;k*7<L-8;k++){px('#c0602e',x+4+k*7,y+6,4,4);px('#e8ece8',x+8+k*7,y+6,3,4);}
    if(L<40){for(let j=0;j<17;j+=2)px('#0e1014',x+L-1+(j%4?1:-1),y+j,2,2);ln2('#7a3a1c',x+L,y+5,x+L+5,y+2,1);ln2('#7a3a1c',x+L,y+10,x+L+6,y+11,1);}
    px('#4a4e54',x+L-10,y+2,6,2);});
  const rubble=(x,y,w,h)=>{shadow(x-2,y+h,w+4);
    for(let i=0;i<w;i++){const hh=Math.max(1,Math.round(h*Math.sin(Math.PI*(i+.5)/w)*(.65+.35*R())));px('#0e1014',x+i,y+h-hh-1,1,1);px('#3a3e44',x+i,y+h-hh,1,hh);px('#5a5e64',x+i,y+h-hh,1,1);}
    for(let k=0;k<w*.9;k++){const i=R()*w,tp=h*Math.sin(Math.PI*i/w);px(['#6a6e74','#7a6a5a','#4a4e54','#8a8e94','#5a4a3a'][R()*5|0],x+i,y+h-R()*tp*.85-2,2+R()*3,2+R()*2);}
    if(R()<.6)ln2('#7a3a1c',x+w*R(),y+h*.35,x+w*R(),y+h*.35-6-R()*6,1);};
  const wall=(x,y,w,h)=>M(x,w,()=>{let tp=y+R()*h*.3;const tops=[];for(let i=0;i<w;i++){tp+=(R()-.5)*3;if(R()<.08)tp+=R()*8-4;tp=clamp(tp,y,y+h*.6);tops.push(tp);}
    shadow(x,y+h,w+3);
    for(let i=0;i<w;i++){const t=tops[i];px('#0e1014',x+i,t-1,1,1);px('#6e7278',x+i,t,1,y+h-t);px('#8a8e94',x+i,t,1,1);}
    px('#0e1014',x-1,tops[0],1,y+h-tops[0]);px('#0e1014',x+w,tops[w-1],1,y+h-tops[w-1]);
    for(let r=y+5;r<y+h;r+=6)for(let i=((r/6|0)%2)*5;i<w;i+=10)if(r>tops[i]+1)px('#4a4e54',x+i,r-5,1,5);
    for(let i=0;i<w;i++)px('#5a5e64',x+i,y+h-3,1,3);
    if(R()<.6){const gc=R()<.5?'#c0602e':'#46e0e8';ln2(gc,x+w*.2,y+h*.62,x+w*.45,y+h*.5,2);ln2(gc,x+w*.45,y+h*.5,x+w*.6,y+h*.66,2);}
    for(let k=0;k<3;k++){const i=R()*w|0;ln2('#7a3a1c',x+i,tops[i],x+i+R()*4-2,tops[i]-4-R()*6,1);}});
  const fence=(x,y,w)=>M(x,w,()=>{const lean=(R()-.5)*6,hx=x+w*(.3+R()*.4),hy=y+14+R()*8,torn=R()<.4;shadow(x,y+31,w);
    for(let yy=4;yy<30;yy++){const sh=lean*(30-yy)/30;for(let xx=3;xx<w-3;xx++){if((xx+yy)%6&&(xx-yy+300)%6)continue;if(hyp(x+xx-hx,(y+yy-hy)*1.3)<7)continue;if(torn&&xx>w*.75&&yy<18)continue;px('#6e747c',x+xx+sh,y+yy,1,1);}}
    ln2('#2a2e34',x+1,y+32,x+1+lean,y,3);if(!torn)ln2('#2a2e34',x+w-2,y+32,x+w-2+lean,y,3);else ln2('#2a2e34',x+w-2,y+32,x+w-2+lean*.4,y+14,3);
    ln2('#8a929a',x+lean,y+2,x+(torn?w*.75:w)+lean,y+2,1);});
  const shrub=(x,y)=>M(x,22,()=>{shadow(x+3,y+23,16);ln2('#2e1e12',x+11,y+24,x+11+R()*4-2,y+12,2);
    for(let k=0;k<6+R()*4;k++){const a=-Math.PI*(.1+.8*R()),L=6+R()*11,sx=x+11,sy=y+21-R()*8;ln2('#4a3222',sx,sy,sx+Math.cos(a)*L,sy+Math.sin(a)*L,1);}
    for(let k=0;k<8+R()*10;k++)px(R()<.5?'#3f7a2a':'#5aa83a',x+2+R()*18,y+2+R()*15,2,2);});
  const tires=(x,y)=>{const n=2+(R()<.4?1:0);for(let k=0;k<n;k++){const ox=R()*4-2;g.save();tireFlat(x+ox,y+16-k*7);g.restore();}};
  const tireFlat=(x,y)=>{shadow(x,y+9,20);ell('#0e1014',x+9,y+5,10,5);ell('#1c2026',x+9,y+4,9,4);ell('#2a2e34',x+9,y+4,7,3);ell('#0e1014',x+9,y+5,4,2);};
  const sign=(x,y)=>M(x,18,()=>{const v=R();
    if(v<.25){shadow(x-4,y+38,28);ln2('#3a3f46',x-4,y+36,x+22,y+34,2);px('#0e1014',x+16,y+28,14,10);px('#e8c040',x+17,y+29,12,8);px('#14161a',x+21,y+31,4,3);return;}
    const lean=(R()-.5)*12;shadow(x+4,y+39,8);ln2('#0e1014',x+8,y+40,x+8+lean,y+9,4);ln2('#6e747c',x+8,y+40,x+8+lean,y+9,2);
    const sx=x+lean;px('#0e1014',sx-1,y-1,18,12);px('#e8c040',sx,y,16,10);px('#14161a',sx+1,y+1,14,1);px('#14161a',sx+6,y+3,4,3);px('#14161a',sx+7,y+6,2,2);px('#14161a',sx+1,y+8,14,1);
    if(R()<.6)px('#7a3a1c',sx+11+R()*3,y+2+R()*4,2,2);});
  const bags=(x,y,w)=>{const rows=1+(R()*3|0);shadow(x,y+15,w);
    for(let r=0;r<rows;r++){const yy=y+8-r*7,off=(r%2)*4,ww=w-r*9;for(let i=0;i<ww-6;i+=9){px('#2e2618',x+off+i,yy,9,8);px('#8a7a5a',x+off+i+1,yy+1,7,6);px('#a8987a',x+off+i+2,yy+1,4,1);px('#6a5c44',x+off+i+1,yy+6,7,1);}}};
  const stakes=(x,y,w)=>M(x,w,()=>{const lean=3+R()*4;shadow(x,y+19,w);ln2('#3a2414',x,y+16,x+w,y+16,2);
    for(let i=0;i<w;i+=4+R()*4){const t=7+R()*9;ln2('#2a1a0e',x+i,y+18,x+i+lean,y+18-t,3);ln2('#8a6444',x+i+1,y+17,x+i+lean,y+18-t,1);}});
  // 小型杂物（低调、偏暗）
  const wire=(x,y)=>{const L=18+R()*22,ph=R()*6;let lx=x,ly=y;for(let i=0;i<=L;i++){const yy=y+Math.sin(i*.35+ph)*1.6;px(i%3===0?'#7a7e84':'#4e5258',x+i,yy,1,1);
      if(i%6===3){px('#6a6e74',x+i-1,yy-1,1,1);px('#6a6e74',x+i+1,yy+1,1,1);px('#6a6e74',x+i+1,yy-1,1,1);px('#6a6e74',x+i-1,yy+1,1,1);}}
    px('rgba(0,0,0,.25)',x+1,y+3,L,1);};
  const coil=(x,y)=>{const n=3+(R()*3|0);for(let k=0;k<n;k++){const cx=x+k*4,cy=y+(R()-.5);for(let a=0;a<12;a++){const t=a/12*6.283,xx=cx+Math.cos(t)*4,yy=cy+Math.sin(t)*2.6;
      if(R()<.85)px(Math.sin(t)<0?'#5a5e64':'#7e838a',xx,yy,1,1);if(a%4===1&&R()<.6)px('#8a9096',xx+(R()<.5?1:-1),yy-1,1,1);}}
    px('rgba(0,0,0,.22)',x-3,y+4,n*4+4,1);};
  const paper=(x,y)=>{const w=7+(R()*5|0),h=4+(R()*2|0),sk=R()<.5?1:-1,P0=R()<.5?'#8a8676':'#7a7668',P1='#5e5a4e';
    for(let j=0;j<h;j++)px(P0,x+(sk>0?j*.5:(h-j)*.5),y+j,w,1);
    for(let j=1;j<h-1;j+=1)if(R()<.8)px(P1,x+2+(sk>0?j*.5:(h-j)*.5),y+j,w-4-(R()*3|0),1);
    px('#9a9686',x+(sk>0?0:h*.5),y,w*.6,1);if(R()<.5)px('#4a463c',x+w*.5,y,1,h);px('rgba(0,0,0,.2)',x+1,y+h,w,1);};
  const can=(x,y)=>{const c=['#6a2a22','#3a4a5a','#5a5a2a','#4a4e54'][R()*4|0];px('#16181c',x,y,5,3);px(c,x+1,y,3,2);px('#8a8e94',x,y,1,2);px('rgba(0,0,0,.25)',x,y+3,5,1);};
  const brick=(x,y)=>{px('#2a1a14',x,y,6,4);px('#5a3226',x,y,5,3);px('#6e4030',x,y,5,1);if(R()<.5){px('#2a1a14',x+7,y+2,4,3);px('#4e2c22',x+7,y+2,3,2);}};
  const bone=(x,y)=>{const L=5+(R()*4|0);px('#7a7466',x+1,y+1,L,1);px('#8e887a',x,y,2,1);px('#8e887a',x,y+2,2,1);px('#8e887a',x+L,y,2,1);px('#8e887a',x+L,y+2,2,1);};
  const shell=(x,y)=>{for(let k=0;k<2+(R()*4|0);k++)px(R()<.5?'#7a6a34':'#5e522a',x+R()*8,y+R()*4,R()<.5?2:1,1);};
  const glass=(x,y)=>{const c=R()<.5?'#3e5a46':'#5a4a2a';for(let k=0;k<3+(R()*3|0);k++)px(c,x+R()*7,y+R()*3,1,1);px('#8a9a90',x+R()*6,y+R()*2,1,1);};
  const rag=(x,y)=>{const c=['#3a3028','#2e3238','#3e3424'][R()*3|0];for(let j=0;j<4;j++)px(c,x+(R()*2|0),y+j,5+(R()*4|0),1);px('#1c1a16',x+2,y+1,2,1);};
  return{px,ell,ln2,car,cone,tire,barrel,skull,hedge,block,rubble,wall,fence,shrub,tires,sign,bags,stakes,wire,coil,paper,can,brick,bone,shell,glass,rag};
}
function paintBG(){
  BG=newC(Math.round(W*Z),Math.round(H*Z));FG=newC(BG.width,BG.height);
  const b=BG.getContext('2d'),R=()=>Math.random(),kb=kit(b,R),{px,ell}=kb,PL=newC(BG.width,BG.height),pl=PL.getContext('2d'),k=kit(pl,R);
  const q=v=>Math.round(v*Z),FX=q(FENCE_X),WW=q(WALL_W),FT=q(FIELD_T),FB=q(FIELD_B),BT=q(BAR_T),WF=q(W),HF=q(H),LN=LANE*Z,HH=q(HUD_H);
  // 天空
  const sky=['#1a0a06','#240f08','#2e140a','#3a1a0c','#46200f','#522812','#5e3016'];
  for(let i=0;i<7;i++)px(sky[i],0,i*6,WF,6);
  [[18,'#7a3418'],[14,'#c0602e'],[10,'#e07a3a'],[6,'#f0a050'],[3,'#fff0a0']].forEach(([r,c])=>ell(c,Math.round(WF*.82),20,r,r));
  for(let x=0;x<WF;){const w=16+(R()*40|0),h=12+(R()*24|0);px('#2e160c',x,HH-h,w,h);x+=w+(R()*6|0);}
  for(let x=0;x<WF;){const w=20+(R()*50|0),h=8+(R()*26|0),top=HH-h;
    px('#120a08',x,top,w,h);px('#1c100c',x,top,3,h);
    for(let i=0;i<6;i++)px('#120a08',x+(R()*w|0),top-1-(R()*8|0),3,8);
    for(let i=0;i<5;i++)if(R()<.5)px(R()<.75?'#e89040':'#46e0e8',x+3+(R()*(w-6)|0),top+4+(R()*Math.max(1,h-8)|0),2,3);
    x+=w+(R()*6|0);}
  // 公路底色：均匀噪点 + 不规则斑块（无横纹）
  const rx=FX+WW,rw=WF-rx,rh=FB-FT;
  PF_roadNoise(b,rx,FT,rw,rh);

  // 少量积沙（只在路边）
  for(let i=0;i<Math.round(70*AR);i++){const x=rx+R()*rw,y=R()<.5?FT+R()*rh*.12:FB-R()*rh*.12,r=8+R()*20,ry=r*.4;
    for(let j=-ry;j<=ry;j++){const w=r*Math.sqrt(1-(j*j)/(ry*ry));for(let xx=-w;xx<=w;xx++){const t=hyp(xx/r,j/ry);if(R()<(1-t)*.9)px('rgba(150,120,86,.28)',x+xx,y+j);}}}
  // 车道虚线
  for(let i=1;i<5;i++){const y=FT+i*LN;for(let x=rx+20;x<WF;x+=56){if(R()<.15)continue;
    for(let kk=0;kk<28;kk++)for(let j=0;j<4;j++){if(R()<.18)continue;px(j===0?'#b0a040':j===3?'#6a5c24':'#8a7a30',x+kk,y-2+j,1,1);}}}
  // 裂缝
  for(let i=0;i<Math.round(170*AR);i++){let x=rx+8+R()*(rw-8),y=FT+R()*rh,dir=R()*6.28;const n=20+R()*60;
    for(let kk=0;kk<n;kk++){px('#1e2125',x,y,1,1);if(R()<.25)px('#3a3e44',x+1,y+1,1,1);
      if(R()<.06)dir+=R()-.5;x+=Math.cos(dir)+(R()-.5)*1.2;y+=Math.sin(dir)+(R()-.5)*1.2;
      if(R()<.02){px('#3f7a2a',x,y-3,1,3);px('#5aa83a',x+1,y-4,1,3);px('#8ef04a',x+1,y-4,1,1);}}}
  // 边缘偏重的随机纵坐标：越靠近路中间越少
  const pickY=(m,pw=.45)=>{const s=Math.pow(R(),pw),f=R()<.5?.5-.5*s:.5+.5*s;return FT+m+f*(rh-2*m);};
  const pickX=()=>rx+40+R()*(rw-100);
  // 路面道具：越靠近路中间保留越少（中间约 1/5，边缘全保留，总量约减半）
  const keepY=y=>{const c=1-Math.abs((y-FT)/rh-.5)*2;return R()<1-.8*Math.pow(clamp(c,0,1),.9);};
  // 井盖、坑洞
  for(let i=0;i<Math.round(5*AR);i++){const x=pickX(),y=pickY(30,.8);ell('#1a1c20',x,y,13,7);ell('#3a3e44',x,y,11,6);
    for(let kk=-8;kk<=8;kk+=4)px('#26292e',x+kk,y-4,2,9);px('#5a5e64',x-10,y-6,20,1);}
  for(let i=0;i<Math.round(16*AR);i++){const x=pickX(),y=pickY(26,.6),ex=10+(R()*12|0),ey=4+(R()*4|0);
    ell('#16181c',x,y,ex,ey);ell('#22252a',x,y+1,ex-2,ey-1);ell('#2a3a44',x,y+1,ex-4,Math.max(1,ey-2));px('#6a8a9a',x-3,y,4,1);px('#6a6e74',x-ex+2,y+ey+1,ex*2-4,1);}
  // 焦痕
  for(let i=0;i<Math.round(12*AR);i++){const x=pickX(),y=pickY(40,.7);for(let kk=0;kk<90;kk++)px('rgba(8,6,4,.25)',x+(R()*60-30),y+(R()*24-12),2+R()*3,2);}
  // 路面道具（靠边多、中间少）
  // 立体道具：各自画到独立小画布，战斗中与角色一起按脚底 y 排序，保证前后遮挡正确
  PROPS=[];
  const prop=(fn,x,top,base)=>{const x0=Math.floor(x)-16,y0=Math.floor(top)-14,c=newC(96,72),g=c.getContext('2d');g.translate(-x0,-y0);fn(kit(g,R));outline(c,2,110);PF_seal(c);PROPS.push({c,x:x0/Z,y:y0/Z,by:base/Z,prop:true});};
  for(let i=0;i<Math.round(5*AR);i++){const yy=pickY(30);if(keepY(yy)){const x=pickX();prop(K=>K.block(x,yy-10),x,yy-10,yy+5);}}
  for(let i=0;i<Math.round(7*AR);i++){const yy=pickY(30);if(keepY(yy)){const x=pickX();prop(K=>K.hedge(x,yy-12),x,yy-12,yy+6);}}
  for(let i=0;i<Math.round(16*AR);i++){const yy=pickY(24);if(keepY(yy)){const x=pickX();prop(K=>K.cone(x,yy-8),x,yy-8,yy+4);}}
  for(let i=0;i<Math.round(12*AR);i++){const yy=pickY(24);if(keepY(yy)){const x=pickX();prop(K=>K.tire(x,yy-8),x,yy-8,yy+5);}}
  for(let i=0;i<Math.round(9*AR);i++){const yy=pickY(26);if(keepY(yy)){const x=pickX();prop(K=>K.barrel(x,yy-10),x,yy-10,yy+7);}}
  for(let i=0;i<Math.round(14*AR);i++){const yy=pickY(20);if(keepY(yy))k.skull(pickX(),yy-5);}
  for(let i=0;i<Math.round(8*AR);i++){const yy=pickY(24);if(keepY(yy)){const x=pickX(),w=18+R()*16,h=6+R()*6;prop(K=>K.rubble(x,yy-8,w,h),x,yy-8,yy-8+h);}}
  for(let i=0;i<Math.round(3*AR);i++){const yy=pickY(30);if(keepY(yy)){const x=pickX(),w=24+R()*14;prop(K=>K.stakes(x,yy-12,w),x,yy-12,yy+6);}}
  {const SM=[['wire',10],['coil',6],['paper',16],['can',10],['brick',8],['bone',7],['shell',14],['glass',10],['rag',7]];
    for(const [nm,n] of SM)for(let i=0;i<Math.round(n*AR);i++){const yy=pickY(10,.75);k[nm](pickX()-20+R()*40,yy);}}
  for(let i=0;i<Math.round(700*AR);i++){const y=pickY(2,.35);px(R()<.5?'#7a6a5a':'#5a5e64',rx+R()*rw,y,R()<.3?2:1,R()<.3?2:1);}
  // 上边缘遮挡带（角色永远在它们前面）
  const EDGE=[['rubble',44,16],['wall',52,30],['fence',56,32],['shrub',22,24],['tires',18,24],['barrel',16,21],['bags',40,16],['block',42,19],['car',60,29],['sign',16,40],['hedge',24,26],['stakes',36,20]];
  const put=(K2,it,x,base)=>{const [nm,w,h]=it;const y=base-h;
    if(nm==='rubble')K2.rubble(x,base-14-R()*6,w*(.7+R()*.5),14+R()*6);else if(nm==='wall')K2.wall(x,base-22-R()*12,w*(.7+R()*.6)|0,22+R()*12|0);
    else if(nm==='fence')K2.fence(x,y,w*(.7+R()*.5)|0);else if(nm==='bags'||nm==='stakes')K2[nm](x,y,w);else if(nm==='car')K2.car(x,y,R()<.5,R()<.6);else K2[nm](x,y);return w;};
  pl.save();pl.beginPath();pl.rect(rx,FT,rw,rh);pl.clip();
  for(let pass=0;pass<2;pass++)for(let x=rx+4+pass*20;x<WF;){const it=EDGE[(R()*EDGE.length)|0];x+=put(k,it,x,FT+4+pass*10+R()*8)*(.7+R()*.5)+R()*16;}
  pl.restore();outline(PL,2,110);b.drawImage(PL,0,0);
  // 内院钢板
  px('#1a2026',0,FT,FX,FB-FT);
  for(let y=FT;y<FB;y+=68)for(let x=0;x<FX;x+=88){
    px('#232a31',x+2,y+2,84,64);px('#2e363e',x+2,y+2,84,2);px('#161a1f',x+2,y+64,84,2);px('#1c2228',x+84,y+2,2,64);
    for(let j=0;j<4;j++)for(let kk=0;kk<7;kk++){const tx=x+8+kk*11,ty=y+12+j*14;px('#2c343c',tx+((j%2)?3:0),ty,6,2);px('#353e47',tx+((j%2)?3:0),ty,6,1);}
    for(const [cx2,cy2] of [[6,6],[80,6],[6,60],[80,60]]){px('#0e1014',x+cx2-1,y+cy2-1,4,4);px('#5a626c',x+cx2,y+cy2,2,2);px('#8a929a',x+cx2,y+cy2,1,1);}
    if(R()<.45){px('#4a2a18',x+10+R()*50,y+10+R()*40,8+R()*14,4+R()*8);px('#6a3a20',x+14+R()*44,y+14+R()*36,4,2);}}
  for(let x=0;x<FX;x+=16){for(let kk=0;kk<8;kk++)px(((x/16|0)%2)?'#14161a':'#e8c040',x+kk,FT+4,1,6);for(let kk=8;kk<16;kk++)px(((x/16|0)%2)?'#e8c040':'#14161a',x+kk,FT+4,1,6);}
  // 营房地基
  for(let r=0;r<ROWS;r++)for(let c=0;c<COLS;c++){const x=Math.round(GX[c]*Z),y=Math.round(CY(r)*Z),s=Math.round(CS*Z);
    px('#0e1216',x-4,y-4,s+8,s+8);px('#161b20',x,y,s,s);px('#1c2228',x+2,y+2,s-4,s-4);
    for(let kk=6;kk<s;kk+=12){px('#20272e',x+2,y+kk,s-4,1);px('#20272e',x+kk,y+2,1,s-4);}
    px('#24303a',x+s/2-6,y+s/2-1,12,2);px('#24303a',x+s/2-1,y+s/2-6,2,12);
    const Y='#a07a20',Yh='#e8c040';
    for(const [qx,qy,sx,sy] of [[x-4,y-4,1,1],[x+s+3,y-4,-1,1],[x-4,y+s+3,1,-1],[x+s+3,y+s+3,-1,-1]]){
      px(Y,sx>0?qx:qx-11,qy<y?qy:qy-3,12,4);px(Y,qx<x?qx:qx-3,sy>0?qy:qy-11,4,12);px(Yh,sx>0?qx:qx-11,qy<y?qy:qy-3,12,1);}}
  // 壁垒
  px('#05080a',FX-4,FT,WW+8,FB-FT);
  for(let y=FT;y<FB;y+=12){const rust=R()<.12;px(rust?'#6a3a20':'#454a52',FX,y,WW,10);px(rust?'#8a4e28':'#5a6068',FX,y,WW,2);px('#2a2e34',FX,y+10,WW,2);px('#8a929a',FX+3,y+4,2,2);px('#8a929a',FX+WW-5,y+4,2,2);px('#33383e',FX+WW/2,y+2,1,8);if(!rust&&R()<.15)px('#6a3a20',FX+4+R()*(WW-10),y+3,4,3);}
  for(let i=0;i<5;i++){const y0=q(FIELD_T+i*LANE+22.5);for(let kk=0;kk<60;kk++)for(let j=0;j<WW-8;j++)px(((j+kk)>>2)%2?'#e8c040':'#14161a',FX+4+j,y0+kk,1,1);
    px('#8a929a',FX+2,y0-4,WW-4,2);px('#8a929a',FX+2,y0+60,WW-4,2);}
  // 壁垒外侧凸出的立柱、尖刺、铁丝：画进单独的透明图层，绘制时放在围墙投影之上，不被阴影盖住
  const wallParts=px=>{
  for(let i=0;i<=5;i++){const y=q(FIELD_T+i*LANE-8);
    px('#05080a',FX-8,y,WW+16,32);px('#6e747c',FX-6,y+2,WW+12,28);px('#9aa2aa',FX-6,y+2,WW+12,3);px('#454a52',FX-6,y+26,WW+12,4);
    px('#5a6068',FX-6,y+8,2,16);px('#5a6068',FX+WW+4,y+8,2,16);
    px('#0e1014',FX+6,y+10,16,10);px('#8a5a1a',FX+8,y+12,12,6);px('#e8a040',FX+8,y+12,12,3);px('#fff0c0',FX+10,y+12,4,1);}
  for(let y=FT+8;y<FB;y+=24){const ly=(y-FT)%LN;if(ly<LN*.14||ly>LN*.88)continue;
    px('#05080a',FX+WW,y,16,8);px('#8a929a',FX+WW,y+2,12,4);px('#c4ccd4',FX+WW,y+2,12,1);px('#e8ece8',FX+WW+12,y+3,4,2);}
  for(let y=FT+4;y<FB-4;y++){const x=FX+WW+24+Math.round(5*Math.sin(y*.45));px('#4a5058',x,y,1,1);if(y%9===0)px('#8a929a',x-1,y,3,1);}
  };
  wallParts(px);
  WALLOV=newC(WW+40,HF);{const wo=WALLOV.getContext('2d');wo.translate(-(FX-8),0);wallParts(kit(wo,R).px);}PF_seal(WALLOV);
  // 底栏
  px('#05080a',0,FB,WF,HF-FB);px('#141920',0,BT,WF,HF-BT);px('#2e3640',0,BT,WF,2);
  for(let x=0;x<WF;x+=24)px((x/24|0)%2?'#14161a':'#a07a20',x,FB,24,4);
  for(let x=8;x<WF;x+=80){px('#2e3640',x,HF-10,4,4);px('#46505a',x,HF-10,2,2);}
  // 前景：下边缘遮挡带（画在角色之上）
  const f=FG.getContext('2d'),FP=newC(FG.width,FG.height),fp=FP.getContext('2d'),k2=kit(fp,R);
  fp.save();fp.beginPath();fp.rect(rx,FT,rw,FB-FT+2);fp.clip();
  for(let pass=0;pass<2;pass++)for(let x=rx+4+pass*24;x<WF;){const it=EDGE[(R()*EDGE.length)|0];x+=put(k2,it,x,FB+10-pass*6-R()*4)*(.75+R()*.5)+R()*22;}
  fp.restore();outline(FP,2,110);f.drawImage(FP,0,0);
}

// ====== 主菜单插画（分层绘制 + 动画：星光、烟柱、腐鸦、探照灯、尸潮行进、守卫待机与射击、尾气、旗帜、飘灰）======
let MB=null,MW=null,MF=null;
const MN={t:0,last:0,stars:[],smoke:[],crows:[],horde:[],heroes:[],shots:[],puffs:[],ash:[],fire:1.2};
const MTINT=new Map(),mtint=c=>{if(!MTINT.has(c))MTINT.set(c,tint(c,'#140a12'));return MTINT.get(c);};
function paintMenu(){
  MB=newC(BG.width,BG.height);MW=newC(BG.width,BG.height);MF=newC(BG.width,BG.height);
  const R=()=>Math.random(),WF=MB.width,HF=MB.height,hz=Math.round(HF*.6),gy=hz+12;
  {const g=MB.getContext('2d'),k=kit(g,R),{px,ell}=k;g.imageSmoothingEnabled=false;
    PF_menuSky(g,WF,HF,hz);

    for(let i=0;i<240;i++)px(R()<.5?'#8a84a8':'#5a5478',R()*WF,R()*hz*.55,1,1);
    for(let i=0;i<60;i++)MN.stars.push({x:R()*WF,y:R()*hz*.5,p:R()*6.28,s:R()<.2?2:1});
    const mx=Math.round(WF*.5),my=Math.round(HF*.2);
    for(let r=120;r>62;r-=5){g.fillStyle='rgba(255,196,140,.025)';g.beginPath();g.arc(mx,my,r,0,6.29);g.fill();}
    ell('#d8c8a8',mx,my,60,60);ell('#ecdcbc',mx-5,my-5,50,50);ell('#f8ecd2',mx-10,my-10,34,34);
    for(const [a,b2,r] of [[-22,-8,10],[16,14,14],[-6,26,7],[26,-22,8],[-32,18,6],[6,-30,5]]){ell('#cdbd98',mx+a,my+b2,r,r);ell('#c2b28c',mx+a+2,my+b2+2,Math.max(1,r-3),Math.max(1,r-3));}
    const city=(base,col,hMin,hMax,win)=>{for(let x=-10;x<WF;){const w=18+(R()*48|0),h=hMin+R()*(hMax-hMin),top=base-h;px(col,x,top,w,h+4);
        if(R()<.4)for(let j=0;j<7;j++)px(col,x+R()*w,top-R()*16,3,16);
        if(R()<.12){px(col,x+w/2,top-34,3,34);px(col,x+w/2-16,top-34,34,3);k.ln2(col,x+w/2+16,top-32,x+w/2+16,top-14,1);}
        if(win)for(let j=0;j<w*h/160;j++)if(R()<.3)px(R()<.8?'#e89040':'#ffd070',x+3+R()*(w-6),top+4+R()*(h-8),2,2);
        x+=w+(R()*6|0);}};
    city(hz+4,'#3e2030',50,160,false);
    for(let x=0;x<WF*.42;x++){const y=hz-46+Math.sin(x/70)*3;px('#28141e',x,y,1,9);}
    for(let x=40;x<WF*.4;x+=90)px('#28141e',x,hz-40,8,44);for(let j=0;j<5;j++)k.ln2('#28141e',WF*.42,hz-44+j*2,WF*.42+6+j*3,hz-50-j*4,1);
    city(hz+8,'#26141e',34,120,false);city(hz+12,'#140a10',22,84,true);
    for(let i=0;i<2600;i++)px(R()<.5?'#2e1e16':'#140c08',R()*WF,gy+R()*(HF-gy),R()<.3?2:1,1);
    for(let y=gy;y<HF;y++){const t=(y-gy)/(HF-gy),w=20+t*WF*.5,cx=WF*.56-t*WF*.08;px('rgba(60,56,58,.55)',cx-w/2,y,w,1);if((y>>3)%3===0&&t>.1)px('rgba(200,180,110,.35)',cx-2,y,4+t*4,1);}
  }
  for(const sx of [WF*.16,WF*.8,WF*.64])MN.smoke.push({x:sx,base:hz,ps:Array.from({length:60},(_,i)=>({t:i/60,o:R()*6}))});
  const mx=WF*.5,my=HF*.2;
  for(let i=0;i<7;i++)MN.crows.push({x:mx-160+R()*360,y:my-40+R()*140,s:1+R()*.6,v:14+R()*16,p:R()*4});
  MN.boss={x:WF*.84,y:gy+70,s:1.6};
  const horde=['rat','rat','rat','runner','crawler','beetle','rat','spitter','brute','runner'];
  for(let row=0;row<9;row++){const y=gy+20+row*row*4.2,s=.9+row*.28,dk=Math.max(.15,.78-row*.07);
    for(let n=0;n<Math.round((7+row)*WF/1280);n++)MN.horde.push({key:horde[R()*horde.length|0],x:WF*.58+R()*WF*.44,y:y+R()*6,s,dk,p:R()*10,hf:0});}
  MN.horde.sort((a,b)=>a.y-b.y);
  const wx=WF*.26,wy=gy+40,tx=wx-70;MN.wx=wx;MN.wy=wy;MN.tx=tx;
  {const g=MW.getContext('2d'),k=kit(g,R),{px}=k;
    px('#0a0c0e',0,wy-6,wx+6,HF-wy+6);
    for(let y=wy;y<HF;y+=14){px('#3a3f46',0,y,wx,12);px('#4e545c',0,y,wx,2);px('#22262c',0,y+12,wx,2);for(let x=8;x<wx;x+=26)px('#8a929a',x,y+5,2,2);if(R()<.3)px('#6a3a20',R()*wx,y+3,10,5);}
    for(let x=0;x<wx;x+=16)px((x/16|0)%2?'#14161a':'#e8c040',x,wy,16,5);
    for(let x=4;x<wx;x+=12){px('#2e2618',x,wy-10,11,9);px('#8a7a5a',x+1,wy-9,9,6);px('#a8987a',x+2,wy-9,5,1);}
    px('#14161a',tx,wy-150,46,150);px('#3a3f46',tx+3,wy-146,40,146);for(let y=wy-140;y<wy;y+=18)k.ln2('#22262c',tx+4,y,tx+42,y+16,2);
    px('#14161a',tx-8,wy-166,62,18);px('#5a6068',tx-6,wy-164,58,14);px('#8a929a',tx-6,wy-164,58,2);px('#14161a',tx+12,wy-160,22,8);
    px('#9aa2aa',tx+20,wy-200,2,36);
  }
  MN.heroes=[{key:'chick3',x:wx-200,y:wy-8,s:3,p:0},{key:'goose3',x:wx-120,y:wy-8,s:3,p:1.3},{key:'rabbit3',x:wx-40,y:wy-8,s:3,p:2.1,gun:true},
    {key:'cow3',x:wx+90,y:HF-40,s:3,p:.4,car:true},{key:'chick2',x:wx+30,y:HF-30,s:2.6,p:2.7},{key:'rabbit2',x:wx+170,y:HF-22,s:2.6,p:3.3}];
  {const g=MF.getContext('2d'),k=kit(g,R);for(let x=0;x<WF;x+=60+R()*80){g.save();g.globalAlpha=.85;k.rubble(x,HF-22,50+R()*40,14+R()*10);g.restore();}
    const vg=g.createRadialGradient(WF/2,HF*.45,HF*.25,WF/2,HF*.5,WF*.75);vg.addColorStop(0,'rgba(0,0,0,0)');vg.addColorStop(1,'rgba(0,0,0,.55)');g.fillStyle=vg;g.fillRect(0,0,WF,HF);}
  for(let i=0;i<70;i++)MN.ash.push({x:R()*WF,y:R()*HF,v:8+R()*20,s:R()<.3?2:1});
}
const MWH=new Map(),mwhite=c=>{if(!MWH.has(c))MWH.set(c,whiteOf(c));return MWH.get(c);};
function menuSpr(g,key,x,y,s,flip,dark,fr,fi,white){const SP=SPR[key],arr=SP[fr],f=arr[((fi%arr.length)+arr.length)%arr.length],b=f.c,rr=b.r||1,c=hiOf(b,Math.max(1,2/rr));
  g.save();g.translate(Math.round(x),Math.round(y));if(flip)g.scale(-1,1);const X=-SP.ax*s,Y=-SP.ay*s,w=b.width/rr*s,h=b.height/rr*s;
  g.drawImage(white?mwhite(c):c,X,Y,w,h);if(dark>0){g.globalAlpha=dark;g.drawImage(mtint(c),X,Y,w,h);}g.restore();}
function drawMenu(){
  const now=PF_now()/1000,dt=MN.last?clamp(now-MN.last,0,.05):0;MN.last=now;MN.t+=dt;const t=MN.t,g=ctx,WF=MB.width,HF=MB.height;
  g.save();g.scale(W/WF,H/HF);g.drawImage(MB,0,0,WF,HF);
  for(const s of MN.stars){const a=.35+.65*Math.max(0,Math.sin(t*1.8+s.p));g.fillStyle=`rgba(255,248,224,${a.toFixed(2)})`;g.fillRect(Math.round(s.x),Math.round(s.y),s.s,s.s);}
  for(const sm of MN.smoke)for(const q of sm.ps){q.t+=dt*.04;if(q.t>1)q.t-=1;const tt=q.t,x=sm.x+Math.sin(tt*7+q.o)*18*tt-14*tt,y=sm.base-tt*sm.base*.9;
    g.fillStyle=`rgba(24,18,24,${(.42*(1-tt)).toFixed(3)})`;g.fillRect(Math.round(x),Math.round(y),Math.round(8+tt*36),Math.round(6+tt*8));}
  const tx=MN.tx,wy=MN.wy,lx=tx+23,ly=wy-156,sw=Math.sin(t*.45)*.5;
  g.fillStyle='rgba(255,214,140,.07)';g.beginPath();g.moveTo(lx,ly);g.lineTo(lx+Math.cos(-.35+sw)*900,ly+Math.sin(-.35+sw)*900);g.lineTo(lx+Math.cos(-.12+sw)*900,ly+Math.sin(-.12+sw)*900);g.closePath();g.fill();
  for(const c of MN.crows){c.x-=c.v*dt;if(c.x<-60){c.x=WF+60;c.y=HF*.06+Math.random()*HF*.32;}menuSpr(g,'crow',c.x,c.y+Math.sin(t*2+c.p)*4,c.s,true,.82,'idle',(t*9+c.p)|0);}
  const B=MN.boss;menuSpr(g,'king',B.x,B.y,B.s,true,.62,'walk',(t*2.2)|0);
  for(const h of MN.horde){h.hf=Math.max(0,h.hf-dt);const A=ANIM[h.key];menuSpr(g,h.key,h.x+Math.sin(t*.7+h.p)*3*h.s,h.y,h.s,true,h.dk,A.hover?'idle':'walk',(t*(A.hover?8:5)+h.p)|0,h.hf>0);}
  g.drawImage(MW,0,0,WF,HF);
  const fl=Math.sin(t*9)*.5+.5;g.fillStyle='#ffd070';g.fillRect(tx+14,wy-158,18,4);g.fillStyle=`rgba(255,220,140,${(.15+.1*fl).toFixed(2)})`;g.fillRect(tx-4,wy-166,54,20);
  for(let k=0;k<4;k++){const wv=Math.round(Math.sin(t*6-k*.9)*2);g.fillStyle=k%2?'#a84a1e':'#c0602e';g.fillRect(tx+22+k*5,wy-200+wv,5,12);}
  MN.fire-=dt;
  for(const h of MN.heroes){let fr='idle',fi=(t*3+h.p)|0;
    if(h.gun){if(MN.fire<=0){MN.fire=.9+Math.random()*.9;h.ft=.3;const tg=MN.horde[(MN.horde.length*.4+Math.random()*MN.horde.length*.6)|0];
        MN.shots.push({x:h.x+62,y:h.y-48,tx:tg.x,ty:tg.y-18*tg.s,tg,k:0});}
      if(h.ft>0){h.ft-=dt;fr='atk';fi=((.3-h.ft)/.3*4)|0;g.fillStyle='rgba(255,200,90,.5)';g.fillRect(h.x+56,h.y-54,14,12);g.fillStyle='#fff0a0';g.fillRect(h.x+60,h.y-51,7,6);}}
    if(h.car&&Math.random()<dt*6)MN.puffs.push({x:h.x-(Math.random()<.5?78:66),y:h.y-(Math.random()<.5?120:111),l:1});
    menuSpr(g,h.key,h.x,h.y,h.s,false,h.y>MN.wy?.12:0,fr,fi);}
  for(const s of MN.shots){s.k+=dt*2.6;const k=Math.min(1,s.k),x=s.x+(s.tx-s.x)*k,y=s.y+(s.ty-s.y)*k;
    g.fillStyle='rgba(255,210,110,.5)';g.fillRect(Math.round(x-6),Math.round(y-1),8,3);g.fillStyle='#fff6d0';g.fillRect(Math.round(x),Math.round(y-1),3,2);
    if(s.k>=1){s.dead=true;s.tg.hf=.12;for(let i=0;i<6;i++)MN.puffs.push({x:s.tx+Math.random()*10-5,y:s.ty+Math.random()*10-5,l:.4,spark:true});}}
  MN.shots=MN.shots.filter(s=>!s.dead);
  for(const q of MN.puffs){q.l-=dt*(q.spark?2.5:.9);if(q.spark){g.fillStyle='#ffd070';g.fillRect(Math.round(q.x),Math.round(q.y),2,2);q.y-=dt*20;}
    else{q.y-=dt*26;q.x-=dt*8;const s=Math.round(6+(1-q.l)*16);g.fillStyle=`rgba(80,84,90,${(q.l*.5).toFixed(2)})`;g.fillRect(Math.round(q.x-s/2),Math.round(q.y-s/2),s,s);}}
  MN.puffs=MN.puffs.filter(q=>q.l>0);
  g.drawImage(MF,0,0,WF,HF);
  for(const a of MN.ash){a.x-=a.v*dt*.6;a.y+=a.v*dt*.35;if(a.x<0)a.x=WF;if(a.y>HF)a.y=0;g.fillStyle='rgba(220,200,180,.45)';g.fillRect(Math.round(a.x),Math.round(a.y),a.s,a.s);}
  g.restore();
}

// ====== 绘制 ======
// Boss 来袭警告：Boss 出场前 5 秒
const WARN_LEAD=5;
function bossWarnType(){for(let i=G.evI;i<G.events.length;i++){const ev=G.events[i];if(ENEMY[ev.type].boss)return ev.type;}return 'king';}
function bossWarnT(){let best=-1;for(let i=G.evI;i<G.events.length;i++){const ev=G.events[i];if(ENEMY[ev.type].boss){const dt=ev.t-G.t;if(dt<=WARN_LEAD+.01&&dt>-.6)best=WARN_LEAD-dt;break;}}return best;}
function drawBossWarn(){const w=bossWarnT();if(w<0)return;
  const fin=Math.min(1,w/.35),fout=w>WARN_LEAD?Math.max(0,1-(w-WARN_LEAD)/.6):1,a=fin*fout,bl=.5+.5*Math.sin(w*Math.PI*3);
  // 屏幕四周红色脉冲
  for(let k=0;k<6;k++){const al=(.32-k*.05)*a*(.45+.55*bl);if(al<=0)continue;ctx.fillStyle=`rgba(255,30,20,${al.toFixed(3)})`;const d=k*7;
    ctx.fillRect(0,d,W,7);ctx.fillRect(0,H-d-7,W,7);ctx.fillRect(d,0,7,H);ctx.fillRect(W-d-7,0,7,H);}
  // 中央警戒带
  const cy=H*.45,bh=78*fin*fout,top=cy-bh/2;if(bh<2)return;
  ctx.save();ctx.beginPath();ctx.rect(0,top,W,bh);ctx.clip();
  P(`rgba(10,2,2,${(.82*a).toFixed(2)})`,0,top,W,bh);
  const off=(w*60)%40;ctx.fillStyle=`rgba(255,200,40,${(.9*a).toFixed(2)})`;
  for(let x=-60+off;x<W+40;x+=40){for(const yy of [top,top+bh-9]){ctx.beginPath();ctx.moveTo(x,yy+9);ctx.lineTo(x+9,yy);ctx.lineTo(x+29,yy);ctx.lineTo(x+20,yy+9);ctx.closePath();ctx.fill();}}
  P(`rgba(255,40,30,${(.9*a).toFixed(2)})`,0,top+9,W,2);P(`rgba(255,40,30,${(.9*a).toFixed(2)})`,0,top+bh-11,W,2);
  ctx.globalAlpha=a*(.35+.65*bl);PF_letterSpacing(ctx,10);txt('WARNING',W/2+5,cy-8,'#ff3a2a',46,'center');PF_letterSpacing(ctx,0);
  ctx.globalAlpha=a;txt(`${ENEMY[bossWarnType()].name} 正在逼近`,W/2,cy+24,'#ffd0a0',16,'center');
  ctx.globalAlpha=1;ctx.restore();}
function txt(s,x,y,col='#e6eef0',size=14,align='left'){ctx.font=`${size}px ${FONT}`;ctx.textAlign=align;ctx.textBaseline='middle';
  ctx.fillStyle='#05080a';ctx.fillText(s,x+1,y+1);ctx.fillStyle=col;ctx.fillText(s,x,y);}
function box(b,fill,on){const x=b.x,y=b.y,w=b.w,h=b.h;P('#05080a',x,y,w,h);P(fill,x+2,y+2,w-4,h-4);
  P('rgba(255,255,255,.12)',x+2,y+2,w-4,2);P('rgba(255,255,255,.05)',x+2,y+4,1,h-8);P('rgba(0,0,0,.34)',x+2,y+h-5,w-4,3);P('rgba(0,0,0,.18)',x+w-3,y+4,1,h-8);
  if(h>30){for(const [rx,ry] of [[x+4,y+5],[x+w-6,y+5],[x+4,y+h-8],[x+w-6,y+h-8]]){P('#0b0e12',rx,ry,2,2);P('#4a545e',rx,ry,1,1);}}
  if(on){P('rgba(70,224,232,.10)',x+2,y+2,w-4,h-4);P('#46e0e8',x,y,3,h);P('#46e0e8',x+w-3,y,3,h);P('#46e0e8',x+3,y,w-6,1);P('rgba(70,224,232,.45)',x+3,y+h-1,w-6,1);}}
const P=(c,x,y,w=1,h=1)=>{ctx.fillStyle=c;ctx.fillRect(x,y,w,h);};
const MUTO=[[-1.5,0],[1.5,0],[0,-1.5],[0,1.5]];
const DBN=600,DB=Array.from({length:DBN},()=>[]);   // 绘制深度桶（按 y 取整）
function drawSpr(img,x,y,flip,ax,ay,k=K){
  const rr=img.r||1,w=img.width*k/rr,h=img.height*k/rr;x=Math.round(x*2)/2;y=Math.round(y*2)/2;
  if(flip)ctx.drawImageFlip(img,x+ax*k-w,y-ay*k,w,h);
  else ctx.drawImage(img,x-ax*k,y-ay*k,w,h);
}
// 4/5 级沿用 3 级的造型，右上角用金色星标区分
const STAR7=['...#...','..###..','#######','.#####.','..###..','.##.##.','.#...#.'];
function lvlStars(x,y,l){if(l<4)return;const n=l-3,w=n*8+2;P('rgba(5,8,10,.85)',x-w,y-1,w+1,9);
  for(let k=0;k<n;k++){const sx=x-w+2+k*8;for(let r=0;r<7;r++)for(let c=0;c<7;c++)if(STAR7[r][c]==='#')P(r<2?'#fff4c0':'#ffd84a',sx+c,y+r,1,1);}}
function drawHut(x,y,type,lvl,pulse,n){
  const blink=((PF_now()/400)|0)%2,py=pulse>0?-1.5:0;
  P('rgba(0,0,0,.4)',x+1.5,y+52.5,54,3.75);
  ctx.drawImage(HUT[type][lvl-1][blink*2+(pulse>0?1:0)],x-3,y-9+py,60,67.5);
  for(let i=0;i<lvl;i++){const cy=y+4.5+i*5.25+py;P('#0e1014',x+42.75,cy-.75,10.5,4.5);P('#e8c040',x+43.5,cy,9,2.25);P('#fff090',x+43.5,cy,9,.75);}
  if(n!==undefined){P('#0e1014',x+37.5,y+45.75,16.5,10.5);txt('×'+n,x+45.75,y+51.3,lvl>1?'#46e0e8':'#c4ccd4',12,'center');}
}
function drawEnt(o,yo=0){const SP=SPR[o.sk||o.kind],f=frameOf(o);
  if(o.mut&&f.g){const k=K*1.12*(SP.sc||1),fl=o.face<0,pl=.5+.5*Math.sin(G.t*5+o.seed),y=o.y+yo;
    ctx.globalAlpha=.4+.3*pl;for(const [dx,dy] of MUTO)drawSpr(f.g,o.x+dx,y+dy,fl,SP.ax,SP.ay,k);
    ctx.globalAlpha=1;drawSpr(o.hf>0?f.w:f.c,o.x,y,fl,SP.ax,SP.ay,k);
    ctx.globalAlpha=.06+.14*pl;drawSpr(f.g,o.x,y,fl,SP.ax,SP.ay,k);ctx.globalAlpha=1;return;}if(o.chT!==undefined&&o.chT>0&&SP.cheer)yo-=Math.abs(Math.sin(o.chT*6.5))*6;drawSpr(o.hf>0?f.w:f.c,o.x,o.y+yo,o.face<0,SP.ax,SP.ay,K*(SP.sc||1));
  if(o.rage>0){if(!f.rd)f.rd=tint(f.c,'#ff2a1a');const pl=.5+.5*Math.sin(G.t*9);ctx.globalAlpha=Math.min(1,o.rage)*(.1+.14*pl);drawSpr(f.rd,o.x,o.y+yo,o.face<0,SP.ax,SP.ay,K*(SP.sc||1));
    ctx.globalAlpha=Math.min(1,o.rage);const ex=o.x+7*SC*o.face*(SP.sc||1),ey=o.y+yo-41*SC*(SP.sc||1);P('#ffd0c0',ex-1.5,ey-1,3,2);P('#ff3a2a',ex-2.5,ey-1.5,5,3);P('#ffd0c0',ex-1,ey-.5,2,1);seg('#ff3a2a',1.5,ex,ey,ex-16*o.face,ey-3,.55);ctx.globalAlpha=1;}}
function drawTurret(i,tu,tt){
  const y=laneY(i),k=tu.k,l=Math.min(tu.lvl,3),idx=clamp(Math.round((tu.ang/D2R+60)/15),0,8);
  drawSpr(TBASE[k][l-1],TURX,y+16,false,32,40,KT);
  if(k==='tesla'){const g=tu.glow>0||((tt*3+i)%1)<.5;drawSpr(TES[l-1][g?1:0],TURX,y+4,false,30,96,KT);
    {const oy=turSY(tu,y),rr=(5+l+6)*KT;for(let j=0;j<l+1;j++){const a=tt*3+j*6.283/(l+1),px=TURX+Math.cos(a)*rr,py=oy+Math.sin(a)*rr*.35;P(Math.sin(a)>0?'#d0fcff':'rgba(70,224,232,.6)',px-.75,py-.75,1.5,1.5);}}
    const sy=turSY(tu,y);if(tu.glow>0||Math.random()<.04){ctx.strokeStyle='rgba(208,252,255,.8)';ctx.lineWidth=.75;ctx.beginPath();ctx.moveTo(TURX,sy);
      for(let j=1;j<4;j++)ctx.lineTo(TURX+rand(-8,8),sy+rand(-8,8));ctx.stroke();}}
  else if(k==='flame'){drawSpr(FLT[l-1][((tt*6+i)|0)%2],TURX,y+4,false,30,96,KT);const py=turSY(tu,y);drawSpr(THEAD.flame[l-1][idx],TURX,py,false,40,40,KT);
    const ML=(21+l)*KT,mx=TURX+Math.cos(tu.ang)*ML,my=py+Math.sin(tu.ang)*ML;P(((tt*10)|0)%2?'#46e0e8':'#d0fcff',mx-.75,my-.75,1.5,1.5);}
  else{drawSpr(THEAD[k][l-1][idx][tu.rec>0?1:0],TURX,y+2,false,40,40,KT);
    if(k==='gun'&&tu.mz>0){const mx=TURX+Math.cos(tu.ang)*21,my=y+2+Math.sin(tu.ang)*21;P('rgba(255,176,64,.5)',mx-4.5,my-4.5,9,9);P('#fff0a0',mx-1.5,my-1.5,3,3);}}
  for(let j=0;j<l;j++){P('#0e1014',FENCE_X-12,y-9+j*5.25,7,4.5);P(TPAL[k][3],FENCE_X-11.25,y-8.25+j*5.25,5.5,2.25);}
}
function drawTurMenu(i){
  const m=menuRect(i),tt=PF_now()/1000;
  P('#05080a',m.x-2,m.y-2,m.w+4,m.h+4);P('#1e252c',m.x,m.y,m.w,m.h);P('#e8c040',m.x,m.y,m.w,2);
  P('#05080a',m.x-8,laneY(i)-4,8,8);P('#1e252c',m.x-6,laneY(i)-2,6,4);
  TKS.forEach((k,j)=>{const b=menuBtn(m,j),c=turCost(k),aff=G.gold>=c;
    P(aff?'#2a323a':'#1a1f24',b.x,b.y,b.w,b.h);P('rgba(255,255,255,.08)',b.x,b.y,b.w,1.5);
    ctx.globalAlpha=aff?1:.45;fitDraw(ctx,TCOMP[k][0],b.x+6,b.y+3,b.w-12,40,1.2);ctx.globalAlpha=1;
    txt(TT[k].name,b.x+b.w/2,b.y+52,aff?'#e6eef0':'#6a747e',12,'center');
    ctx.drawImage(ICON.coin,b.x+b.w/2-15,b.y+58,9,9);txt(`${c}`,b.x+b.w/2-4,b.y+63,aff?'#e8c040':'#ff5a4a',11);});
  {const need=turAdNeed();if(need){const b=menuAdBtn(m);P('#05080a',b.x-1,b.y-1,b.w+2,b.h+2);P('#1f5a62',b.x,b.y,b.w,b.h);P('rgba(255,255,255,.1)',b.x,b.y,b.w,2);txt(`${G.gold<need?'金币不够？':''}看广告 +${adGold(need)} 金币（本夜还剩 ${AD_GOLD_MAX-(G.adGold||0)} 次）`,b.x+b.w/2,b.y+b.h/2,'#e6eef0',12,'center');}}
}
// TapTap（NanoVG）每帧的绘制指令都攒在一个缓冲里，最后统一提交；后期战场上几千个单位/特效会把缓冲挤满，
// 最后画的 UI 就被丢掉（UI 闪烁、消失）。这里在战场中途和画 UI 之前各提交一次，UI 永远拿到一块干净的缓冲。HTML 版没有这个函数，直接跳过。
let DSH=0;// 本帧震屏偏移（战场层）
// 攒够 2000 条绘制就提交一次（在两个单位/特效之间调用，此时变换就是战场层的）
function gpuMaybe(){if(ctx.flushFrame&&ctx._n>2000)gpuFlush(DSH,true);}
function gpuFlush(sh,clip){if(!ctx.flushFrame)return;ctx.flushFrame();ctx.setTransform(S,0,0,S,OX,OY);ctx.imageSmoothingEnabled=false;
  if(clip){ctx.beginPath();ctx.rect(0,0,W,H);ctx.clip();if(sh)ctx.setTransform(S,0,0,S,OX+sh,OY);}}
function draw(){
  ctx.setTransform(1,0,0,1,0,0);ctx.fillStyle='#030405';ctx.fillRect(0,0,SW,SH);
  // 震屏只作用于战场层：裁剪区域在未偏移的坐标下设定（否则顶栏/底栏/右上角按钮会被跟着晃动的裁剪框随机切掉一条边而闪烁），偏移取整到物理像素
  const sh=G&&G.shake>0&&SAVE.opt.shake?Math.round((Math.random()-.5)*G.shake*5*S):0;DSH=sh;if(ctx.flushFrame)ctx._n=0;
  ctx.setTransform(S,0,0,S,OX,OY);ctx.imageSmoothingEnabled=false;
  ctx.save();ctx.beginPath();ctx.rect(0,0,W,H);ctx.clip();
  if(!G){drawMenu();ctx.restore();return;}
  if(sh){ctx.drawImage(BG,0,0,W,H);ctx.setTransform(S,0,0,S,OX+sh,OY);}
  ctx.drawImage(BG,0,0,W,H);
  const tt=PF_now()/1000;
  for(const d of G.decals){gpuMaybe();const c=d.c,q=Math.min(1,d.t/.18),k=K*d.sc*(.6+.4*q),w=c.width*k,h=c.height*k;ctx.globalAlpha=.82*Math.min(1,d.t/.08+.3);
    if(d.flip){ctx.save();ctx.translate(d.x,0);ctx.scale(-1,1);ctx.drawImage(c,-w/2,d.y-h/2,w,h);ctx.restore();}else ctx.drawImage(c,d.x-w/2,d.y-h/2,w,h);}
  ctx.globalAlpha=1;
  if(WSH)ctx.drawImage(WSH,FENCE_X+WALL_W,FIELD_T,26,FIELD_B-FIELD_T+6);   // 围墙在地面上的投影
  if(WALLOV)ctx.drawImage(WALLOV,FENCE_X-8/Z,0,WALLOV.width/Z,WALLOV.height/Z);
  for(let i=0;i<=5;i++){const y=FIELD_T+i*LANE-8,fx=FENCE_X+WALL_W/2,fy=y+9,fl=Math.sin(tt*14+i*2)*.5+.5,fl2=Math.sin(tt*21+i)*.5+.5;
    if(((tt*1.5+i*.37)%2)<.25){P('#ffd84a',FENCE_X+6,y+9,9,4.5);P('#fff0a0',FENCE_X+7.5,y+9,3,.75);}}

  // 营房
  for(let r=0;r<ROWS;r++)for(let c=0;c<COLS;c++){const x=GX[c],y=CY(r),b=G.grid[r][c];
    if(!b){if(G.sel&&G.gold>=costOf(G.sel)){const a=.05+.04*Math.sin(tt*3);P(`rgba(90,190,196,${a.toFixed(3)})`,x+3,y+3,CS-6,CS-6);
        ctx.globalAlpha=.45+.15*Math.sin(tt*3);P('#5aa8ae',x+CS/2-4.5,y+CS/2-.75,9,1.5);P('#5aa8ae',x+CS/2-.75,y+CS/2-4.5,1.5,9);ctx.globalAlpha=1;}}
    else if(!(drag&&drag.from.r===r&&drag.from.c===c)){drawHut(x,y,b.type,Math.min(b.lvl,3),b.pulse);lvlStars(x+54,y+21,b.lvl);/* 星标放在右上角三条等级杠的正下方，不遮挡 */drawProd(x,y,b);}}
  // 炮塔
  for(let i=0;i<5;i++){const tu=G.tur[i],y=laneY(i);
    if(tu){drawTurret(i,tu,tt);lvlStars(TURX+19,laneY(i)+10,tu.lvl);continue;}
    if(turCount()<TUR_MAX){const c=Math.min(...TKS.map(turCost)),aff=G.gold>=c,on=G.turMenu===i;
      if(aff||on){const a=on?.3:.05+.04*Math.sin(tt*3);P(`rgba(90,190,196,${a.toFixed(3)})`,FENCE_X-2,y-20,WALL_W+4,40);ctx.globalAlpha=on?1:.5+.15*Math.sin(tt*3);P('#5aa8ae',TURX-3.75,y-.75,7.5,1.5);P('#5aa8ae',TURX-.75,y-3.75,1.5,7.5);ctx.globalAlpha=1;}
      ctx.drawImage(ICON.coin,FENCE_X+WALL_W+5,y+14,9,9);txt(`${c}+`,FENCE_X+WALL_W+16,y+18.5,aff?'#e8c040':'#ff5a4a',10);}}
  // 尸体
  drawGroundFx(tt);
  for(const g of G.dying){drawDying(g);gpuMaybe();}
  gpuFlush(sh,true);
  // 地面单位
  // 地面单位：一次遍历收集需要额外标记的单位；按 y 分桶排序代替比较排序（几百个单位时快很多）
  const ground=[],els=[],muts=[],flags=[];
  for(const u of G.units)ground.push(u);for(const e of G.enemies)if(e.fly!==true)ground.push(e);
  ctx.fillStyle='rgba(0,0,0,.35)';
  ctx.beginPath();// 影子合成一条路径一次填充（原来每个单位一次绘制调用）
  for(const o of ground){if(o._shw===undefined)o._shw=ANIM[o.kind].sh*SC*1.5;const s=o._shw;ctx.rect(Math.round(o.x-s/2),Math.round(o.y-1.5),s,3);
    if(o.elite===true)els.push(o);if(o.mut===true)muts.push(o);if(o.stun>0||o.rage>0||o.chg>0)flags.push(o);}
  ctx.fill();
  if(els.length){const a=.35+.25*Math.sin(tt*6);ctx.strokeStyle=`rgba(255,60,40,${a.toFixed(2)})`;ctx.lineWidth=1.5;ctx.beginPath();for(const o of els){const rx=(o.kind==='brute'||o.kind==='toxic'?16:12)*SC;ctx.moveTo(o.x+rx,o.y);ctx.ellipse(o.x,o.y,rx,4.5*SC,0,0,6.29);}ctx.stroke();}
  if(muts.length){const a=.22+.12*Math.sin(tt*5);ctx.fillStyle=`rgba(120,255,70,${a.toFixed(2)})`;ctx.beginPath();for(const o of muts){ctx.moveTo(o.x+15,o.y);ctx.ellipse(o.x,o.y,15,5,0,0,6.29);}ctx.fill();}
  let k0=DBN,k1=0;
  const put=(o,y)=>{const k=clamp(y|0,0,DBN-1);DB[k].push(o);if(k<k0)k0=k;if(k>k1)k1=k;};
  for(const o of ground)put(o,o.y);for(const o of PROPS)put(o,o.by);
  for(let k=k0;k<=k1;k++){const arr=DB[k];if(arr.length===0)continue;for(let n=0;n<arr.length;n++){const o=arr[n];
    if((n&31)===0)gpuMaybe();if(o.prop===true){ctx.drawImage(o.c,o.x,o.y,o.c.width/Z,o.c.height/Z);continue;}drawEnt(o,o.hop>0?-Math.sin((1-o.hop/.7)*Math.PI)*40:0);
    if(o.muzzle>0){const mx=o.x+(o.mzx||13.5*SC)*o.face,my=o.y-(o.mzy||15*SC);P('rgba(255,176,64,.45)',mx-4.5,my-4.5,9,9);P('#fff0a0',mx-2.25,my-1.5,4.5,3);P('#ffffff',mx-.75,my-.75,1.5,1.5);}
    if(o.boss===true&&Math.random()<.3)P('#8ef04a',o.x-22+Math.random()*44,o.y-60*SC+Math.random()*15,1.5,2.25);}
    DB[k]=[];}
  for(const e of G.enemies)if(e.mut===true){gpuMaybe();const hh=((e.kind==='brute'?60:e.kind==='beetle'?50:40)+(e.fly?27:0))*SC;P('#05080a',e.x-11,e.y-hh,22,3.5);P('#0e2a08',e.x-10,e.y-hh+.75,20,2);P('#8dff52',e.x-10,e.y-hh+.75,20*Math.max(0,e.hp)/e.maxhp,2);
    if(Math.random()<.25)P('#b4ff8a',e.x-8+Math.random()*16,e.y-((e.fly?27:0)+8+Math.random()*26)*SC,1.5,1.5);}
  for(const o of els)if(!o.mut){gpuMaybe();const hh=(o.kind==='brute'?56:o.kind==='toxic'?50:o.kind==='beetle'?46:36)*SC;P('#05080a',o.x-11,o.y-hh,22,3.5);P('#3a0a0a',o.x-10,o.y-hh+.75,20,2);P('#ff3a3a',o.x-10,o.y-hh+.75,20*Math.max(0,o.hp)/o.maxhp,2);}
  for(const o of flags){gpuMaybe();if(o.stun>0){const hy=o.y-(o.boss?150:o.kind==='brute'?66:o.kind==='beetle'?54:44)*SC;for(let i=0;i<3;i++){const a=tt*7+i*2.094;P(i===1?'#ffffff':'#ffd84a',o.x+Math.cos(a)*7-1,hy+Math.sin(a)*2.5-1,2.25,2.25);}}
    if(o.chg>0)for(let i=0;i<8;i++){const yy=o.y-2-i*5*SC,l=20+((tt*80+i*13)%26);seg(i%2?'#ffffff':'#ffd84a',i%3?1:1.8,o.x-(28+l)*o.face,yy,o.x-26*o.face,yy,.85);}}
  ctx.globalAlpha=1;gpuFlush(sh,true);drawSpikes();drawDomes(tt);
  // 前景遮挡层
  ctx.drawImage(FG,0,0,W,H);
  // 火焰粒子
  for(const q of G.parts)if(q.fire){gpuMaybe();const life=q.life,s=2+(.7-life)*7;ctx.globalAlpha=Math.min(1,life*2.2)*.85;
    P(life>.5?'#fff0a0':life>.32?'#ffb040':life>.18?'#ff5a2e':'#8a2a14',q.x-s/2,q.y-s/2,s,s);ctx.globalAlpha=1;}
  // 无人机
  for(const e of G.enemies){if(!e.fly)continue;P('rgba(0,0,0,.3)',Math.round(e.x-9),Math.round(e.y),18,3);drawEnt(e,-27*SC);}
  // 子弹
  for(const p of G.proj){if(p.delay>0)continue;const ca=Math.cos(p.a||0),sa=Math.sin(p.a||0);
    if(p.tur){P('rgba(255,176,64,.4)',p.x-ca*9,p.y-sa*9,2.25,2.25);P('#ffb040',p.x-ca*4.5,p.y-sa*4.5,2.25,2.25);P('#fff0a0',p.x-.75,p.y-.75,2.25,2.25);}
    else{P('rgba(255,200,90,.35)',p.x-ca*7,p.y-sa*7,2,1.5);P('rgba(255,200,90,.6)',p.x-ca*4.5,p.y-sa*4.5,2,1.5);P('#ffd070',p.x-ca*2,p.y-sa*2,2,1.5);P('#fff8e0',p.x-.5,p.y-.5,1.5,1.5);}}
  for(const a of G.ep){if(a.k<0)continue;const z=a.big?1.5:1;P('rgba(140,240,74,.35)',a.x-4*z,a.y-4*z,8*z,8*z);P('#2a5a12',a.x-2.5*z,a.y-2.5*z,5*z,5*z);P('#b8ff50',a.x-1.5*z,a.y-2*z,3*z,3*z);P('#f0ffc0',a.x-1,a.y-1.5,1,1);}
  for(const g of G.fx)if(g.k==='trail'){const q=g.life/g.max;seg('#ff8a3a',4*q+1,g.x0,g.y0,g.x1,g.y1,.5*q);seg('#fff0a0',1.5*q+.5,g.x0,g.y0,g.x1,g.y1,.8*q);}
  for(const s of G.shells){if(s.k<0||s.px===undefined)continue;const dx=s.x-s.sx,dy=s.y-s.sy,L=hyp(dx,dy)||1,ux=dx/L,uy=dy/L;
    disk('#ff8a3a',s.x,s.y,6,.35);seg('#ff5a2e',5,s.x-ux*26,s.y-uy*26,s.x,s.y,.55);seg('#ffd84a',3,s.x-ux*18,s.y-uy*18,s.x,s.y,.9);seg('#ffffff',1.5,s.x-ux*8,s.y-uy*8,s.x,s.y,1);
    ctx.globalAlpha=1;P('#05080a',s.x-3.5,s.y-2.5,8,5);P('#c4ccd4',s.x-2.5,s.y-1.5,6,3);P('#ffffff',s.x+1.5,s.y-1.5,2,1);}
  for(const r of G.rk){const ca=Math.cos(r.a||0),sa=Math.sin(r.a||0);P('#ffb040',r.x-ca*5-1.25,r.y-sa*5-1.25,2.5,2.5);P('#fff0a0',r.x-ca*4-.5,r.y-sa*4-.5,1,1);P('#c8c8c0',r.x-ca*2-1,r.y-sa*2-1,2.25,2.25);P('#c8c8c0',r.x-1,r.y-1,2.25,2.25);P('#c0302a',r.x+ca*2-1,r.y+sa*2-1,2,2);}
  // 打击特效
  for(const g of G.fx){const k=1-g.life/g.max;ctx.globalAlpha=1-k;
    if(g.k==='slash'){const r=(g.big?16:9)+k*4.5,a0=g.dir>0?-1.3:Math.PI+1.3,a1=g.dir>0?.7:Math.PI-.7;
      const lo=Math.min(a0,a1),hi=Math.max(a0,a1),cx=g.x-g.dir*6,sw=(hi-lo)*Math.min(1,k*3+.35),s0=g.dir>0?lo:hi-sw;
      ctx.globalAlpha=(1-k)*.45;ctx.strokeStyle=g.red?'#ff3a3a':'#ffb040';ctx.lineWidth=g.big?6:4;ctx.beginPath();ctx.arc(cx,g.y,r-1,s0,s0+sw);ctx.stroke();
      ctx.globalAlpha=1-k;ctx.strokeStyle=g.red?'#ff8a7a':'#e8ece8';ctx.lineWidth=g.big?3:1.8;ctx.beginPath();ctx.arc(cx,g.y,r,s0,s0+sw);ctx.stroke();
      ctx.strokeStyle='#ffffff';ctx.lineWidth=.75;ctx.beginPath();ctx.arc(cx,g.y,r+.5,s0+sw*.3,s0+sw);ctx.stroke();
      ctx.globalAlpha=(1-k)*.5;ctx.strokeStyle=g.red?'#ff3a3a':'#ffb040';ctx.lineWidth=.75;ctx.beginPath();ctx.arc(cx,g.y,r-4,s0+sw*.2,s0+sw*.8);ctx.stroke();}
    else if(g.k==='laser'){ctx.strokeStyle='#ff3a3a';ctx.lineWidth=2.25;ctx.beginPath();ctx.moveTo(g.x1,g.y1);ctx.lineTo(g.x2,g.y2);ctx.stroke();
      ctx.strokeStyle='#ffd0c0';ctx.lineWidth=.5;ctx.stroke();P('#ffb040',g.x2-1,g.y2-1,3,3);}
    else if(g.k==='bolt'){ctx.lineJoin='round';ctx.beginPath();g.pts.forEach(([x,y],j)=>j?ctx.lineTo(x,y):ctx.moveTo(x,y));
      ctx.strokeStyle='rgba(70,224,232,.5)';ctx.lineWidth=4;ctx.stroke();ctx.strokeStyle='#46e0e8';ctx.lineWidth=2;ctx.stroke();ctx.strokeStyle='#ffffff';ctx.lineWidth=.75;ctx.stroke();}
    ctx.globalAlpha=1;}
  drawTopFx(tt);
  for(const q of G.parts){if(q.fire)continue;gpuMaybe();const s=q.g===0?(1.5+(.6-q.life)*9):(q.life>.45?2.25:1.5);
    if(q.g===0){ctx.globalAlpha=Math.max(0,q.life/.6)*.5;P(q.col,q.x-s/2,q.y-s/2,s,s);ctx.globalAlpha=1;}else P(q.col,q.x,q.y,s,s);}
  for(const g of G.rings){const k=1-g.life/g.max,R=12+k*(g.rr||60);
    if(g.beam&&k<.5){const a=.85-k*1.7;P(`rgba(255,200,120,${a})`,g.x-6,FIELD_T,12,g.y-FIELD_T);P(`rgba(255,245,220,${a})`,g.x-2,FIELD_T,4,g.y-FIELD_T);}
    ctx.strokeStyle=g.col;ctx.lineWidth=3;ctx.globalAlpha=1-k;ctx.beginPath();ctx.arc(g.x,g.y,R,0,6.29);ctx.stroke();
    ctx.strokeStyle='#fff0a0';ctx.lineWidth=1.5;ctx.beginPath();ctx.arc(g.x,g.y,R*.6,0,6.29);ctx.stroke();ctx.globalAlpha=1;}
  if(G.slow>0){P('rgba(90,200,255,.06)',FENCE_X+WALL_W,FIELD_T,W-FENCE_X,FIELD_B-FIELD_T);
    for(let i=0;i<6;i++){const y=FIELD_T+((tt*143+i*67)%(FIELD_B-FIELD_T));P('rgba(160,240,255,.22)',FENCE_X+WALL_W,y,W-FENCE_X,.5);}
    for(const e of G.enemies)if(Math.random()<.22){const ex=e.x+rand(-6,6),ey=aimY(e)+rand(-8,6),x1=ex+rand(-5,5),y1=ey+rand(-6,-2),x2=x1+rand(-5,5),y2=y1+rand(-6,-2);
      seg('#46e0e8',1.5,ex,ey,x1,y1,.8);seg('#ffffff',.75,ex,ey,x1,y1,1);seg('#46e0e8',1.2,x1,y1,x2,y2,.7);ctx.globalAlpha=1;}}
  const hpR=G.fence/G.fenceMax;
  if(hpR<.6){for(let i=0;i<5;i++){const y=FIELD_T+i*LANE+18;P('#14161a',FENCE_X+4,y,2.25,12);P('#14161a',FENCE_X+6.25,y+10.5,4.5,2.25);P('#14161a',FENCE_X+11,y+44,2.25,15);P('#14161a',FENCE_X+13.25,y+50,3,1.5);}}
  if(hpR<.3&&Math.random()<.4)P('#ffb040',FENCE_X+Math.random()*WALL_W,FIELD_T+Math.random()*(FIELD_B-FIELD_T),1.5,1.5);
  if(G.hitFlash>0)P('rgba(255,58,58,.35)',FENCE_X-2,FIELD_T,WALL_W+4,FIELD_B-FIELD_T);
  drawGloom(tt);
  drawConfirm(tt);
  if(G.turMenu>=0)drawTurMenu(G.turMenu);
  drawAir(tt);
  drawInfo();
  // 拖拽
  if(drag&&drag.moved){const b=G.grid[drag.from.r][drag.from.c];
    if(b){ctx.globalAlpha=.8;drawHut(drag.x-27,drag.y-27,b.type,Math.min(b.lvl,3),0);ctx.globalAlpha=1;
      {const to=cellAt(drag);if(to){const o=G.grid[to.r][to.c],ok=o&&o.type===b.type&&o.lvl===b.lvl&&b.lvl<HUT_MAX&&G.gold>=mergeFee(b.lvl+1);
        P(ok?'rgba(142,240,74,.45)':'rgba(255,255,255,.18)',GX[to.c],CY(to.r),CS,CS);if(ok)txt('合并',GX[to.c]+27,CY(to.r)-10,'#8ef04a',13,'center');}}}}
  gpuFlush(0,false);ctx.setTransform(S,0,0,S,OX,OY);
  const king=G.over?null:G.enemies.find(e=>e.boss&&!e.dead&&e.hp>0);/* 只给活着的 Boss 画血条，结算/下一夜不残留 */
  if(king){const kr=king.hp/king.maxhp;P('#05080a',380,70,408,16);P('#4a2a20',382,72,404,12);P('#05080a',386,74,396,8);P('#3a0a0a',386,74,396,8);P('#a01c1c',386,74,396*kr,8);P('#ff3a3a',386,74,396*kr,5);P('rgba(255,255,255,.3)',386,74,396*kr,1);
    for(let k=1;k<8;k++)P('rgba(5,8,10,.5)',386+k*49.5,74,1,8);for(const ex of [372,788]){P('#05080a',ex,68,8,20);P('#8a2a20',ex+1,69,6,18);P('#ff5a4a',ex+2,70,4,2);}
    {const nb=G.enemies.filter(e=>e.boss&&!e.dead).length;txt(ENEMY[king.kind].name+(nb>1?`（还有 ${nb-1} 只 Boss）`:''),584,94,'#ffb040',14,'center');}}
  if(G.banter>0){ctx.globalAlpha=Math.min(1,G.banter);/* 开场对白：普通夜用琥珀色无线电条，Boss 夜才用红色，避免被看成 Boss 血条 */
    const bb=!G.endless&&isBossL(G.L)||G.endless&&G.wave%5===0,ac=bb?'#ff3a3a':'#e8c040',by=FIELD_T+120;
    P('rgba(0,0,0,.3)',357,by+3,460,26);P('rgba(5,8,10,.82)',354,by,460,26);P('rgba(255,255,255,.05)',354,by,460,1);P(ac,354,by,3,26);
    P(ac,362,by+9,2,8);P(ac,366,by+6,2,14);P(ac,370,by+10,2,6);
    txt(banter(G.L),590,by+13,'#e6eef0',15,'center');ctx.globalAlpha=1;}
  if(G.armed)txt('点击战场，标定炮击点',584,FIELD_T+56,'#ff5a4a',16,'center');
  if(G.armA)txt('点击战场，选择轰炸航线（整排横扫）',584,FIELD_T+56,'#ff5a4a',16,'center');
  drawBossWarn();
  if(G.tut&&!G.over)drawTutorial(tt);
  if(G.flash>0)P(`rgba(200,250,255,${G.flash*.6})`,0,0,W,H);
  for(const a of ASH){a.y+=a.v*.016;a.x-=a.v*.01;if(a.y>H){a.y=-2;a.x=Math.random()*W;}if(a.x<0)a.x=W;P('rgba(200,190,180,.4)',a.x,a.y,a.s,a.s);}
  // 顶栏
  // 金属顶栏：上亮下暗 + 金色描边 + 分组凹槽
  P('rgba(14,18,22,.86)',0,0,W,HUD_H);P('rgba(255,255,255,.05)',0,0,W,1);P('rgba(0,0,0,.25)',0,HUD_H-8,W,6);P('#6a5418',0,HUD_H-3,W,1);P('#05080a',0,HUD_H-2,W,2);
  for(const gx of [142,344,440,712,1030]){P('#05080a',gx,4,1,HUD_H-8);P('rgba(255,255,255,.07)',gx+1,4,1,HUD_H-8);}
  txt(G.tut?'新手教学':G.endless?`无尽 ${G.wave} 波`:`第 ${G.L}/${maxLv()} 夜`,10,15,'#e8c040',19);{const d=DF(),bx=G.endless?(G.wave>=10?104:94):G.L>=10?104:94;P('#05080a',bx,5,44,19);P('#141a20',bx+1,6,15,17);P(d.col,bx+16,6,27,17);P(shade(d.col,.4),bx+16,6,27,1);uDiffIco(RDIFF(),bx+3,9,1);txt(d.name,bx+29,15,'#0b0e12',12,'center');}
  P('#05080a',148,9,152,12);P('#141a20',150,11,148,8);P(hpR>.3?'#2a9aa2':'#a02424',150,11,148*hpR,8);P(hpR>.3?'#46e0e8':'#ff3a3a',150,11,148*hpR,5);P('rgba(255,255,255,.35)',150,11,148*hpR,1);
  for(let k=1;k<10;k++)P('rgba(5,8,10,.55)',150+k*14.8,11,1,8);txt('壁垒',306,15,'#e8c040',14);
  ctx.drawImage(ICON.coin,352,8,14,14);txt(`${G.gold}`,371,15,'#e8c040',19);
  txt(`我军 ${G.units.length}`,450,15,'#46e0e8',16);txt(`敌人 ${G.enemies.length}`,545,15,'#8ef04a',16);txt(`炮塔 ${turCount()}/5`,635,15,'#ffb040',16);
  {// 今夜尸潮剩余：还没出场的 + 场上还活着的，打光即守住这一夜
    let alive=0;for(const e of G.enemies)if(!e.dead)alive++;const left=Math.max(0,G.total-G.evI)+alive,fr=G.total?Math.min(1,left/G.total):0;
    txt('尸潮',720,15,'#ff8a7a',16);P('#05080a',752,6,270,18);P('#2a0e0c',754,8,266,14);P('#8e2620',754,8,266*fr,14);P('#c8382c',754,8,266*fr,10);P('rgba(255,255,255,.22)',754,8,266*fr,2);
    for(let k=1;k<10;k++)P('rgba(5,8,10,.45)',754+k*26.6,8,1,14);
    txt(left>0?`剩余 ${left} 只`:'已清空',887,15,left>0?'#ffe0d8':'#8ef04a',13,'center');}
  box(BTN.menu,'#2a323a',false);for(let j=0;j<3;j++)P('#e6eef0',1044,9+j*4.5,18,2.5);
  box(BTN.pause,'#2a323a',G.paused);
  if(G.paused){ctx.fillStyle='#e6eef0';ctx.beginPath();ctx.moveTo(1092,9);ctx.lineTo(1092,21);ctx.lineTo(1103,15);ctx.closePath();ctx.fill();}
  else{P('#e6eef0',1091,9,4,12);P('#e6eef0',1099,9,4,12);}
  box(BTN.speed,'#2a323a',G.speed===2);txt(`x${G.speed}`,1143,15,'#e6eef0',16,'center');
  // 底部操作栏
  for(const b of BTN.build){const ok=unlocked(b.t),cost=ok?costOf(b.t):0,aff=ok&&G.gold>=cost,SP=SPR[b.t+'1'],fr=SP.idle[((tt*3)|0)%4].c;
    box(b,G.sel===b.t?'#34404a':'#232a31',G.sel===b.t);
    ctx.save();ctx.beginPath();ctx.rect(b.x+2,b.y+2,48,b.h-4);ctx.clip();ctx.globalAlpha=ok?1:.3;
    if(b.t==='cow')drawSpr(fr,b.x+26,b.y+40,false,SP.ax,SP.ay,.6);else drawSpr(fr,b.x+24,b.y+46,false,SP.ax,SP.ay,1);
    ctx.restore();
    txt(UNIT[b.t].name,b.x+52,b.y+15,ok?'#e6eef0':'#5a646e',16);
    if(ok){ctx.drawImage(ICON.coin,b.x+52,b.y+26.5,11,11);txt(`${cost}`,b.x+66,b.y+32,aff?'#e8c040':'#ff5a4a',16);}else txt('未解锁',b.x+52,b.y+32,'#5a646e',15);}
  const ab=(b,img,has,cd,max,label,on)=>{box(b,on?'#3a2a2a':'#232a31',on);ctx.globalAlpha=has?1:.3;ctx.drawImage(img,b.x+14,b.y+10,26,26);ctx.globalAlpha=1;
    txt(has?label:'未解锁',b.x+52,b.y+15,has?'#e6eef0':'#5a646e',16);
    txt(!has?'':cd>0?`冷却 ${Math.ceil(cd)} 秒`:on?'进行中':'就绪',b.x+52,b.y+32,cd>0?'#8a96a0':'#8ef04a',14);
    if(has&&cd>0){P('rgba(3,4,5,.6)',b.x+2,b.y+2,(b.w-4)*cd/max,b.h-4);const bx=b.x+52,bw=b.w-60,by=b.y+b.h-8,f=1-cd/max;P('#05080a',bx,by,bw,4);P('#1a2026',bx+1,by+1,bw-2,2);P('#46e0e8',bx+1,by+1,(bw-2)*f,2);for(let k=1;k<8;k++)P('#05080a',bx+Math.round(bw*k/8),by+1,1,2);}
    else if(has&&!on){const a=(.5+.5*Math.sin(tt*5)).toFixed(2);P(`rgba(142,240,74,${(a*.55+.2).toFixed(2)})`,b.x+2,b.y+1,b.w-4,1);P(`rgba(142,240,74,${(a*.55+.2).toFixed(2)})`,b.x+2,b.y+b.h-2,b.w-4,1);P(`rgba(142,240,74,${(a*.4+.15).toFixed(2)})`,b.x+1,b.y+2,1,b.h-4);P(`rgba(142,240,74,${(a*.4+.15).toFixed(2)})`,b.x+b.w-2,b.y+2,1,b.h-4);}};
  ab(BTN.pumpkin,ICON.strike,T('pumpkin')>0,G.cdP,CDP(),'迫击炮',G.armed);
  ab(BTN.storm,ICON.emp,T('storm')>0,G.cdS,CDS(),'震爆弹',G.slow>0);
  ab(BTN.air,ICON.air,T('air')>0,G.cdA,CDA(),'地毯轰炸',G.armA||G.planes.length>0);
  txt('点地基建营房',1030,BAR_T+11,'#a4b0ba',13);txt('拖同级营房合并',1030,BAR_T+26,'#a4b0ba',13);txt('点建筑看详情',1030,BAR_T+41,'#a4b0ba',13);
  if(G.paused){P('rgba(0,0,0,.4)',FENCE_X+WALL_W,FIELD_T,W-FENCE_X,FIELD_B-FIELD_T);txt('已暂停，仍可建造',(W+FENCE_X)/2,258,'#e6eef0',24,'center');}
  if(G.over)txt(G.won?'守住了！':'壁垒失守……',(W+FENCE_X)/2,250,G.won?'#8ef04a':'#ff3a3a',36,'center');
  ctx.restore();
}

// ====== 主循环 ======
let last=PF_now();
function loop(now){
  const dt=clamp((now-last)/1000,0,.05);last=now;
  if(state==='play'&&G&&!G.paused){for(let i=0;i<G.speed;i++)update(dt);}bgmTick();
  if(codexAnim)codexAnim(dt);
  tickToast(dt);
  draw();requestAnimationFrame(loop);
}

// ====== 主循环（由平台层每帧调用）======
let SW=1,SH=1;
function GAME_frame(dt){
  dt=clamp(dt,0,.05);
  if(state==='play'&&G&&!G.paused){for(let i=0;i<G.speed;i++)update(dt);}bgmTick();
  tickToast(dt);
  draw();
  ctx.setTransform(S,0,0,S,OX,OY);
  drawUI(dt);
}
// 预生成主菜单要用到的高清/剪影帧，避免运行时再生成贴图
function premenu(){
  const keys=['rat','runner','crawler','beetle','spitter','brute','king','crow','chick3','goose3','rabbit3','cow3','chick2','rabbit2'];
  for(const key of keys){const SP=SPR[key];for(const fr of ['idle','walk','atk'])for(const f of SP[fr]){const b=f.c,rr=b.r||1,c=hiOf(b,Math.max(1,2/rr));mtint(c);mwhite(c);PF_tick();}}
  for(const t of ELIST){darkOf(trimC(SPR[t].idle[0].c));darkOf(SPR[t].idle[0].c);}
  for(const t of TYPES)darkOf(SPR[t+'1'].idle[0].c);
}
function GAME_INIT(){
  adPreload();
  PF_progress(0.02,'生成角色');initSPR();
  PF_progress(0.40,'细化画面');premenu();
  for(const k in SPR)sealSet(SPR[k]);
  MTINT.forEach(v=>PF_seal(v));MWH.forEach(v=>PF_seal(v));HIC.forEach(m=>{for(const r of [1,2,4,8])if(m[r])PF_seal(m[r]);});
  darkCache.forEach(v=>PF_seal(v));trimCache.forEach(v=>PF_seal(v));
  PF_progress(0.50,'生成营房');initHUT();
  PF_progress(0.58,'生成炮塔');initTUR();initTCOMP();initICON();for(const k in ICON)PF_seal(ICON[k]);initDECAL();
  PF_progress(0.66,'绘制战场');paintBG();PF_seal(BG);PF_seal(FG);
  PF_progress(0.80,'绘制主菜单');paintMenu();PF_seal(MB);PF_seal(MW);PF_seal(MF);
  PF_progress(1,'完成');
  show('menu');
}
// 加载结束后需要上传到显卡的全部画布
function GAME_PACKLIST(){const L=[];const add=c=>{if(c)L.push(c);};
  for(const k in SPR){const SP=SPR[k];for(const fr of ['idle','walk','atk','cheer'])if(SP[fr])for(const f of SP[fr]){add(f.c);add(f.w);if(f.g)add(f.g);}}
  for(const t in HUT)for(const lv of HUT[t])for(const c of lv)add(c);
  for(const k in TBASE)for(const c of TBASE[k])add(c);
  for(const k in THEAD)for(const lv of THEAD[k])for(const a of lv){if(Array.isArray(a)){for(const c of a)add(c);}else add(a);}
  for(const l of TES)for(const c of l)add(c);for(const l of FLT)for(const c of l)add(c);
  for(const k in TCOMP)for(const c of TCOMP[k])add(c);
  for(const k in ICON)add(ICON[k]);
  if(DECAL)for(const k in DECAL)for(const c of DECAL[k])add(c);
  for(const p of PROPS)add(p.c);
  if(GLOOM)add(GLOOM);if(WSH)add(WSH);if(WALLOV)add(WALLOV);
  MTINT.forEach(v=>add(v));MWH.forEach(v=>add(v));HIC.forEach(m=>{for(const r of [1,2,4,8])if(m[r])add(m[r]);});
  darkCache.forEach(v=>add(v));trimCache.forEach(v=>add(v));
  add(BG);add(FG);add(MB);add(MW);add(MF);
  return L;}
