const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const vm=require('node:vm');
const html=fs.readFileSync(__dirname+'/../web/index.html','utf8');
const source=html.match(/<script>([\s\S]*?)<\/script>/)[1];
// Run the actual application script with a minimal DOM. No browser dependencies.
function app(saved, blocked=false){
 const elements=new Map(), listeners={};
 function element(){return {style:{},dataset:{},value:'',textContent:'',hidden:false,innerHTML:'',scrollTop:0,clientHeight:200,scrollHeight:1000,
  classList:{toggle(){},add(){},remove(){},contains(){return false;}},setAttribute(){},focus(){},click(){},querySelectorAll(){return []},addEventListener(){},scrollTo(v){this.scrollTop=v.top;}};}
 const get=s=>{if(!elements.has(s))elements.set(s,element());return elements.get(s)};
 const storage={value:saved,getItem(){if(blocked)throw Error();return this.value},setItem(k,v){if(blocked)throw Error();this.value=v},removeItem(){this.value=null}};
 const context=vm.createContext({document:{querySelector:get,querySelectorAll(){return []},body:element(),addEventListener(k,v){listeners[k]=v},createElement:element},localStorage:storage,requestAnimationFrame(){},setTimeout(){},clearTimeout(){},confirm(){return true},Blob,URL,console});
 vm.runInContext(source,context);
 return {eval:code=>vm.runInContext(code,context),elements,get,storage,listeners};
}
test('bad persisted types and injected markup do not break startup',()=>{
 for(const value of ['null','[]','42','{bad',JSON.stringify({text:5,speed:'fast',size:null,playing:true,bar:false})]){
  const a=app(value);assert.equal(a.eval('state.playing'),false);assert.equal(a.eval('state.bar'),true);assert.equal(a.eval('state.speed'),40);assert.equal(typeof a.eval('state.text'),'string');
 }
 const a=app(JSON.stringify({text:'<img src=x onerror=alert(1)>',speed:900,size:-50,playing:true}));
 assert.equal(a.eval('state.speed'),300);assert.equal(a.eval('state.size'),12);
 assert.match(a.get('#script').innerHTML,/&lt;img/);assert.doesNotMatch(a.get('#script').innerHTML,/<img/);
});
test('blocked storage leaves prompting and editing usable',()=>{
 const a=app(null,true);a.eval('play(true)');assert.equal(a.eval('state.playing'),true);
 a.get('#ta').value='A new script';a.eval('closeEditor()');assert.equal(a.eval('state.text'),'A new script');
 assert.match(a.get('#storageStatus').textContent,/unavailable/);
});
test('playback is never persisted as playing; navigation pauses',()=>{
 const a=app(null);a.eval('play(true)');assert.equal(JSON.parse(a.storage.value).playing,false);
 a.eval('document.hidden=true');a.listeners.visibilitychange();assert.equal(a.eval('state.playing'),false);
});
test('keyboard shortcuts respect focused controls and modifiers',()=>{
 const a=app(null);let prevented=false;
 const e={key:' ',code:'Space',target:{closest(){return {}}},preventDefault(){prevented=true}};
 a.listeners.keydown(e);assert.equal(a.eval('state.playing'),false);assert.equal(prevented,false);
 e.target.closest=()=>null;e.metaKey=true;a.listeners.keydown(e);assert.equal(a.eval('state.playing'),false);
 e.metaKey=false;a.listeners.keydown(e);assert.equal(a.eval('state.playing'),true);assert.equal(prevented,true);
});
test('scrolling cannot leap across the script after a long frame gap',()=>{
 const a=app(null);a.eval('play(true);tick(1);tick(60001)');assert.ok(a.get('#scroller').scrollTop<=4);
});
test('editor resets position and export uses current draft',()=>{
 const a=app(null);a.get('#scroller').scrollTop=500;a.get('#ta').value='New words';a.eval('closeEditor()');
 assert.equal(a.get('#scroller').scrollTop,0);assert.equal(a.eval('state.text'),'New words');
});
