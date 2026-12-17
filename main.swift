import AppKit
import CoreBluetooth

let app = NSApplication.shared
app.setActivationPolicy(.regular)
let window = NSWindow(
  contentRect: NSRect(x: 0, y: 0, width: 570, height: 228), styleMask: [.titled, .closable],
  backing: .buffered, defer: false)
window.title = "PairCheck • Bluetooth"
window.isReleasedWhenClosed = false
func label(_ text: String, _ y: Int, _ size: CGFloat) -> NSTextField {
  let l = NSTextField(labelWithString: text)
  l.frame = NSRect(x: 24, y: y, width: 525, height: 34)
  l.font = .systemFont(ofSize: size, weight: .medium)
  window.contentView!.addSubview(l)
  return l
}
let heading = label("PairCheck • BLE read test / 接続テスト", 176, 23)
let ordinary = label("A7100001   Plain / 通常　Waiting / 待機中", 123, 16)
let secure = label("A7100002   Encrypted / 暗号化　Waiting / 待機中", 84, 16)
let status = label("Bluetooth permission / 許可待ち", 22, 14)
func record(_ s: String) {
  if s.hasPrefix("A7100001") {
    ordinary.stringValue = "A7100001   Plain / 通常　OK / 成功"
  } else if s.hasPrefix("A7100002") {
    secure.stringValue = "A7100002   Encrypted / 暗号化　OK / 成功"
  } else {
    status.stringValue = s == "ready" ? "Advertising • Close to stop / 発信中（15分で終了）" : s
  }
}
class Probe: NSObject, CBPeripheralManagerDelegate {
  var manager: CBPeripheralManager!
  var service = CBMutableService(
    type: CBUUID(string: "A7100000-E6A1-42D7-8245-894CAF7E9423"), primary: true)
  func start() { manager = CBPeripheralManager(delegate: self, queue: nil) }
  func peripheralManagerDidUpdateState(_ m: CBPeripheralManager) {
    guard m.state == .poweredOn else {
      switch m.state {
      case .poweredOff: record("Bluetooth off / Bluetoothがオフです")
      case .unauthorized: record("Bluetooth permission denied / Bluetoothの許可が必要です")
      case .unsupported: record("BLE unsupported / BLE非対応")
      default: record("Waiting for Bluetooth / Bluetooth待機中")
      }
      return
    }
    service.characteristics = ["0001", "0002"].map { n in
      CBMutableCharacteristic(
        type: CBUUID(string: "A710" + n + "-E6A1-42D7-8245-894CAF7E9423"), properties: .read,
        value: nil, permissions: n == "0001" ? .readable : .readEncryptionRequired)
    }
    m.add(service)
  }
  func peripheralManager(_ m: CBPeripheralManager, didAdd service: CBService, error: Error?) {
    guard error == nil else {
      record("service error")
      return
    }
    m.startAdvertising([CBAdvertisementDataLocalNameKey: "PairCheck"])
  }
  func peripheralManagerDidStartAdvertising(_ m: CBPeripheralManager, error: Error?) {
    record(error == nil ? "ready" : "advertise error")
  }
  func peripheralManager(_ m: CBPeripheralManager, didReceiveRead r: CBATTRequest) {
    guard r.offset == 0 else {
      m.respond(to: r, withResult: .invalidOffset)
      return
    }
    record(String(r.characteristic.uuid.uuidString.prefix(8)) + " read")
    r.value = Data("OK".utf8)
    m.respond(to: r, withResult: .success)
  }
}
let probe = Probe()
let observer = NotificationCenter.default.addObserver(
  forName: NSWindow.willCloseNotification, object: window, queue: .main
) { _ in
  probe.manager?.stopAdvertising()
  probe.manager?.removeAllServices()
  app.terminate(nil)
}
window.center()
app.finishLaunching()
window.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)
probe.start()
Timer.scheduledTimer(withTimeInterval: 900, repeats: false) { _ in window.close() }
app.run()
