// Ejecutar desde la raíz. Conserva intactas las hojas fuente.
const sharp=require('sharp'), fs=require('fs')
async function sheet(name,id,type,start){
 const path='characters/'+name+'/'+type+'.png'
 if(!fs.existsSync(path))return
 const {data,info:{width:w,height:h}}=await sharp(path).ensureAlpha().raw().toBuffer({resolveWithObject:true})
 const labels=new Uint32Array(w*h),queue=new Int32Array(w*h),parts=[]
 let label=0
 for(let k=3;k<data.length;k+=4){
  let a=data[k]
  if(id==1&&type=='hurt')a=(a-201)*6
  data[k]=Math.min(255,Math.max(0,(a-7)*1.045))
 }
 for(let i=0;i<w*h;i++){
  if(labels[i]||data[4*i+3]<90)continue
  let l=w,r=0,t=h,b=0,count=1
  queue[0]=i;labels[i]=++label
  for(let j=0;j<count;j++){
   const q=queue[j],x=q%w,y=Math.floor(q/w)
   l=Math.min(x,l);r=Math.max(x,r);t=Math.min(y,t);b=Math.max(y,b)
   for(let n of [q+1,q-1,q+w,q-w]){
    if(!labels[n]&&data[n*4+3]>=90){queue[count++]=n;labels[n]=label}
   }
  }
  if(count>2000)parts.push({l,r,t,b,label,count})
 }
 parts.sort((a,b)=>Math.floor((a.t+a.b)/h)-Math.floor((b.t+b.b)/h)||a.l-b.l)
 console.log(name,type,parts.map(a=>[a.l,a.t,a.r,a.b].join(',')).join(' | '))
 if(parts.length!==6)throw Error('Revisar islas en '+path)
 for(const [index,{l,r,t,b,label}] of parts.entries()){
  const width=r-l+1,height=b-t+1,buf=Buffer.alloc(width*height*4)
  for(let y=t;y<=b;y++)for(let x=l;x<=r;x++){
   const i=y*w+x
   if(labels[i]===label||(!labels[i]&&[i+1,i-1,i+w,i-w].some(n=>labels[n]===label)))data.copy(buf,4*((y-t)*width+x-l),4*i,4*i+4)
  }
  await sharp(buf,{raw:{width,height,channels:4}}).png().toFile('game/art/'+id+'_'+(start+index)+'.png')
 }
}
async function build(){
 for(let id of [0,1]){
  let n=['Facu','Joaco'][id]
  for(let [i,t] of ['base','attack','hurt','power','motion','transition','fall','low',id===0?'tech':'patience'].entries())await sheet(n,id,t,i*6)
  await sharp('characters/'+n+'/aprobado.png').extract({left:105,top:65,width:412,height:412}).resize(240).png().toFile('game/art/face'+id+'.png')
 }
 await buildAri()
 await buildNahu()
}
async function buildNahu(){
 const sources=['base','attack','motion','hurt','low','rebaje','pedro','corte','flair','helmet','bike']
 for(const [i,name] of sources.entries()){
  if(!fs.existsSync('characters/Nahu/'+name+'.png'))throw Error('Falta hoja de Nahu: '+name)
  await sheet('Nahu',3,name,i*6)
 }
 await sharp('characters/Nahu/aprobado.png').extract({left:84,top:45,width:494,height:494}).resize(240).png().toFile('game/art/face3.png')
}
async function buildAri(){
 for(const [i,t] of ['base','attack','motion','hurt','low','riff','salame'].entries())await sheet('Ari',2,t,i*6)
 await sharp('characters/Ari/guardia-v1.png').extract({left:77,top:11,width:869,height:1513}).resize(null,620).png().toFile('game/art/2_42.png')
 await sharp('characters/Ari/poster-v1.png').extract({left:74,top:80,width:532,height:532}).resize(240).png().toFile('game/art/face2.png')
}
if(process.argv.includes('--tech'))sheet('Facu',0,'tech',48)
else if(process.argv.includes('--ari'))buildAri()
else if(process.argv.includes('--nahu'))buildNahu()
else build()

