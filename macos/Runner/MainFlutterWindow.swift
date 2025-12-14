import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    // --- 添加这两行以隐藏标题栏但保留红绿灯 ---
    self.titleVisibility = .hidden
    self.styleMask.insert(.fullSizeContentView)
    // ----------------------------------------

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
