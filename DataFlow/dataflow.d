package NovaFlow api;

import Core library "io";

struct DataPacket {
  var id: i32;
  var signal: i32;
  var scaled: f64;
  var routed: bool;
}

fn NovaDigitsFilter(packet: DataPacket, selector: i32) -> bool {
  var count: i32 = 0;
  var n: i32 = packet.signal;
  while (n > 0) {
    n = n / 10;
    count = count + 1;
  }
  return count == selector;
}

fn ProcessPacket(packet: DataPacket) -> DataPacket {
  var out: DataPacket = packet;
  if (NovaDigitsFilter(out, 4)) {
    out.scaled = (out.signal as f64) * 0.25;
    out.routed = true;
  }
  return out;
}

fn Main() -> i32 {
  var pkt: DataPacket = {.id = 1001, .signal = 4096, .scaled = 0.0, .routed = false};
  var result: DataPacket = ProcessPacket(pkt);

  if (result.routed) {
    Core.Print("NovaFlow DataViewer -> Packet ID: ");
    Core.Print(result.id);
    Core.Print(" | Scaled: ");
    Core.Print(result.scaled as i32);
  }
  return 0;
}
