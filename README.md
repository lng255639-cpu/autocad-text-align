# TALIGN — 舊版 AutoCAD 文字對齊 LISP

一次對齊多個文字（TEXT / MTEXT），也能平均分配或指定間距。給沒有內建 `TEXTALIGN` 指令的舊版 AutoCAD 使用。

AutoCAD 2015 以後已內建 `TEXTALIGN`，直接用內建的即可。

> **尚未在 AutoCAD 實機測試。** 第一次使用請先拿測試圖試，整個指令可以用一次 `U` 復原。

## 安裝

1. 下載 `talign.lsp`。
2. 在 AutoCAD 輸入 `APPLOAD`，選取檔案並載入。
3. 想每次開啟都自動載入，在 `APPLOAD` 視窗把它加進「啟動群組」（Startup Suite）。

## 使用

輸入 `TALIGN`，選取文字後依提示操作：

| 提示 | 選項 |
|---|---|
| `Direction` | `Vertical` 直排一欄 / `Horizontal` 橫排一列 |
| `Align`（直排） | `Left` 靠左 / `Center` 置中 / `Right` 靠右 |
| `Align`（橫排） | `Bottom` 靠下 / `Middle` 置中 / `Top` 靠上 |
| `Pick reference text` | 點選基準文字，按 Enter 則用選取集的第一個 |
| `Spacing` | `Keep` 不動間距 / `Equal` 頭尾固定、中間平均分配 / `Distance` 指定中心到中心的距離 |

`Distance` 在直排時由最上面往下排，橫排時由最左邊往右排。

## 限制

- 以文字外框計算位置，與文字原本的對正方式無關。
- 只適用 World UCS 和未旋轉的文字。
- 鎖定圖層上的文字會略過。
- 需要支援 Visual LISP（`vla-` 函式）的 Windows 版 AutoCAD 2000 以上。AutoCAD LT 2023 以前不支援 AutoLISP，無法使用。

---

## English

AutoLISP command that aligns multiple TEXT / MTEXT objects in a column or row, with optional equal or fixed spacing. Intended for older AutoCAD releases without the built-in `TEXTALIGN` command (AutoCAD 2015 and later already have it).

Load `talign.lsp` with `APPLOAD`, then type `TALIGN` and follow the prompts. Assumes World UCS and unrotated text. **Not yet tested in AutoCAD** — try it on a copy first; a single `U` undoes the whole command.
