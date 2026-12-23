import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    LoginShellEnvironment.apply()

    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}

/// An app opened from Finder gets launchd's bare PATH, so git, flutter and
/// the coding agents installed through Homebrew or ~/.local aren't found.
/// This copies the login shell's PATH in before the Dart side starts, so
/// every process it runs inherits it.
enum LoginShellEnvironment {
  static func apply() {
    let shell = ProcessInfo.processInfo.environment["SHELL"] ?? "/bin/zsh"

    if ProcessInfo.processInfo.environment["SHELL"] == nil {
      setenv("SHELL", shell, 1)
    }

    let process = Process()
    let output = Pipe()
    process.executableURL = URL(fileURLWithPath: shell)
    process.arguments = ["-l", "-c", "printf %s \"$PATH\""]
    process.standardOutput = output
    process.standardError = FileHandle.nullDevice

    do {
      try process.run()
    } catch {
      return
    }

    let data = output.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()

    guard process.terminationStatus == 0,
      let path = String(data: data, encoding: .utf8),
      path.isEmpty == false
    else {
      return
    }

    setenv("PATH", path, 1)
  }
}
