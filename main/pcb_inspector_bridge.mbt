///|
fn pcb_effect(request : Json, emit : @rabbita.Emit[PcbMsg]) -> @rabbita.Cmd {
  @commands.custom_cmd(scheduler => {
    pcb_request(request.stringify(), result => {
      scheduler.add(emit(Reply(result)))
    })
  })
}
