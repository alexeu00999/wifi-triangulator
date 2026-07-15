import Foundation
import CoreWLAN

guard let iface = CWWiFiClient.shared().interface() else {
    fputs("No WiFi interface\n", stderr); exit(1)
}

do {
    let nets = try iface.scanForNetworks(withSSID: nil)
    let df = DateFormatter()
    df.dateFormat = "yyyy/MM/dd hh:mm:ss a"
    let now = df.string(from: Date())

    print("BSSID,Network Name,Vendor,Annotations,Signal (%),Channel,Channel Width,Band,Mode,Generation,Security,Max Rate (Mbps),Seen")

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
        print("\(n.bssid ?? ""),\(n.ssid ?? "(hidden)"),,,\(pct),\(n.wlanChannel?.channelNumber ?? 0),,\(band),,,\(sec),,\(now)")
    }
} catch {
    fputs("Scan error: \(error)\n", stderr); exit(1)
}
