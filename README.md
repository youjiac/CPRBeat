# CPRBeat

按下開始，心跳圖示就用固定節拍跳動，同時把按壓到第幾下大大地顯示出來。

![demo](media/demo.gif)

<p align="center">
  <img src="media/01_home.png" width="240">
  <img src="media/03_counting.png" width="240">
  <img src="media/04_breathing.png" width="240">
</p>

## 功能

- 節拍固定每分鐘 110 下，圖示跟著節拍縮放，手機也會震動
- 兩種模式：只按壓，或 30:2（壓滿 30 下換成肺的圖示，提示人工呼吸 2 次，幾秒後回到按壓）
- 可開關節拍音效
- 畫面上有「先打 119，再開始」的提示，旁邊有直接撥 119 的按鈕

## 作業需求對照

海大 SwiftUI iOS 課，作業 #225（圖片、文字、Button 的 State 練習）。

| 需求 | 做法 | 檔案 |
|---|---|---|
| 使用 `@State` | 8 個 `@State`：`running`、`count`、`cycles`、`beat`、`mode`、`breathing`、`sound`、`loop` | `Sources/CPRBeatApp.swift` |
| 點 button 改變文字 | 開始／停止鈕呼叫 `toggle()`，按鈕與提示文字跟著換 | `Sources/CPRBeatApp.swift` |
| 點 button 改變圖片 | 開始鈕在 `play.fill`／`stop.fill` 之間切換，喇叭鈕在 `speaker.wave.2.fill`／`speaker.slash.fill` 之間切換 | `Sources/CPRBeatApp.swift` |
| 圖片、文字隨狀態變化 | 中間圖示在 `heart.fill`／`lungs.fill` 之間換，文字在按壓次數與「人工呼吸 2 次」之間換 | `Sources/CPRBeatApp.swift` |

## 建置方式

需要 Xcode 26 以上，iOS 最低支援 18.0。

直接開 `CPRBeat.xcodeproj`，選 iPhone 模擬器執行即可。

專案由 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 的 `project.yml` 產生。想重新產生的話：

```bash
brew install xcodegen
xcodegen generate
```

UI 測試（`testDemoFlow` 會把主要操作流程走一遍）：在 Xcode 選 `CPRBeat` scheme 後按 ⌘U，或用指令列。模擬器名稱換成你機器上有的，可用 `xcrun simctl list devices` 查。

```bash
xcodebuild test -project CPRBeat.xcodeproj -scheme CPRBeat \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

> CPRBeat 只是練習輔助，不能取代急救訓練。遇到緊急狀況請撥 119。

本專案由作者與 AI（Claude）協作開發。
