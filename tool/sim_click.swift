// Clicks the Mac screen at (x, y) points: `sim_click X Y`. Used by
// tool/sim_tap_alert.sh to press a button of a system alert inside the
// simulator window (built on demand into build/tool/).
import CoreGraphics
import Foundation

let args = CommandLine.arguments
guard args.count == 3, let x = Double(args[1]), let y = Double(args[2]) else {
  FileHandle.standardError.write("usage: sim_click X Y\n".data(using: .utf8)!)
  exit(2)
}
let point = CGPoint(x: x, y: y)
let source = CGEventSource(stateID: .hidSystemState)
for type in [CGEventType.mouseMoved, .leftMouseDown, .leftMouseUp] {
  CGEvent(
    mouseEventSource: source, mouseType: type, mouseCursorPosition: point,
    mouseButton: .left)?.post(tap: .cghidEventTap)
  usleep(80_000)
}
