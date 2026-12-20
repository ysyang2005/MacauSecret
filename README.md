# MacauSecret · 媽閣廟尋蹤

澳門城市解謎尋寶遊戲，Godot 4 製作，Web 版可直接於瀏覽器遊玩。

## 線上遊玩

- 網頁版：https://ysyang2005.github.io/MacauSecret/
- 兌換成功頁：https://ysyang2005.github.io/MacauSecret/redeem.html

## 專案結構

- `scenes/` — 主場景
- `scripts/` — 遊戲邏輯、階段與 UI 腳本
- `shaders/` — 捲軸、墨暈、香霧等著色器
- `assets/` — 插畫、歷史照片、立繪與字體
- `build/web/` — Web 釋出產物（GitHub Pages 部署目錄）

## 本地預覽

以 Godot 4.6 開啟專案，或在 `build/web` 目錄啟動靜態伺服器：

```bash
python3 -m http.server 8788
```

## 製作

由 GlobalFun Go 製作。
