const assert = require('node:assert/strict');
const test = require('node:test');
const fs = require('node:fs');
const vm = require('node:vm');
const context = {window:{ workfolioConfig:{} }, module:{exports:{}}, console};
vm.runInNewContext(fs.readFileSync(require('node:path').join(__dirname,'../web/workfolio-permissions.js'),'utf8'),context);
const {quality,cardEdges} = context.module.exports;
function sample(width,height,fn){
  const data=new Uint8ClampedArray(width*height*4);
  for(let y=0;y<height;y++)for(let x=0;x<width;x++){
    let i=(y*width+x)*4,v=fn(x,y);data[i]=data[i+1]=data[i+2]=v;data[i+3]=255;
  }
  return data;
}
test('dark and overexposed captures rejected',()=>{
  assert.equal(quality(sample(240,180,()=>15),240,180).lighting,false);
  assert.equal(quality(sample(240,180,()=>254),240,180).lighting,false);
});
test('flat/blurred images rejected, textured evenly lit accepted',()=>{
  assert.equal(quality(sample(240,180,()=>120),240,180).sharpness,false);
  const q=quality(sample(240,180,(x,y)=>(x+y)%2?95:155),240,180);
  assert.equal(q.lighting,true);assert.equal(q.sharpness,true);
});
test('guide edge heuristic distinguishes obvious card boundary and no boundary',()=>{
  assert.equal(cardEdges(sample(240,180,()=>120),240,180),false);
  assert.equal(cardEdges(sample(240,180,(x,y)=>x>19&&x<221&&y>29&&y<151?210:45),240,180),true);
});
