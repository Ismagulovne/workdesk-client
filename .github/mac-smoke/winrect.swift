// Границы окон WorkDesk на экране (точки): x y w h, по строке на окно. Названия окон не нужны - без прав на запись экрана.
import CoreGraphics
import AppKit
let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
let scale = NSScreen.main?.backingScaleFactor ?? 1
print("scale \(scale)")
for w in list where (w[kCGWindowOwnerName as String] as? String) == "WorkDesk" {
    if let b = w[kCGWindowBounds as String] as? [String: Any],
       let x = b["X"] as? Double, let y = b["Y"] as? Double, let ww = b["Width"] as? Double, let h = b["Height"] as? Double, ww > 100, h > 100 {
        print("win \(Int(x)) \(Int(y)) \(Int(ww)) \(Int(h))")
    }
}
