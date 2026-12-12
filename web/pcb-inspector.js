// Browser I/O only. Parsing, copper geometry and reconstruction run in MoonBit.
let worker;
let sequence = 0;
const pending = new Map();
const photos = new Map();
let generation = 0;
function getWorker() {
  if (!worker) {
    worker = new Worker(new URL('../_build/js/release/build/app/pcb_worker/pcb_worker.js', import.meta.url), { type: 'module' });
    worker.onmessage = ({data}) => {
      const call = pending.get(data.id);
      if (call) { if(!data.progress){clearTimeout(call.timeout); pending.delete(data.id);} call.callback(data.result); }
    };
    worker.onerror = () => { for (const call of pending.values()) { clearTimeout(call.timeout); call.callback(JSON.stringify({command:'error',reset:true,message:'The analysis worker stopped. Reimport the board and photograph to recover.'})); } pending.clear(); worker.terminate(); worker = undefined; };
  }
  return worker;
}
function send(request, callback, bytes, pixels) {
  const id = ++sequence;
  const timeout = setTimeout(() => {
    const call = pending.get(id);
    if (!call) return;
    for (const p of pending.values()) { clearTimeout(p.timeout); p.callback(JSON.stringify({command:'error',reset:true,message:'Analysis timed out. Worker cancelled; reimport the board and photograph before retrying.'})); }
    pending.clear(); worker?.terminate(); worker = undefined;
  }, 120000);
  pending.set(id, {callback, timeout});
  getWorker().postMessage({id, request: JSON.stringify(request), bytes, pixels}, [bytes?.buffer, pixels?.buffer].filter(Boolean));
}
window.moonwattPcbRequest = async (raw, callback) => {
  try {
    const request = JSON.parse(raw);
    const epoch=generation;
    if(request.command==='cancel') {
      generation++;
      for(const call of pending.values()){clearTimeout(call.timeout);call.callback(JSON.stringify({command:'error',reset:true,message:'Analysis cancelled. Reimport the board and photograph; your evidence ledger is retained.'}));}
      pending.clear();worker?.terminate();worker=undefined;
      callback(JSON.stringify({command:'error',reset:true,message:'Analysis cancelled. Reimport the board and photograph; your evidence ledger is retained.'}));return;
    }
    if (request.command==='verify') {
      const files=Array.from(document.getElementById('pcb-verify')?.files || []);
      if(!files.length)throw new Error('Choose local files to check.');
      for(const file of files){
        if(file.size>64*1024*1024)throw new Error('A file exceeds 64 MiB.');
        const bytes=new Uint8Array(await file.arrayBuffer());
        if (epoch!==generation)return;
        const result=await new Promise(resolve=>send({command:'digest',name:file.name},resolve,bytes));
        callback(result);
        if(JSON.parse(result).command==='error') return;
      }
      callback(JSON.stringify({command:'verified'}));return;
    }
    if (request.command === 'plots') {
      let total=0;
      const files=async id=>{
        const rows=[];
        for (const file of document.getElementById(id)?.files || []) {
          total+=file.size;
          if (total>64*1024*1024) throw new Error('Combined CAM input exceeds 64 MiB.');
          rows.push({name:file.name,text:new TextDecoder('utf-8',{fatal:true}).decode(await file.arrayBuffer())});
        }
        return rows;
      };
      const baseline=await files('pcb-cam-baseline');
      const candidate=await files('pcb-cam-candidate');
      if (epoch===generation) send({command:'plots',baseline,candidate},callback);
      return;
    }
    if (request.command === 'file') {
      const file = document.getElementById(request.input)?.files?.[0];
      if (!file) throw new Error('Choose a file first.');
      if (file.size > 64*1024*1024) throw new Error('File exceeds 64 MiB.');
      const bytes = new Uint8Array(await file.arrayBuffer());
      if(epoch!==generation){callback(JSON.stringify({command:'error',reset:true,message:'Import cancelled. Your evidence ledger is retained.'}));return;}
      if (request.kind === 'photo') {
        const image = await createImageBitmap(file, {imageOrientation:'none'});
        if(epoch!==generation){image.close();callback(JSON.stringify({command:'error',reset:true,message:'Photo import cancelled.'}));return;}
        if (image.width*image.height > 16000000) { image.close(); throw new Error('Photo exceeds 16 million pixels.'); }
        const canvas = new OffscreenCanvas(image.width,image.height);
        const context = canvas.getContext('2d', {willReadFrequently:true});
        context.drawImage(image,0,0);
        const pixels = new Uint8Array(context.getImageData(0,0,image.width,image.height).data.buffer);
        const width=image.width, height=image.height; image.close();
        const candidateUrl = URL.createObjectURL(file);
        const side=request.side;
        send({command:'photo',name:file.name,width,height,side},result=>{
          const data=JSON.parse(result);
          if(data.command==='photo'){
            if(photos.has(side)) URL.revokeObjectURL(photos.get(side));
            photos.set(side,candidateUrl);
            data.url=candidateUrl;
          } else URL.revokeObjectURL(candidateUrl);
          callback(JSON.stringify(data));
        }, bytes,pixels);
      } else if (request.kind === 'project' || request.kind === 'handoff') {
        const value=JSON.parse(new TextDecoder('utf-8',{fatal:true}).decode(bytes));
        callback(JSON.stringify({command:request.kind,project:value}));
      } else send({command:request.kind==='board'?'load':request.kind,name:file.name},callback,bytes);
    } else if (request.command === 'demo') {
      const rc=request.example==='rc';
      const response=await fetch(rc?'/examples/rc-step.kicad_pcb':'/examples/elf-uart.kicad_pcb');
      if(!response.ok)throw new Error('Example could not be loaded. Import your local design instead.');
      const bytes=new Uint8Array(await response.arrayBuffer());
      if(epoch!==generation){callback(JSON.stringify({command:'error',reset:true,message:'Example import cancelled.'}));return;}
      send({command:'load',rc,name:rc?'rc-step.kicad_pcb':'ELF UART excerpt — full board requires local import'},callback,bytes);
    } else send(request,callback);
  } catch(error) { callback(JSON.stringify({command:'error',message:String(error.message || error)})); }
};
window.moonwattPcbDownload = (name,content,type) => {
  const url=URL.createObjectURL(new Blob([content],{type}));
  const a=document.createElement('a'); a.href=url;a.download=name;a.click();setTimeout(()=>URL.revokeObjectURL(url),1000);
};
window.moonwattPcbListen = callback => {
  document.addEventListener('click', event => {
    const row=event.target.closest('[id^="finding-"]');
    if(row) window.pcbReturnRow={id:row.id,top:row.getBoundingClientRect().top};
    const pad=event.target.closest('[data-pcb-offset]');
    if(pad?.dataset.pcbOffset){callback(JSON.stringify({command:'select-pad',offset:Number(pad.dataset.pcbOffset),layer:pad.dataset.pcbLayer}));return;}
    const surface=event.target.closest('#pcb-photo-stage svg');
    if (!surface) return;
    const point = new DOMPoint(event.clientX,event.clientY).matrixTransform(surface.getScreenCTM().inverse());
    callback(JSON.stringify({command:'point',x:point.x,y:point.y}));
  });
};
