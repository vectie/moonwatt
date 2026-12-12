///|
extern "js" fn pcb_request(value : String, reply : (String) -> Unit) -> Unit =
  #| (value,reply) => { if (window.moonwattPcbRequest) window.moonwattPcbRequest(value,reply); else reply(JSON.stringify({command:'error',message:'Inspector is still loading. Try again.'})); }

///|
extern "js" fn pcb_download(
  name : String,
  value : String,
  mime : String,
) -> Unit =
  #| (name,value,mime) => window.moonwattPcbDownload?.(name,value,mime)

///|
extern "js" fn pcb_listen(callback : (String) -> Unit) -> Unit =
  #| callback => { const wait = () => { if(window.moonwattPcbListen)window.moonwattPcbListen(callback);else setTimeout(wait,20); }; wait(); }

///|
extern "js" fn pcb_inspector_requested() -> Bool =
  #| () => new URLSearchParams(location.search).get('inspect') === 'pcb'

///|
extern "js" fn pcb_case_save(value : String) -> Unit =
  #| value => { try { const p=JSON.parse(value);if(p.image_sha256)localStorage.setItem('moonwatt.pcb.case.'+p.side+'.'+p.image_sha256,value); } catch {} }

///|
extern "js" fn pcb_case_read(hash : String, side : String) -> String =
  #| (hash,side) => {try{const k='moonwatt.pcb.case.';return localStorage.getItem(k+side+'.'+hash)||localStorage.getItem(k+hash)||'';}catch{return '';}}

///|
fn pcb_effect(request : Json, emit : @rabbita.Emit[PcbMsg]) -> @rabbita.Cmd {
  @commands.custom_cmd(scheduler => {
    pcb_request(request.stringify(), result => {
      scheduler.add(emit(Reply(result)))
    })
  })
}
