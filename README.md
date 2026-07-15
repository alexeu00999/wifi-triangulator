# WiFi Triangulator

Interactive tool for locating WiFi access points by reverse trilateration. Walk around a space, record RSSI measurements from several known positions, and the tool estimates where each router physically sits.

## What it does

- Draw your floor plan (or upload an image as background) and set real-world dimensions.
- Click to drop measurement points as you move through the space.
- Enter WiFi scan data per point: SSID, BSSID, signal strength, security, band.
- Trilaterates each network's position from the measurements and renders it on the map.
- Ranks networks by a configurable score based on signal strength and security type.
- Save/load projects as JSON.

## Quick start

Open `index.html` in any modern browser. No build step, no dependencies — it's a single self-contained HTML file.

## Collecting scan data (macOS)

Browsers can't scan WiFi, so data collection is done natively. macOS is the easiest platform (CoreWLAN gives full access to RSSI, BSSID, security, channel). The `scanner/` folder has two small Swift tools.

### One-shot CSV scanner

```bash
swiftc scanner/wifi-scan.swift -framework CoreWLAN -o wifi-scan
./wifi-scan                    # print to terminal
./wifi-scan | pbcopy           # copy to clipboard, then paste into the app
./wifi-scan > point1.csv       # save to file
```

Output is WiFi Explorer CSV format, which the app parses directly.

### Local scan server (for live updates)

```bash
swiftc scanner/wifi-server.swift -framework CoreWLAN -framework Network -o wifi-server
./wifi-server
# serves a fresh scan at http://localhost:8385 on each request
```

## How trilateration works

Signal strength follows a log-distance path loss model:

```
RSSI = RSSI_ref - 10 * n * log10(d)
```

Inverting it gives an estimated distance to each AP from each measurement point. With 3+ points, the AP position is found by minimizing the sum of squared distance errors (weighted centroid seed + gradient descent refinement).

Accuracy depends heavily on `n` (path loss exponent, 2.0 open space to 4.0 through walls) and `RSSI_ref` (signal at ~1m). Both are adjustable in the UI. Indoor multipath means results are estimates, not exact positions.

## Platform notes

| Platform | WiFi scan API | Difficulty |
|----------|---------------|------------|
| macOS | CoreWLAN — full access | Easy |
| Android | `WifiManager.getScanResults()` (needs location + throttled) | Medium |
| iOS | Blocked for standard apps (needs special Apple entitlement) | Not practical |

## Legal

Locating and testing WiFi networks you do not own or have written authorization to test may be illegal in your jurisdiction. Use this only on your own networks or with explicit permission.

## License

MIT
