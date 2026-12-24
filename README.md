# PVZ-FUSION-iOS

Native iOS (Swift + SpriteKit) port project for **Plants vs. Zombies Fusion**, built cleanly in the cloud via GitHub Actions into an **unsigned `.ipa`** for sideloading with **ESign**.

## Build Architecture
- **UI & Engine:** Swift 5 + SpriteKit (`iOS 15.0+`, Landscape)
- **Project Generator:** [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`project.yml`)
- **Cloud Build:** GitHub Actions (`.github/workflows/build-ios.yml` on `macos-latest`)

## Installing via ESign
1. Open the **Actions** tab in this repository and select the latest **Build iOS Unsigned IPA** run.
2. Download the **`PvZFusion-unsigned-ipa`** artifact (contains `PvZFusion-unsigned.ipa`).
3. Import `PvZFusion-unsigned.ipa` into **ESign** on your iPhone, sign with your certificate, and install.
