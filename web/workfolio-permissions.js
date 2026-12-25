(() => {
  'use strict';
  // Keep the app-level consent separate for identity documents and regular
  // photos. A browser-level camera grant is still managed by the browser.
  const cameraConsentKey = kind => kind === 'front' || kind === 'back' || kind === 'selfie'
    ? 'wf-camera-verification-v2' : 'wf-camera-media-v2';
  const cameraPreference = kind => { try { return sessionStorage.getItem(cameraConsentKey(kind)) === 'session'; } catch { return false; } };
  const rememberCamera = kind => { try { sessionStorage.setItem(cameraConsentKey(kind),'session'); } catch {} };
  const forgetCamera = kind => { try { sessionStorage.removeItem(cameraConsentKey(kind)); } catch {} };
  // File inputs grant access only to the user's chosen image. This is an
  // independent Workfolio consent preference, not a browser permission.
  const galleryConsentKey = 'wf-gallery-media-v1';
  const galleryPreference = () => { try { return sessionStorage.getItem(galleryConsentKey) === 'session'; } catch { return false; } };
  const rememberGallery = () => { try { sessionStorage.setItem(galleryConsentKey,'session'); } catch {} };
  const resetCamera = () => {
    forgetCamera('front'); forgetCamera('photo');
    // Remove the old global consent too; it must not carry into either scope.
    try { sessionStorage.removeItem('wf-camera'); sessionStorage.removeItem(galleryConsentKey); } catch {}
  };
  const element = (tag, text, style) => {
    const el = document.createElement(tag); if (text) el.textContent = text;
    if (style) Object.assign(el.style,style); return el;
  };
  // Keep these measurements/colors in sync with MediaPermissionStyle.
  // These are presentation tokens only; consent and browser access are unchanged.
  const permissionPalette = dark => dark
    ? {panel:'#192b40',text:'#f5f9fd',accent:'#b9daff',onPrimary:'#0f357d',secondary:'#263a52',line:'#516982'}
    : {panel:'#f7fbff',text:'#192b40',accent:'#0f357d',onPrimary:'#fff',secondary:'#fff',line:'#b7cadf'};
  const permissionButton = (label, primary, fn, colors) => {
    const b=element('button',label,{
      border: primary?'0':'1px solid '+colors.line,
      background:primary?colors.accent:colors.secondary,
      color:primary?colors.onPrimary:colors.accent,
      boxSizing:'border-box',minHeight:'44px',
      padding:'12px 16px',borderRadius:'12px',
      font:'600 15px/1.3 Roboto,Arial,sans-serif',cursor:'pointer'
    });
    b.type='button'; b.onclick=fn; return b;
  };
  // Lightweight capture quality check, not a liveness or identity classifier.
  function quality(data,w,h) {
    let sum=0, dark=0, light=0, detail=0, count=0;
    const gray=(i)=>.2126*data[i]+.7152*data[i+1]+.0722*data[i+2];
    for(let y=1;y<h-1;y+=2) for(let x=1;x<w-1;x+=2) {
      const i=(y*w+x)*4, v=gray(i); sum+=v; dark+=v<30; light+=v>245;
      detail+=Math.abs(v-gray(i+4))+Math.abs(v-gray(i+w*4));count++;
    }
    const mean=sum/count;
    return {lighting:mean>=65&&mean<=220&&dark/count<.45&&light/count<.38, sharpness:detail/count>=5};
  }
  function cardEdges(data,w,h) {
    // Check contrast near the four guide edges. This is advisory; a reviewer
    // must confirm document completeness, correct side, and authenticity.
    const luminance=(x,y)=>{const i=(y*w+x)*4;return .2126*data[i]+.7152*data[i+1]+.0722*data[i+2];};
    const line=(horizontal, fraction)=>{
      let best=0;
      for(let d=-8;d<=8;d+=2){
        let score=0,n=0;
        if(horizontal) {
          const y=Math.round(h*fraction)+d;
          if(y<3||y>=h-3)continue;
          for(let x=Math.round(w*.16);x<w*.84;x+=3){score+=Math.abs(luminance(x,y-2)-luminance(x,y+2));n++;}
        } else {
          const x=Math.round(w*fraction)+d;
          if(x<3||x>=w-3)continue;
          for(let y=Math.round(h*.16);y<h*.84;y+=3){score+=Math.abs(luminance(x-2,y)-luminance(x+2,y));n++;}
        }
        best=Math.max(best,score/Math.max(1,n));
      }
      return best>=9;
    };
    return [line(true,.16),line(true,.84),line(false,.08),line(false,.92)].filter(Boolean).length>=3;
  }
  let activeCamera=false;
  function capture(kind, locale, dark = false) {
    if(activeCamera) return Promise.resolve('');
    if(!window.isSecureContext || !navigator.mediaDevices?.getUserMedia) return Promise.reject(Error('Camera needs HTTPS and a supported browser.'));
    activeCamera=true;
    const ar=locale==='ar';
    const t=(en,a)=>ar?a:en;
    const colors=permissionPalette(dark);
    const button=(label,primary,fn)=>permissionButton(label,primary,fn,colors);
    const heading=(label,bottom=10)=>element('h2',label,{
      margin:'0 0 '+bottom+'px',color:colors.accent,
      font:'700 22.5px/1.25 Roboto,Arial,sans-serif'
    });
    const card=kind==='front'||kind==='back';
    const selfie=kind==='selfie';
    const identity=card||selfie;
    return new Promise((resolve,reject)=>{
      let stream, closed=false, busy=false;
      const overlay=element('div','',{position:'fixed',inset:'0',zIndex:'2147483647',background:'rgba(12,25,43,.72)',display:'grid',placeItems:'center',padding:'12px',boxSizing:'border-box'});
      const panel=element('section','',{background:colors.panel,color:colors.text,borderRadius:'24px',width:'min(100%,540px)',maxHeight:'calc(100dvh - 24px)',overflow:'auto',padding:'20px',boxSizing:'border-box',font:'15px/1.35 Roboto,Arial,sans-serif',boxShadow:'0 12px 50px #0005'});
      panel.dir=ar?'rtl':'ltr';panel.setAttribute('role','dialog');panel.setAttribute('aria-modal','true'); panel.setAttribute('aria-label',t('Camera access','الوصول للكاميرا'));
      overlay.append(panel); document.body.append(overlay);
      const close=(result, error)=>{
        if(closed)return;closed=true;activeCamera=false;stream?.getTracks().forEach(track=>track.stop());
        document.removeEventListener('keydown',onKey); window.removeEventListener('pagehide',onPageHide); window.removeEventListener('popstate',onPageHide); overlay.remove(); error?reject(error):resolve(result);
      };
      const onKey=e=>{if(e.key==='Escape') close('');};
      const onPageHide=()=>close('');
      document.addEventListener('keydown',onKey);window.addEventListener('pagehide',onPageHide);window.addEventListener('popstate',onPageHide);
      const title=kind==='front'?t('Capture the front of your ID','صوّري وش البطاقة'):kind==='back'?t('Capture the back of your ID','صوّري ظهر البطاقة'):selfie?t('Capture your selfie','التقطي صورة لوجهك'):t('Take a photo','التقطي صورة');
      const requestCamera=async(remember=false)=>{
        panel.replaceChildren(heading(title),element('p',t('Opening camera…','جاري تشغيل الكاميرا…')),button(t('Cancel','إلغاء'),false,()=>close('')));
        try {
          const acquired=await navigator.mediaDevices.getUserMedia({audio:false,video:{facingMode:{ideal:selfie?'user':'environment'},width:{ideal:1280},height:{ideal:960}}});
          if(closed){acquired.getTracks().forEach(track=>track.stop());return;}
          stream=acquired;
          if(remember)rememberCamera(kind);
          const video=element('video','',{width:'100%',height:'100%',objectFit:'cover',display:'block'});
          video.autoplay=true;video.muted=true;video.playsInline=true;video.srcObject=stream;
          const view=element('div','',{position:'relative',overflow:'hidden',background:'#101722',borderRadius:'16px',aspectRatio:card?'4 / 3':'1 / 1'});
          view.append(video);
          const frame=element('div','',{position:'absolute',left:card?'8%':'20%',right:card?'8%':'20%',top:card?'16%':'8%',bottom:card?'16%':'8%',border:'3px dashed #fff',borderRadius:card?'10px':'50%',boxShadow:'0 0 0 900px rgba(0,0,0,.28)',pointerEvents:'none'});
          if(identity) view.append(frame);
          const status=element('p',identity?t('Keep the whole card/face inside the guide. Use even light.','خلي البطاقة أو الوجه بالكامل داخل الإطار وفي إضاءة مناسبة.'):t('Frame your photo, then capture.','ظبطي الصورة وبعدين التقطيها.'),{minHeight:'42px',lineHeight:'1.5'});
          status.setAttribute('role','status');
          const label=element('label',null,{display:'flex',gap:'8px',alignItems:'start',margin:'10px 0'});
          const check=element('input');check.type='checkbox';
          label.append(check,document.createTextNode(card?t('The correct side is completely inside the frame.','الوجه الصحيح للبطاقة بالكامل داخل الإطار.'):t('My face is unobstructed and inside the guide.','وجهي واضح وداخل الإطار.')));
          const row=element('div',null,{display:'flex',gap:'8px',justifyContent:'flex-end',flexWrap:'wrap'});
          const snap=button(t('Capture','التقاط'),true,async()=>{
            if(busy||closed)return;
            if(identity&&!check.checked){status.textContent=t('Confirm the position before capturing.','أكدي وضع الصورة قبل الالتقاط.');return;}
            if(video.readyState<2||!video.videoWidth){status.textContent=t('Camera is still loading.','الكاميرا لسه بتفتح.');return;}
            busy=true;snap.disabled=true;
            let accepted=false;
            try {
              const vw=video.videoWidth,vh=video.videoHeight,vr=view.clientWidth/view.clientHeight;
              const sw=Math.min(vw,vh*vr),sh=sw/vr;
              const c=document.createElement('canvas');c.width=Math.min(1280,Math.round(sw));c.height=Math.round(c.width/vr);
              const ctx=c.getContext('2d');
              ctx.drawImage(video,(vw-sw)/2,(vh-sh)/2,sw,sh,0,0,c.width,c.height);
              if (identity) {
                const sample=document.createElement('canvas');sample.width=240;sample.height=Math.round(240/vr);
                const sc=sample.getContext('2d',{willReadFrequently:true});sc.drawImage(c,0,0,sample.width,sample.height);
                const pixels=sc.getImageData(0,0,sample.width,sample.height).data;
                const q=quality(pixels,sample.width,sample.height);
                if(!q.lighting){status.textContent=t('Lighting is uneven, too dark or too bright. Retake.','الإضاءة مش مناسبة. جربي تاني.');return;}
                if(!q.sharpness){status.textContent=t('Photo looks blurry. Hold still and retake.','الصورة مش واضحة. ثبتي الكاميرا وجربي تاني.');return;}
                // FaceDetector is not universally available. Never claim face
                // matching or liveness from browser heuristics.
                if(selfie && 'FaceDetector' in window) {
                try {
                  const faces=await new window.FaceDetector({maxDetectedFaces:2,fastMode:true}).detect(c);
                  const f=faces[0]?.boundingBox;
                  if(faces.length!==1||!f||f.width<c.width*.19||f.width>c.width*.72||Math.abs((f.x+f.width/2)/c.width-.5)>.22||Math.abs((f.y+f.height/2)/c.height-.5)>.27){
                    status.textContent=t('Position one clearly visible face inside the guide.','خلي وش واحد واضح داخل الإطار.');return;
                  }
                } catch { /* Manual review is required when detector unavailable. */ }
              }
              if(card && !cardEdges(pixels,sample.width,sample.height)) {
                // Avoid falsely rejecting legitimate IDs with weak edges; offer
                // a retake and explicit manual review confirmation.
                if(snap.dataset.confirmed!=='yes') {
                  status.textContent=t('Card edges could not be confirmed. Realign or capture again for manual review.','لم نقدر نتأكد من حدود البطاقة. ظبطي مكانها أو التقطي تاني للمراجعة اليدوية.');
                  snap.dataset.confirmed='yes';return;
                }
              }
              }
              // Stop the camera as soon as we have an accepted frame. Encoding
              // happens asynchronously; no analysis or pixel loop runs on
              // general photos and no camera is kept active during encoding.
              if(closed)return;
              accepted=true;
              stream?.getTracks().forEach(track=>track.stop());
              status.textContent=t('Saving photo…','جاري حفظ الصورة…');
              const blob=await new Promise(resolve=>c.toBlob(resolve,'image/jpeg',.85));
              if(closed)return;
              if(!blob)throw Error('Unable to encode photo');
              const encoded=await new Promise((resolve,reject)=>{
                const reader=new FileReader();
                reader.onload=()=>resolve(String(reader.result).split(',')[1]||'');
                reader.onerror=reject;
                reader.readAsDataURL(blob);
              });
              if(!closed)close(encoded);
            } catch {
              if(accepted) {
                close('',Error('Unable to save photo. Please retry.'));
              } else {
                status.textContent=t('Could not inspect this photo. Try again.','مقدرناش نفحص الصورة. جربي تاني.');
              }
            }
            finally{busy=false;snap.disabled=false;}
          });
          row.append(button(t('Cancel','إلغاء'),false,()=>close('')),snap);
          panel.replaceChildren(heading(title,12),view,status,...(identity?[label]:[]),row);
          await video.play();
        } catch(error) {
          // Do not retain consent if permission was denied, or keep a stream
          // alive when the camera could not start.
          forgetCamera(kind);
          stream?.getTracks().forEach(track=>track.stop());
          if(!closed){panel.replaceChildren(heading(t('Camera unavailable','الكاميرا غير متاحة')),element('p',t('Check browser camera permissions, then try again.','راجعي صلاحية الكاميرا من إعدادات المتصفح وجربي تاني.')),button(t('Close','إغلاق'),false,()=>close('')));}
        }
      };
      if(cameraPreference(kind)) {
        requestCamera();
      } else {
        panel.append(
          heading(t('Allow camera access','السماح بالوصول للكاميرا'),0),
          element('p',identity
            ? t('Workfolio needs the camera to capture your verification photos. Your browser may ask separately.','Workfolio محتاج الكاميرا لصور التحقق من الهوية. المتصفح ممكن يطلب إذن منفصل.')
            : t('Workfolio needs the camera to take a photo for your profile or portfolio. Your browser may ask separately.','Workfolio محتاج الكاميرا لالتقاط صورة للبروفايل أو البورتفوليو. المتصفح ممكن يطلب إذن منفصل.'),
            {margin:'16px 0 22px',lineHeight:'1.35'})
        );
        const choices=element('div',null,{display:'grid',gap:'9px'});
        choices.append(
          button(t('Allow while using the website','السماح أثناء استخدام الموقع'),true,()=>requestCamera(true)),
          button(t('Allow once','السماح مرة واحدة'),false,()=>requestCamera(false)),
          button(t("Don't allow",'عدم السماح'),false,()=>close(''))
        );
        panel.append(choices);
      }
    });
  }
  async function enableNotifications() {
    if(!('Notification' in window)||!isSecureContext)return 'unsupported';
    return Notification.requestPermission();
  }
  window.WorkfolioBridge = {
    camera:capture,
    notificationPermission:()=>('Notification' in window?Notification.permission:'unsupported'),
    enableNotifications,
    galleryPreference,
    rememberGallery,
    resetCamera
  };
  // Expose pure checks only to node tests, not as verification authority.
  if(typeof module==='object' && module.exports) module.exports={quality,cardEdges,cameraConsentKey,cameraPreference,rememberCamera,resetCamera};
})();
