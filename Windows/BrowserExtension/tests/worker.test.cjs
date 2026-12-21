"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const vm = require("node:vm");
const fs = require("node:fs");
const source = fs.readFileSync(__dirname + "/../addon/worker.js", "utf8");
const manifest = require("../addon/manifest.json");
const run = "0123456789abcdef0123456789abcdef";
const wait = () => new Promise(resolve => setImmediate(resolve));

function event() {
  let handler;
  return { addListener(fn) { handler = fn; }, fire(...args) { handler(...args); } };
}
function mock(addresses) {
  const removed = [], messages = [];
  const tabs = addresses.map((url,index) => ({id:100+index,index,windowId:9,url,status:"complete"}));
  const port = {
    onDisconnect:event(), onMessage:event(), disconnect() { this.onDisconnect.fire(); },
    postMessage(m) { messages.push(structuredClone(m)); }
  };
  const chrome = {
    action:{onClicked:event(),setBadgeText() {},setTitle() {}},
    runtime:{connectNative(name) { assert.equal(name,"com.federfuchs.youtube"); return port; }},
    windows:{get:async () => ({type:"normal",left:1,top:2,width:1024,height:768,focused:true})},
    tabs:{
      query:async () => structuredClone(tabs),
      get:async id => structuredClone(tabs.find(t=>t.id===id)),
      remove:async id => {
        removed.push(id);
        chrome.tabs.onRemoved.fire(id);
        tabs.splice(tabs.findIndex(t=>t.id===id),1);
      },
      onUpdated:event(), onRemoved:event(), onMoved:event(), onReplaced:event(), onDetached:event()
    }
  };
  vm.runInNewContext(source,{chrome,URL});
  assert.equal(messages.length,0);
  chrome.action.onClicked.fire();
  function send(type,serial=1) {
    port.onMessage.fire({type,run,serial});
    return wait();
  }
  return {chrome,port,tabs,removed,messages,send};
}
test("no tab-wide, storage, script or wildcard permissions",()=>{
  assert.deepEqual(manifest.permissions,["nativeMessaging"]);
  assert.equal(manifest.content_scripts,undefined);
  assert.equal(manifest.incognito,"not_allowed");
  for(const pattern of manifest.host_permissions)
    assert.match(pattern,/^https?:\/\/(?:(?:www\.|m\.)?youtube\.com|(?:www\.)?youtu\.be)\/\*$/);
});
test("only normal YouTube, transient positions, right-to-left and exact counts",async()=>{
  const b=mock(["https://www.youtube.com/watch?v=example","http://m.youtube.com/", "https://youtu.be/x",
    "https://youtube.com.evil.example/","https://music.youtube.com/","https://example.com/?youtube.com",
    "https://studio.youtube.com/", "ftp://youtube.com/","https://user@youtube.com/", undefined]);
  await b.send("ready");
  assert.deepEqual(b.messages,[]);
  await b.send("scan");
  assert.deepEqual(b.messages[0],{type:"target",run,serial:1,closed:false,index:2,count:10,
    left:1,top:2,width:1024,height:768,focused:true});
  for (const serial of [1,2,3]) await b.send("hit",serial);
  assert.deepEqual(b.removed,[102,101,100]);
  assert.deepEqual(b.messages.at(-1),{type:"done",run,closed:true});
  assert.ok(!JSON.stringify(b.messages).includes("youtube"));
});
for (const change of ["navigated","hidden","moved","incognito","pending","updated","replaced","cancelled","disconnect"]) {
  test("skip on "+change,async()=>{
    const b=mock(["https://www.youtube.com/watch?v=1"]);
    await b.send("scan");
    assert.equal(b.messages[0].type,"target");
    const tab=b.tabs[0];
    if(change==="navigated") tab.url="https://example.com/";
    if(change==="hidden") delete tab.url;
    if(change==="moved") tab.index=1;
    if(change==="incognito") tab.incognito=true;
    if(change==="pending") tab.pendingUrl="https://example.com/";
    if(change==="updated") b.chrome.tabs.onUpdated.fire(tab.id,{url:"https://www.youtube.com/watch?v=2"});
    if(change==="replaced") b.chrome.tabs.onReplaced.fire(999,tab.id);
    if(change==="cancelled") await b.send("cancel");
    if(change==="disconnect") b.chrome.action.onClicked.fire();
    await b.send("hit");
    assert.deepEqual(b.removed,[]);
  });
}
test("cancellation while the final browser recheck is pending",async()=>{
  const b=mock(["https://www.youtube.com/"]);
  await b.send("scan");
  await b.send("hit",99);
  assert.deepEqual(b.removed,[]);
  let resume;
  b.chrome.tabs.get=()=>new Promise(resolve=>{ resume=resolve; });
  await b.send("hit");
  await b.send("cancel");
  resume(b.tabs[0]);
  await wait();
  assert.deepEqual(b.removed,[]);
});
