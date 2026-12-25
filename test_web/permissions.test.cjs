const assert = require('node:assert/strict');
const test = require('node:test');
const fs = require('node:fs');
const vm = require('node:vm');
const code = fs.readFileSync(require('node:path').join(__dirname, '../web/workfolio-permissions.js'), 'utf8');

function bridge({permission, secure = true, supported = true} = {}) {
  let requested = 0;
  const window = {};
  const n = {
    permission: 'default',
    requestPermission: async () => { requested++; return permission; }
  };
  const context = {window, isSecureContext: secure, console};
  if (supported) {
    window.Notification = n;
    context.Notification = n;
  }
  vm.runInNewContext(code, context);
  return { bridge: window.WorkfolioBridge, getRequested: () => requested };
}

test('browser permission grant is returned unchanged, not fabricated push delivery', async () => {
  const b = bridge({permission: 'granted'});
  assert.equal(await b.bridge.enableNotifications(), 'granted');
  assert.equal(b.getRequested(), 1);
});
test('user denial remains denied', async () => {
  const b = bridge({permission: 'denied'});
  assert.equal(await b.bridge.enableNotifications(), 'denied');
  assert.equal(b.getRequested(), 1);
});
test('unsupported/insecure environments do not prompt', async () => {
  const unsupported = bridge({supported:false});
  const insecure = bridge({secure:false, permission:'granted'});
  assert.equal(await unsupported.bridge.enableNotifications(), 'unsupported');
  assert.equal(await insecure.bridge.enableNotifications(), 'unsupported');
  assert.equal(insecure.getRequested(), 0);
});

// Minimal browser harness. Test the actual explicit camera consent flow
// without acquiring a real camera or requiring a browser-specific API.
function cameraBrowser({deny = false, storage = {}} = {}) {
  const data = new Map(Object.entries(storage));
  let requested = 0, stopped = 0;
  class Node {
    constructor(tag) { this.tagName=tag; this.children=[]; this.style={}; this.dataset={}; }
    append(...children) { this.children.push(...children); }
    replaceChildren(...children) { this.children=children; }
    setAttribute() {}
    remove() {}
    async play() {}
  }
  const document = {
    body:new Node('body'), createElement:tag=>new Node(tag),
    createTextNode:text=>({textContent:text}),
    addEventListener(){}, removeEventListener(){}
  };
  const tracks=[{stop(){stopped++;}}];
  const window={isSecureContext:true,addEventListener(){},removeEventListener(){}};
  const context={
    window, document, console,
    sessionStorage:{
      getItem:k=>data.get(k)??null,
      setItem:(k,v)=>data.set(k,v),
      removeItem:k=>data.delete(k)
    },
    navigator:{mediaDevices:{getUserMedia:async()=>{
      requested++;
      if(deny) throw Error('NotAllowedError');
      return {getTracks:()=>tracks};
    }}}
  };
  vm.runInNewContext(code,context);
  function find(node,text) {
    if(node.textContent===text && node.tagName==='button')return node;
    for(const child of node.children??[]) {
      const result=find(child,text);
      if(result)return result;
    }
  }
  return {
    bridge:window.WorkfolioBridge, data,
    getRequested:()=>requested, getStopped:()=>stopped,
    panel:()=>document.body.children.at(-1).children[0],
    button(text){
      const result=find(document.body.children.at(-1),text);
      assert.ok(result,'Expected button: '+text);
      return result;
    },
    has(text){return !!find(document.body.children.at(-1),text);}
  };
}

test('Take photo asks separately after identity camera consent and denial never starts camera', async () => {
  const b=cameraBrowser({storage:{'wf-camera-verification-v2':'session','wf-camera':'session'}});
  const result=b.bridge.camera('photo','en');
  assert.equal(b.getRequested(),0);
  assert.ok(b.has('Allow once'));
  assert.ok(b.has('Allow while using the website'));
  b.button("Don't allow").onclick();
  assert.equal(await result,'');
  assert.equal(b.getRequested(),0);
  assert.equal(b.data.has('wf-camera-media-v2'),false);
});

test('Allow once acquires a camera but does not remember access; Cancel stops tracks', async () => {
  const b=cameraBrowser();
  const result=b.bridge.camera('photo','en');
  await b.button('Allow once').onclick();
  assert.equal(b.getRequested(),1);
  assert.equal(b.data.has('wf-camera-media-v2'),false);
  b.button('Cancel').onclick();
  assert.equal(await result,'');
  assert.equal(b.getStopped(),1);
  const again=b.bridge.camera('photo','en');
  assert.ok(b.has('Allow once'));
  b.button("Don't allow").onclick();
  await again;
});

test('Session camera choice is remembered only after successful browser access and reset clears it', async () => {
  const b=cameraBrowser();
  const result=b.bridge.camera('photo','en');
  await b.button('Allow while using the website').onclick();
  assert.equal(b.data.get('wf-camera-media-v2'),'session');
  assert.equal(b.data.has('wf-camera-verification-v2'),false);
  b.button('Cancel').onclick();
  await result;
  const second=b.bridge.camera('photo','en');
  assert.equal(b.getRequested(),2);
  // Wait for getUserMedia to resolve and the live camera UI to open.
  await Promise.resolve();
  await Promise.resolve();
  b.button('Cancel').onclick();
  await second;
  b.bridge.resetCamera();
  assert.equal(b.data.has('wf-camera-media-v2'),false);
});

test('Browser denial does not persist the session access choice', async () => {
  const b=cameraBrowser({deny:true});
  const result=b.bridge.camera('photo','en');
  await b.button('Allow while using the website').onclick();
  assert.equal(b.getRequested(),1);
  assert.equal(b.data.has('wf-camera-media-v2'),false);
  b.button('Close').onclick();
  await result;
});

test('Photo library consent is independent from camera and lasts only for the tab session', () => {
  const b=cameraBrowser({storage:{'wf-camera-media-v2':'session','wf-camera-verification-v2':'session'}});
  assert.equal(b.bridge.galleryPreference(),false);
  b.bridge.rememberGallery();
  assert.equal(b.bridge.galleryPreference(),true);
  assert.equal(b.data.get('wf-gallery-media-v1'),'session');
  assert.equal(b.data.get('wf-camera-media-v2'),'session');
  assert.equal(b.getRequested(),0);
  const reload=cameraBrowser({storage:Object.fromEntries(b.data)});
  assert.equal(reload.bridge.galleryPreference(),true);
  b.bridge.resetCamera();
  assert.equal(b.bridge.galleryPreference(),false);
  assert.equal(b.data.has('wf-camera-media-v2'),false);
  assert.equal(b.data.has('wf-camera-verification-v2'),false);
});

test('Gallery session consent safely defaults to asking if tab storage is unavailable', () => {
  const b=bridge();
  assert.equal(b.bridge.galleryPreference(),false);
  b.bridge.rememberGallery();
  assert.equal(b.bridge.galleryPreference(),false);
});

test('camera consent matches the full-size media permission panel', async () => {
  const b=cameraBrowser();
  const result=b.bridge.camera('photo','en');
  const panel=b.panel();
  assert.equal(panel.style.width,'min(100%,540px)');
  assert.equal(panel.style.padding,'20px');
  assert.equal(panel.style.borderRadius,'24px');
  assert.equal(panel.style.background,'#f7fbff');
  assert.equal(panel.children[0].style.font,'700 22.5px/1.25 Roboto,Arial,sans-serif');
  assert.equal(b.button('Allow while using the website').style.background,'#0f357d');
  for (const label of ['Allow while using the website','Allow once',"Don't allow"]) {
    assert.equal(b.button(label).style.minHeight,'44px');
    assert.equal(b.button(label).style.borderRadius,'12px');
    assert.equal(b.button(label).style.font,'600 15px/1.3 Roboto,Arial,sans-serif');
  }
  assert.equal(b.button('Allow once').style.background,'#fff');
  assert.equal(b.button("Don't allow").style.background,'#fff');
  b.button("Don't allow").onclick();
  assert.equal(await result,'');
  assert.equal(b.getRequested(),0);
});

test('camera permission uses matching dark colors and RTL without changing consent', async () => {
  const b=cameraBrowser();
  const result=b.bridge.camera('front','ar',true);
  const panel=b.panel();
  assert.equal(panel.dir,'rtl');
  assert.equal(panel.style.background,'#192b40');
  assert.equal(panel.style.color,'#f5f9fd');
  assert.equal(panel.children[0].style.color,'#b9daff');
  assert.equal(b.button('السماح أثناء استخدام الموقع').style.background,'#b9daff');
  assert.equal(b.button('السماح مرة واحدة').style.background,'#263a52');
  b.button('عدم السماح').onclick();
  assert.equal(await result,'');
  assert.equal(b.getRequested(),0);
});
