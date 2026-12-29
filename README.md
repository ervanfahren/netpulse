# Netpulse

A small macOS menu bar app that shows your download and upload speed.

## Features

- Live download and upload speed in the menu bar, updated every second
- A 60 second graph; hover to read a single moment
- Today's downloaded and uploaded totals
- The active network: type, interface and local IP address
- Open at Login

## Requirements

- macOS 15 or later
- To build: Xcode 16 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## Build and install

```sh
brew install xcodegen
git clone https://github.com/ervanfahren/netpulse.git
cd netpulse
xcodegen -q
xcodebuild -project Netpulse.xcodeproj -scheme Netpulse -configuration Release -derivedDataPath build -quiet build
ditto build/Build/Products/Release/Netpulse.app /Applications/Netpulse.app
open /Applications/Netpulse.app
```

The app is signed to run locally and is not notarized, so there is no prebuilt download.

Run the tests with `cd Core && swift test`.

## What the numbers include

- Only the physical `en*` interfaces (Wi-Fi, Ethernet, tethering) are counted. VPN traffic passes through them, so it is counted once.
- Local network traffic is included, not only internet traffic.
- Today's totals only cover the time Netpulse was running.
- The Wi-Fi network name is not shown, because macOS requires location permission to read it.

## How it works

Byte counters come from `sysctl` (`NET_RT_IFLIST2`). macOS reports them to ordinary apps modulo 2³², so Netpulse uses wrapping subtraction between two reads and ignores jumps too large to be real traffic.

The app needs no special permissions and sends no data anywhere.

## Icons

The icons in `App/Assets.xcassets` are from a commercially licensed set (UI8). They are included only so the app can be built, and may not be reused in other projects.

## License

The code is released under the [MIT License](LICENSE). The license does not cover the icons described above.
