// Id de la ventana del FX (nombre "JS:...") del proceso dado: swiftc tests/winid.swift -o tests/out/winid; winid PID
import CoreGraphics
let pid = Int(CommandLine.arguments[1])!
let list = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as! [[String: Any]]
for w in list where (w[kCGWindowOwnerPID as String] as? Int) == pid {
  if let n = w[kCGWindowName as String] as? String, n.hasPrefix("JS:") { print(w[kCGWindowNumber as String]!); break }
}
