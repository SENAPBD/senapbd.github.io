import {initializeApp} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-app.js";
import {getFirestore,collection,getDocs,doc,getDoc,addDoc,serverTimestamp} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-firestore.js";
import {firebaseConfig} from "./config.js";

/* ========== ডাটা ও সাধারণ ফাংশন ========== */
export var S={},P=[];
var db=null,homeY=0,curCat='';
export var $=function(s,r){return (r||document).querySelector(s)};
export function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]})}
export function br(s){return esc(s).replace(/\n/g,'<br>')}
export function T(b,e){return '<span class="bn">'+b+'</span><span class="en">'+(e==null?b:e)+'</span>'}
export function money(n){return '৳ '+Number(n).toLocaleString('en-US')}
export function lines(s){return String(s||'').split('\n').map(function(x){return x.trim()}).filter(Boolean)}
export function brand(){return S.brand||'SENAP BD'}
export function waNum(){return (S.wa||'8801894056238').replace(/\D/g,'')}
export function waLink(m){return 'https://wa.me/'+waNum()+'?text='+encodeURIComponent(m)}
export function byId(id){return P.filter(function(p){return p.id===id})[0]}
export function nm(p){return T(esc(p.bn),esc(p.en||p.bn))}
export function priceH(p){return p.price?money(p.price):T('দামের জন্য যোগাযোগ','Contact for price')}
export function img0(p){return p?(p.thumb||(p.imgs&&p.imgs[0])||''):''}
export function imgBig(p){return p?((p.imgs&&p.imgs[0])||p.thumb||''):''}
export function ph(){return '<div class="ph"><i class="fa-solid fa-house-signal"></i></div>'}
export function heroPic(){return S.heroImg||imgBig(P[0])||''}

var DHL=["🎙️|কণ্ঠস্বরে নিয়ন্ত্রণ|মুখে বললেই লাইট, ফ্যান, এসি চালু-বন্ধ।|Voice Control|Just speak to switch lights, fans and AC.",
"👋|ইশারায় নিয়ন্ত্রণ|হাতের ইশারাতেই ডিভাইস নিয়ন্ত্রণ।|Gesture Control|Control devices with a simple hand gesture.",
"📱|কাছে বা দূরে|বাসায় থাকুন বা বাইরে, মোবাইল থেকে নিয়ন্ত্রণ।|Near or Far|At home or away, control from your phone.",
"📶|ইন্টারনেট থাকুক বা না থাকুক|ইন্টারনেট না থাকলেও সিস্টেম কাজ করবে।|Online or Offline|Keeps working even without internet.",
"💡|অনেক ডিভাইস|লাইট, ফ্যান, টিভি, এসি, মোটর ও আরও অনেক কিছু।|Many Devices|Lights, fans, TV, AC, motors and more.",
"🚚|সারা দেশে ডেলিভারি|বাংলাদেশের যেকোনো জায়গায় হোম ডেলিভারি।|Nationwide Delivery|Home delivery anywhere in Bangladesh."].join('\n');
var DFQ=["অর্ডার করলে কীভাবে পেমেন্ট করব?|অর্ডার কনফার্ম করার পর bKash/Nagad/Rocket এর নম্বর দেখানো হবে।|How do I pay?|After confirming, our bKash/Nagad/Rocket numbers are shown.",
"ইন্টারনেট চলে গেলে কী হবে?|অফলাইন মোডে লোকাল কন্ট্রোল চালু থাকে।|What if the internet goes down?|Local control keeps working offline.",
"ডেলিভারি কোথায় কোথায়?|বাংলাদেশের যেকোনো জায়গায় হোম ডেলিভারি।|Where do you deliver?|Home delivery anywhere in Bangladesh.",
"সেটআপে সাহায্য পাব?|হ্যাঁ, যেকোনো সমস্যায় যোগাযোগ করুন।|Will I get setup help?|Yes, contact us anytime."].join('\n');
export function hlItems(){return lines(S.hl||DHL).map(function(l){return l.split('|')})}

export function heroT(){return S.heroTbn?T(esc(S.heroTbn),esc(S.heroTen||S.heroTbn)):T('ঘর চলবে আপনার <span class="hl">মুখের কথায় ও ইশারায়</span>','Run your home with <span class="hl">your voice and a gesture</span>')}
export function heroS(){return S.heroSbn?T(esc(S.heroSbn),esc(S.heroSen||S.heroSbn)):T('লাইট, ফ্যান, টিভি, এসি, মোটর, কাছে বা দূর থেকে। ইন্টারনেট থাকুক বা না থাকুক।','Lights, fans, TV, AC, motors, from near or far. With or without internet.')}
export function aboutT(){return S.aboutBn?T(br(S.aboutBn),br(S.aboutEn||S.aboutBn)):T('আমরা নিজেরা স্মার্ট হোম অটোমেশন সিস্টেম ডিজাইন ও তৈরি করি, যেন আপনার বাসা হয় আরও আরামদায়ক ও আধুনিক।','We design and build smart home automation systems ourselves, to make your home more comfortable and modern.')}
export function shortAbout(){
  if(!S.aboutBn)return aboutT();
  var cut=function(s){s=String(s||'');return s.length>170?s.slice(0,170).replace(/\s+\S*$/,'')+'…':s};
  return T(esc(cut(S.aboutBn)),esc(cut(S.aboutEn||S.aboutBn)))}

/* প্রজেক্ট কার্ড (শপ স্টাইল) */
export function card(p){
  var s=img0(p);
  return '<a class="item" href="#/p/'+p.id+'"><div class="item-img">'+(s?'<img src="'+s+'" alt="" loading="lazy">':ph())+'<div class="item-hover">'+T('বিস্তারিত দেখুন','View details')+'</div></div><h4 class="item-title font-alt">'+nm(p)+'</h4>'+(p.cat?'<div class="item-cat">'+esc(p.cat)+'</div>':'')+'<div class="item-price">'+priceH(p)+(p.old?'<del>'+money(p.old)+'</del>':'')+'</div></a>'}
/* প্রজেক্ট টাইল (পোর্টফোলিও স্টাইল) */
export function tile(p){
  var s=img0(p);
  return '<a class="work" href="#/p/'+p.id+'"><div class="work-img">'+(s?'<img src="'+s+'" alt="" loading="lazy">':ph())+'<div class="work-cap"><h4 class="font-alt">'+nm(p)+'</h4><b>'+priceH(p)+'</b></div></div><div class="work-below"><span class="font-alt">'+nm(p)+'</span><b>'+priceH(p)+'</b></div></a>'}

/* সোশ্যাল আইকন */
export function socials(cls){
  var defs=[['wa','fa-brands fa-whatsapp'],['fb','fa-brands fa-facebook-f'],['yt','fa-brands fa-youtube'],['tg','fa-brands fa-telegram'],['tt','fa-brands fa-tiktok'],['em','fa-solid fa-envelope']];
  var h=defs.map(function(d){
    var u=d[0]==='wa'?'https://wa.me/'+waNum():d[0]==='em'?(S.em?'mailto:'+S.em:''):S[d[0]];
    return u?'<a href="'+esc(u)+'" target="_blank" rel="noopener" title="'+d[0]+'"><i class="'+d[1]+'"></i></a>':''}).join('');
  return '<div class="soc '+(cls||'')+'">'+h+'</div>'}

/* ========== লোড ========== */
async function load(){
  try{db=getFirestore(initializeApp(firebaseConfig))}catch(e){console.error(e);return}
  try{var s=await getDoc(doc(db,'settings','site'));if(s.exists())S=s.data()}catch(e){console.error(e)}
  try{var q=await getDocs(collection(db,'products'));
    P=q.docs.map(function(d){var x=d.data();x.id=d.id;return x}).filter(function(p){return p.show!==false})
     .sort(function(a,b){var oa=a.ord==null?999:a.ord,ob=b.ord==null?999:b.ord;return oa-ob||(b.t||0)-(a.t||0)})}catch(e){console.error(e)}}

function applyTheme(){
  var r=document.documentElement;
  r.style.setProperty('--ac',S.p||'#1677ff');r.style.setProperty('--ac2',S.a||'#22c55e');
  r.dataset.mode=S.mode==='dark'?'dark':'light';
  document.title=brand()+' - Smart Home Automation'}

/* ========== সাধারণ সেকশন ========== */
export var COMMON={
  welcome:function(el){
    el.className='sec center';
    el.innerHTML='<div class="wrap narrow"><h2 class="m-title font-alt">'+T('স্বাগতম','Welcome to')+' '+esc(brand())+'</h2><p class="serif big">'+shortAbout()+'</p><a class="down" data-go="projects"><i class="fa-solid fa-angle-down"></i></a></div>'},

  features:function(el){
    if(S.showHl===false){el.hidden=true;return}
    el.className='sec';
    el.innerHTML='<div class="wrap"><h2 class="m-title font-alt">'+T('কেন '+esc(brand()),'Why '+esc(brand()))+'</h2><p class="m-sub serif">'+T('আপনার বাসাকে করুন আরও স্মার্ট ও আরামদায়ক।','Make your home smarter and more comfortable.')+'</p><div class="fx feats" style="--n:4">'+
      hlItems().map(function(a){return '<div class="feat"><div class="feat-ic">'+esc(a[0])+'</div><h3 class="feat-t font-alt">'+T(esc(a[1]),esc(a[3]||a[1]))+'</h3><p>'+T(esc(a[2]),esc(a[4]||a[2]))+'</p></div>'}).join('')+'</div></div>'},

  projects:function(el){
    el.className='sec'+(el.dataset.soft?' sec-soft':'');
    var style=el.dataset.style==='items'?'items':'tiles';
    var tb=el.dataset.tbn?T(esc(el.dataset.tbn),esc(el.dataset.ten||el.dataset.tbn)):T('আমাদের প্রজেক্ট','Our Projects');
    var cats=[];P.forEach(function(p){if(p.cat&&cats.indexOf(p.cat)<0)cats.push(p.cat)});
    var cols=P.length<=2?2:(P.length===4?4:3);
    el.innerHTML='<div class="wrap"><h2 class="m-title font-alt">'+tb+'</h2><p class="m-sub serif">'+T('ক্লিক করে বিস্তারিত দেখুন ও অর্ডার করুন','Click to see details and order')+'</p>'+
      (cats.length>1?'<ul class="filter font-alt"><li><a data-cat="" class="on">'+T('সব','All')+'</a></li>'+cats.map(function(c){return '<li><a data-cat="'+esc(c)+'">'+esc(c)+'</a></li>'}).join('')+'</ul>':'')+
      '<div class="fx'+(style==='items'?'':' works')+'" style="--n:'+cols+'" id="pgrid-'+el.id+'"></div><p class="empty" id="pnone-'+el.id+'" hidden>'+T('শীঘ্রই প্রজেক্ট যোগ করা হবে।','Projects coming soon.')+'</p></div>';
    var fill=function(c){
      var list=P.filter(function(p){return !c||p.cat===c});
      $('#pgrid-'+el.id).innerHTML=list.map(style==='items'?card:tile).join('');
      $('#pnone-'+el.id).hidden=list.length>0};
    fill('');
    el.addEventListener('click',function(e){
      var a=e.target.closest('[data-cat]');if(!a)return;
      el.querySelectorAll('[data-cat]').forEach(function(x){x.classList.toggle('on',x===a)});
      fill(a.dataset.cat)})},

  cta:function(el){
    el.className='band';
    el.innerHTML='<div class="wrap band-in"><div><h3>'+T('আরও জানতে চান?','Want to know more?')+'</h3><p class="small font-alt">'+T('প্রশ্ন বা অর্ডারের জন্য যোগাযোগ করুন','Contact us for questions or orders')+'</p></div><a class="btn btn-w" data-go="contact">'+T('যোগাযোগ করুন','Contact us')+'</a></div>'},

  faq:function(el){
    if(S.showFaq===false){el.hidden=true;return}
    el.className='sec sec-soft';
    el.innerHTML='<div class="wrap"><h2 class="m-title font-alt">'+T('প্রশ্নোত্তর','FAQ')+'</h2><div class="faq">'+
      lines(S.faq||DFQ).map(function(l){var a=l.split('|');return '<details><summary>'+T(esc(a[0]),esc(a[2]||a[0]))+'</summary><p>'+T(esc(a[1]),esc(a[3]||a[1]))+'</p></details>'}).join('')+'</div></div>'},

  about:function(el){
    el.className='sec center';
    el.innerHTML='<div class="wrap narrow"><h2 class="m-title font-alt">'+T('আমাদের সম্পর্কে','About Us')+'</h2><h3 class="owner">'+(S.owner?esc(S.owner):T('মোহাম্মদ মোবারক ইসলাম ঈদুল','Mohammad Mobarak Islam Eidul'))+'</h3><p class="about-tx">'+aboutT()+'</p>'+socials('c dark')+'</div>'},

  contact:function(el){
    el.className='sec sec-soft';
    var wa='+'+waNum();
    el.innerHTML='<div class="wrap"><h2 class="m-title font-alt">'+T('যোগাযোগ','Get in Touch')+'</h2><form id="cf" class="tform">'+
      '<label>'+T('আপনার নাম','Your name')+'</label><input name="n" required maxlength="100">'+
      '<label>'+T('ফোন নম্বর','Phone')+'</label><input name="p" type="tel" required maxlength="20">'+
      '<label>'+T('আপনার বার্তা','Your message')+'</label><textarea name="m" rows="5" required maxlength="1500"></textarea>'+
      '<button class="btn btn-b block" type="submit">'+T('পাঠান','Send')+'</button></form>'+
      '<div class="fx cinfo" style="--n:3"><div><i class="fa-brands fa-whatsapp"></i><h4>WhatsApp</h4><a href="'+waLink('আসসালামু আলাইকুম')+'" target="_blank" rel="noopener">'+esc(wa)+'</a></div>'+
      (S.em?'<div><i class="fa-solid fa-envelope"></i><h4>Email</h4><a href="mailto:'+esc(S.em)+'">'+esc(S.em)+'</a></div>':'')+
      (S.addr?'<div><i class="fa-solid fa-location-dot"></i><h4>'+T('ঠিকানা','Address')+'</h4>'+esc(S.addr)+'</div>':'')+'</div></div>'}
};

/* ========== নেভিগেশন ও ফুটার ========== */
function chrome(page){
  var b=esc(brand()),logo=S.logo||'logo.png';
  var items=(page.nav||[['projects','প্রজেক্ট','Projects'],['faq','প্রশ্নোত্তর','FAQ'],['about','আমাদের সম্পর্কে','About'],['contact','যোগাযোগ','Contact']])
    .filter(function(n){var e=document.getElementById(n[0]);return e&&!e.hidden});
  $('#nav').innerHTML='<div class="wrap nav-in"><a class="brand" href="#/" data-home><img src="'+esc(logo)+'" alt="" onerror="this.style.display=\'none\'"><span>'+b+'</span></a><button class="burger" aria-label="Menu"><span></span><span></span><span></span></button><nav class="menu">'+
    items.map(function(n){return '<a data-go="'+n[0]+'">'+T(n[1],n[2])+'</a>'}).join('')+'<button class="lang" id="langBtn">English</button></nav></div>';

  var cats={};P.forEach(function(p){if(p.cat)cats[p.cat]=(cats[p.cat]||0)+1});
  var ck=Object.keys(cats);
  var col3=ck.length?'<h5>'+T('ক্যাটাগরি','Categories')+'</h5><ul>'+ck.map(function(c){return '<li><a data-catgo="'+esc(c)+'">» '+esc(c)+' - '+cats[c]+'</a></li>'}).join('')+'</ul>'
    :'<h5>'+T('লিংক','Links')+'</h5><ul>'+items.map(function(n){return '<li><a data-go="'+n[0]+'">» '+T(n[1],n[2])+'</a></li>'}).join('')+'</ul>';
  var latest=P.slice(0,2).map(function(p){var s=img0(p);return '<a class="fmini" href="#/p/'+p.id+'">'+(s?'<img src="'+s+'" alt="">':'<div class="ph"><i class="fa-solid fa-house-signal"></i></div>')+'<div><div style="color:#fff">'+nm(p)+'</div><div>'+priceH(p)+'</div></div></a>'}).join('');
  $('#foot').innerHTML='<div class="wrap"><div class="fw">'+
    '<div><h5>'+T('আমাদের সম্পর্কে','About')+' '+b+'</h5><p style="color:#fff">'+shortAbout()+'</p></div>'+
    '<div><h5>'+T('যোগাযোগ','Contact')+'</h5><p style="color:#fff">WhatsApp: +'+esc(waNum())+(S.em?'<br>Email: '+esc(S.em):'')+(S.addr?'<br>'+esc(S.addr):'')+'</p></div>'+
    '<div>'+col3+'</div>'+
    '<div><h5>'+T('নতুন প্রজেক্ট','Latest Projects')+'</h5>'+(latest||'<p>—</p>')+'</div></div>'+
    '<div class="fbar"><span>© '+new Date().getFullYear()+' '+b+(S.owner?' · '+esc(S.owner):'')+'</span>'+socials()+'</div></div>';

  var fab=document.createElement('a');fab.className='fab';fab.target='_blank';fab.rel='noopener';fab.href=waLink('আসসালামু আলাইকুম, '+brand()+' এর প্রোডাক্ট সম্পর্কে জানতে চাই।');fab.innerHTML='<i class="fa-brands fa-whatsapp"></i>';document.body.appendChild(fab);
  var m=document.createElement('div');m.className='modal';m.id='oov';m.innerHTML='<div class="modal-box"><button class="mx" data-close>✕</button><div id="obody"></div></div>';document.body.appendChild(m)}

/* ========== রাউটার ও প্রজেক্ট ডিটেইল ========== */
function navState(){var n=$('#nav');if(n)n.classList.toggle('solid',window.scrollY>40||document.body.classList.contains('is-detail'))}
function route(first){
  var m=location.hash.match(/^#\/p\/(.+)$/),p=m&&byId(decodeURIComponent(m[1]));
  var home=$('#home'),det=$('#detail');
  if(p){
    if(!home.hidden)homeY=window.scrollY;
    home.hidden=true;det.hidden=false;document.body.classList.add('is-detail');detail(p);window.scrollTo(0,0);
    document.title=p.bn+' - '+brand()}
  else{
    var was=!det.hidden;
    home.hidden=false;det.hidden=true;document.body.classList.remove('is-detail');
    document.title=brand()+' - Smart Home Automation';
    if(was)window.scrollTo(0,homeY||0);
    else if(!first)window.scrollTo(0,0)}
  navState()}

function detail(p){
  var imgs=p.imgs||[];
  var main=imgs.length?'<img id="mainImg" src="'+imgs[0]+'" alt="">':ph();
  var ths=imgs.length>1?'<div class="ths">'+imgs.map(function(s,i){return '<img data-th src="'+s+'" alt=""'+(i===0?' class="on"':'')+'>'}).join('')+'</div>':'';
  var tabs=[];
  if(p.bnL||p.enL||p.bnD)tabs.push(['d',T('বিবরণ','Description'),'<p>'+T(br(p.bnL||p.bnD||''),br(p.enL||p.enD||p.bnL||p.bnD||''))+'</p>']);
  if((p.spec||[]).length)tabs.push(['s',T('স্পেসিফিকেশন','Specifications'),'<table class="sp">'+p.spec.map(function(l){var i=l.indexOf(':');return i<0?'':'<tr><td>'+esc(l.slice(0,i))+'</td><td>'+esc(l.slice(i+1).trim())+'</td></tr>'}).join('')+'</table>']);
  if((p.feat||[]).length)tabs.push(['f',T('ফিচার','Features'),'<ul class="ft">'+p.feat.map(function(f){return '<li>'+esc(f)+'</li>'}).join('')+'</ul>']);
  var tabH=tabs.length?'<div class="tabs">'+tabs.map(function(t,i){return '<a data-tab="'+t[0]+'"'+(i===0?' class="on"':'')+'>'+t[1]+'</a>'}).join('')+'</div>'+tabs.map(function(t,i){return '<div class="tabp" data-tp="'+t[0]+'"'+(i===0?'':' hidden')+'>'+t[2]+'</div>'}).join(''):'';
  var rel=P.filter(function(x){return x.id!==p.id}).slice(0,4);
  var relH=rel.length?'<div class="rel"><h2 class="m-title font-alt">'+T('আরও প্রজেক্ট','More Projects')+'</h2><div class="fx" style="--n:4">'+rel.map(card).join('')+'</div></div>':'<div style="height:90px"></div>';
  var buy=p.ordr===false?'':'<input class="qty" id="dq" type="number" min="1" max="50" value="1"><button class="btn btn-b" data-order="'+p.id+'">'+T('এখনই অর্ডার করুন','Order now')+'</button>';
  $('#detail').innerHTML='<div class="wrap"><div class="crumb"><a href="#/">← '+T('সব প্রজেক্ট','All projects')+'</a></div><div class="pd"><div><div class="pd-img">'+main+'</div>'+ths+'</div><div>'+
    '<h1 class="p-title">'+nm(p)+'</h1>'+(p.cat?'<div class="p-cat">'+esc(p.cat)+'</div>':'')+
    '<div class="p-price">'+priceH(p)+(p.old?'<del>'+money(p.old)+'</del>':'')+'</div><p>'+T(br(p.bnD||''),br(p.enD||p.bnD||''))+'</p>'+
    '<div class="p-buy">'+buy+'<a class="btn btn-wa" target="_blank" rel="noopener" href="'+waLink('আসসালামু আলাইকুম, আমি এই প্রজেক্ট সম্পর্কে জানতে চাই: '+p.bn)+'"><i class="fa-brands fa-whatsapp"></i> WhatsApp</a></div></div></div>'+tabH+relH+'</div>'}

/* ========== অর্ডার ========== */
function openOrder(id,qty){
  var opts=P.filter(function(p){return p.ordr!==false}).map(function(p){return '<option value="'+p.id+'"'+(p.id===id?' selected':'')+'>'+esc(p.bn)+(p.price?' - '+money(p.price):'')+'</option>'}).join('');
  $('#obody').innerHTML='<h3>'+T('অর্ডার ফর্ম','Order Form')+'</h3><form id="ofm" class="tform">'+
  '<label>'+T('প্রোডাক্ট','Product')+'</label><select name="pr">'+opts+'</select>'+
  '<label>'+T('পরিমাণ','Quantity')+'</label><input name="q" type="number" min="1" max="50" value="'+(qty||1)+'" required>'+
  '<label>'+T('আপনার নাম','Your name')+'</label><input name="cn" required maxlength="100">'+
  '<label>'+T('মোবাইল নম্বর','Mobile number')+'</label><input name="ph" type="tel" placeholder="01XXXXXXXXX" required>'+
  '<label>'+T('সম্পূর্ণ ঠিকানা (এলাকা, উপজেলা, জেলা)','Full address')+'</label><textarea name="ad" rows="3" required maxlength="400"></textarea>'+
  '<label>'+T('পেমেন্ট মাধ্যম','Payment method')+'</label><select name="pm"><option>bKash</option><option>Nagad</option><option>Rocket</option></select>'+
  '<label>'+T('পেমেন্টের TrxID (পেমেন্ট করে থাকলে)','Payment TrxID (if paid)')+'</label><input name="tx" maxlength="40">'+
  '<label>'+T('অতিরিক্ত কথা (ঐচ্ছিক)','Note (optional)')+'</label><input name="nt" maxlength="200">'+
  '<button class="btn btn-b block" type="submit">'+T('অর্ডার কনফার্ম করুন','Confirm Order')+'</button></form>';
  $('#ofm').onsubmit=submitOrder;$('#oov').classList.add('open')}

async function submitOrder(e){
  e.preventDefault();var f=e.target.elements;
  var phone=f.ph.value.replace(/[\s+-]/g,'').replace(/^88/,'');
  if(!/^01\d{9}$/.test(phone)){alert('সঠিক ১১ ডিজিটের মোবাইল নম্বর দিন (01XXXXXXXXX)');return}
  var p=byId(f.pr.value);if(!p)return;
  var q=Math.max(1,parseInt(f.q.value)||1),oid='SB'+Date.now().toString().slice(-6);
  var o={no:oid,name:f.cn.value.trim(),phone:phone,addr:f.ad.value.trim(),pay:f.pm.value,trx:f.tx.value.trim(),note:f.nt.value.trim(),
    items:[{id:p.id,name:p.bn,qty:q,price:p.price||0}],total:(p.price||0)*q,status:'new',t:serverTimestamp()};
  var b=e.target.querySelector('[type=submit]');b.disabled=true;
  try{await addDoc(collection(db,'orders'),o);orderDone(o)}
  catch(err){console.error(err);b.disabled=false;alert('অর্ডার পাঠানো যায়নি। আবার চেষ্টা করুন অথবা WhatsApp এ জানান।')}}

function orderDone(o){
  var num={bKash:S.bk,Nagad:S.ng,Rocket:S.rk}[o.pay];
  var payH=num?'<div class="note">'+T('অনুগ্রহ করে এই নম্বরে পেমেন্ট করুন (Send Money), রেফারেন্সে অর্ডার নং দিন:','Please pay to this number (Send Money), use the order no as reference:')+'<div class="pay"><span>'+esc(o.pay)+'</span><span>'+esc(num)+'</span></div></div>':'<div class="note">'+T('পেমেন্টের তথ্য আমরা ফোনে জানাব।','We will share payment details by phone.')+'</div>';
  $('#obody').innerHTML='<div class="ok"><i class="fa-solid fa-circle-check"></i><h3 style="margin:12px 0 8px">'+T('অর্ডার গ্রহণ করা হয়েছে!','Order received!')+'</h3><p>'+T('অর্ডার নং','Order No')+': <b>'+o.no+'</b></p><p style="margin-top:6px">'+T('আমরা শীঘ্রই '+esc(o.phone)+' নম্বরে যোগাযোগ করব।','We will contact you soon on '+esc(o.phone)+'.')+'</p></div>'+payH+
  '<button class="btn btn-d block" style="margin-top:16px" data-close>'+T('বন্ধ করুন','Close')+'</button>'}

/* ========== ইভেন্ট ========== */
function goTo(id){
  var go=function(){var el=document.getElementById(id);if(el)window.scrollTo({top:el.getBoundingClientRect().top+window.scrollY-48,behavior:'smooth'})};
  if(!$('#detail').hidden){location.hash='#/';setTimeout(go,150)}else go()}

function bind(){
  document.addEventListener('click',function(e){
    var t=e.target;
    if(t.closest('.burger')){$('.menu').classList.toggle('open');return}
    var g=t.closest('[data-go]');if(g){$('.menu')&&$('.menu').classList.remove('open');goTo(g.dataset.go);return}
    var cg=t.closest('[data-catgo]');
    if(cg){goTo('projects');setTimeout(function(){var a=document.querySelector('#projects [data-cat="'+cg.dataset.catgo.replace(/"/g,'\\"')+'"]');if(a)a.click()},200);return}
    if(t.closest('[data-home]')){$('.menu')&&$('.menu').classList.remove('open');if(!location.hash||location.hash==='#/')window.scrollTo({top:0,behavior:'smooth'});return}
    if(t.hasAttribute&&t.hasAttribute('data-th')){var mi=$('#mainImg');if(mi)mi.src=t.src;document.querySelectorAll('.ths img').forEach(function(x){x.classList.toggle('on',x===t)});return}
    var tb=t.closest('[data-tab]');
    if(tb){document.querySelectorAll('[data-tab]').forEach(function(x){x.classList.toggle('on',x===tb)});document.querySelectorAll('[data-tp]').forEach(function(x){x.hidden=x.dataset.tp!==tb.dataset.tab});return}
    var od=t.closest('[data-order]');
    if(od){var q=$('#dq');openOrder(od.dataset.order,q?Math.max(1,parseInt(q.value)||1):1);return}
    if(t.closest('[data-close]')||t.id==='oov')$('#oov').classList.remove('open');
    if(t.id==='langBtn'||t.closest('#langBtn')){
      var bn=document.body.classList.contains('lang-bn');
      document.body.classList.toggle('lang-bn',!bn);document.body.classList.toggle('lang-en',bn);
      $('#langBtn').textContent=bn?'বাংলা':'English';
      try{localStorage.setItem('sblang',bn?'en':'bn')}catch(x){}}
  });
  window.addEventListener('hashchange',function(){route()});
  window.addEventListener('scroll',navState,{passive:true});
  var cf=$('#cf');
  if(cf)cf.onsubmit=async function(e){
    e.preventDefault();var f=e.target.elements,b=e.target.querySelector('[type=submit]');b.disabled=true;
    try{await addDoc(collection(db,'messages'),{name:f.n.value.trim(),phone:f.p.value.trim(),msg:f.m.value.trim(),t:serverTimestamp()});
      e.target.reset();alert('ধন্যবাদ! আপনার মেসেজ পাঠানো হয়েছে, আমরা শীঘ্রই যোগাযোগ করব।')}
    catch(x){console.error(x);alert('মেসেজ পাঠানো যায়নি। WhatsApp এ জানান।')}
    b.disabled=false};
  var sl='';try{sl=localStorage.getItem('sblang')||''}catch(x){}
  if(sl==='en'){document.body.classList.remove('lang-bn');document.body.classList.add('lang-en');$('#langBtn').textContent='বাংলা'}}

/* ========== শুরু ========== */
export async function boot(page){
  page=page||{};
  var fail=setTimeout(function(){var l=$('#loader');if(l)l.classList.add('off')},7000);
  await load();
  applyTheme();
  var secs=Object.assign({},COMMON,page.sections||{});
  document.querySelectorAll('[data-sec]').forEach(function(el){
    var f=secs[el.dataset.sec];
    if(f){try{f(el)}catch(e){console.error('section '+el.dataset.sec,e)}}});
  chrome(page);bind();route(true);
  clearTimeout(fail);
  var l=$('#loader');if(l){l.classList.add('off');setTimeout(function(){l.remove()},500)}
  if(page.after)page.after()}
