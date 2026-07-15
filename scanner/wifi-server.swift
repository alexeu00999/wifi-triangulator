import Foundation
import CoreWLAN
import Network

func scanCSV() -> String {
    guard let iface = CWWiFiClient.shared().interface(),
          let nets = try? iface.scanForNetworks(withSSID: nil) else { return "" }
    let df = DateFormatter()
    df.dateFormat = "yyyy/MM/dd hh:mm:ss a"
    let now = df.string(from: Date())
    var lines = ["BSSID,Network Name,Vendor,Annotations,Signal (%),Channel,Channel Width,Band,Mode,Generation,Security,Max Rate (Mbps),Seen"]
    for n in nets.sorted(by: { $0.rssiValue > $1.rssiValue }) {
        let pct = max(0, min(100, 2 * (n.rssiValue + 100)))
        let band = n.wlanChannel?.channelBand == .band5GHz ? "5 GHz" : "2.4 GHz"
        let sec: String = {
            switch n.security {
            case .none: return "Open"
            case .WEP: return "WEP"
            case .wpaPersonal: return "WPA (PSK)"
            case .wpa2Personal: return "WPA2 (PSK)"
            case .wpaPersonalMixed: return "WPA/WPA2 (PSK)"
            case .wpa3Personal: return "WPA3 (SAE)"
            case .wpa3Transition: return "WPA2/WPA3 (PSK/SAE)"
            default: return "WPA2 (PSK)"
            }
        }()
        lines.append("\(n.bssid ?? ""),\(n.ssid ?? "(hidden)"),,,\(pct),\(n.wlanChannel?.channelNumber ?? 0),,\(band),,,\(sec),,\(now)")
    }
    return lines.joined(separator: "\n")
}

// Minimal HTTP server on port 8385. Each request triggers a fresh scan.
let server = try! NWListener(using: .tcp, on: 8385)
server.newConnectionHandler = { conn in
    conn.start(queue: .main)
    conn.receive(minimumIncompleteLength: 1, maximumLength: 4096) { _, _, _, _ in
        let csv = scanCSV()
        let resp = "HTTP/1.1 200 OK\r\nAccess-Control-Allow-Origin: *\r\nContent-Type: text/csv\r\n\r\n\(csv)"
        conn.send(content: resp.data(using: .utf8), completion: .contentProcessed({ _ in
            conn.cancel()
        }))
    }
}
server.start(queue: .main)
print("WiFi scanner serving on http://localhost:8385")
RunLoop.main.run()
