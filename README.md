<a id="chinese"></a>

# Ruby on Rave: Sonic Pi 驅動的終端機 VJ 示範

**中文** | [English](#english)

這是「[Ruby on Rave! Ruby Taiwan 年末 Algorave 派對：Live Coding × DJ](https://day1taipei.com/events/ruby-jam-a-monthly-meetup-for-the-ruby-p-2026-12-17?lang=zh)」的現場示範素材。

當我們用 Sonic Pi Live Coding DJ 時，每當音樂事件（例如鼓點）觸發，Sonic Pi 就會透過 OSC 通知 Ruby 程式，在終端機繪製隨節奏變化的視覺效果。

視覺部分不需要安裝額外套件。建議使用 Ruby 3.x 和支援 truecolor 的終端機。

第一次接觸 Sonic Pi？可以從教學手冊開始，有三種練習方式：

- [`docs/handout.md`](docs/handout.md)：直接在 GitHub 上閱讀，點選範例下方的連結，就會在 Sonic Pi 網頁版開啟該範例。
- [`docs/handout.html`](docs/handout.html)：下載後用瀏覽器開啟，範例會直接內嵌在頁面裡，不用跳出去。
- `songs/tutorial.pi`：在 VS Code 裡練習。

## 快速開始

### 1. 安裝

1. 安裝 [Sonic Pi](https://sonic-pi.net/)（v4 以上）。
2. 如果要透過 VS Code 編輯及播放，請安裝 **Sonic Pi Extension**（發行者 `s00500`，ID `s00500.sonic-pi-extension`）。
   - macOS 使用上若遇到問題，請先參考[這個修復方式](https://github.com/umbrella-h/vscode-sonic-pi/tree/fix/macos-daemon-launch)。可能需要用 [vsce](https://code.visualstudio.com/api/working-with-extensions/publishing-extension#vsce) 自行打包並安裝。
   - 安裝成功後，`.pi` 檔案會被識別為 Sonic Pi 語言，編輯器中也會出現 Run 按鈕。

### 2. 啟動 VJ

在專案根目錄開啟終端機，執行：

```bash
ruby vj.rb gem_spin
```

- `gem_spin` 是視覺風格名稱，詳見下方的「視覺風格」。
- 若未指定風格，預設使用 `gem_spin`。
- 按 `Ctrl-C` 結束 VJ。

### 3. 播放音樂

1. 使用 VS Code 開啟 `beat.pi`，或 `songs/` 底下任一個 `.pi` 檔案。
   - 第一次開啟時，擴充功能會在背景啟動 Sonic Pi server，請稍候幾秒。
   - 不需要另外開啟 Sonic Pi 視窗。
2. 點選編輯區，按 `F5` 或 `Alt+R`（Run）開始播放。
3. 終端機中的視覺效果會隨音樂事件同步變化。

其他快捷鍵：

- `Alt+S`：停止音樂。
- `Alt+T`：只執行選取的程式碼。

## 歌曲

- **單檔歌曲**：例如 `songs/family_mart/family_mart.pi`。開啟檔案後按 Run 即可。
- **多檔歌曲**：例如由 `1_rhythm.pi`、`2_chord.pi`、`3_lead.pi` 組成的歌曲。請依照編號順序開啟檔案，並各按一次 Run。

  **注意：** `1_rhythm.pi` 負責提供節拍時鐘，其他檔案中的 loop 會與它同步，因此必須先執行它。VJ 所需的 OSC 訊息也由這個檔案送出。

每首歌曲都有一份 `song_meta.md`，記錄調性、段落結構和現場操作方式（把 loop 中 `stop` 前面的 `#` 加上或拿掉，再按 Run）。

### 建議搭配的 VJ 風格

| 歌曲 | 建議風格 |
|---|---|
| `songs/ambient/undetectable_danger.pi` | `storm`（會送出 `/shadow`） |
| `songs/family_mart` | `family_mart` |
| `songs/lofi_pop` | `christmas` |
| `songs/maze_in_tpe_main_station` | `mrt` |
| `songs/synthwave` | `synthwave` |

其他歌曲位於 `songs/` 底下。只要歌曲有送出 OSC 訊息，就能搭配任何 VJ 風格。

以下兩首歌曲不會送出 OSC，因此只有音樂，不會觸發視覺效果：

- `songs/tutorial.pi`：搭配[教學手冊](docs/handout.md)的練習曲
- `songs/ambient/sacred_ambient.pi`

## 視覺風格

每種風格都有不同的場景，以及對 kick、snare 和 hat 的視覺反應。

| 風格 | 場景 | kick | snare | hat |
|---|---|---|---|---|
| `gem` | 正面視角的 Ruby 寶石，搭配方格磚背景 | 亮光從中心向外傳遞，寶石放大再縮回 | 隨機切面閃紫光 | 背景方格磚閃爍 |
| `gem_spin` | 旋轉的八角形寶石 | 轉動一個切面，亮光從頂部流向底部 | 隨機切面閃紫光 | 隨機頂點閃光 |
| `gems` | 一整排小寶石 | 亮光從中心向外擴散，寶石放大 | 隨機一顆翻轉 | 隨機一顆閃光 |
| `blocks` | 左右對稱的 LED 頻譜條 | 中央長條變化 | 兩側中段長條變化 | 外緣短條變化 |
| `veggies` | 桌布上一排輕輕搖擺的蔬菜 | 蔬菜從中心向外依序跳起 | 隨機一顆被切開再合回 | 隨機一顆冒出亮點 |
| `space` | 星雲、飛行中的星空、有環行星與衛星 | 曲速跳躍，星星拉成光線 | 流星劃過 | 星星閃出小十字 |
| `storm` | 暴風雨海灘，一個背對鏡頭看海的人 | 大浪拍岸 | 閃電打在遠方海面 | 強風吹過，雨勢變大 |
| `synthwave` | 80 年代 Outrun 風格的夕陽公路，跑車行駛在霓虹網格上 | 網格向前衝，車子顛簸 | 剎車燈亮起，太陽閃爍 | 星星閃出小十字 |
| `christmas` | 聖誕夜的客廳，一隻狗和一隻貓在玩毛線球 | 狗和貓點頭，聖誕樹變亮 | 一方將毛線球拍給另一方，對方接住 | 聖誕樹上的燈隨機閃爍 |
| `mrt` | 台北捷運側面，上方是路線圖，下方是行駛中的列車 | 列車加速，乘客點頭 | 車門燈閃爍，路線圖上的目前站點發光 | 車輪噴出火花 |
| `family_mart` | 台灣街角便利商店的夜晚 | 貨架上的零食輪流跳起，燈光變亮 | 玻璃上掃過反光 | 招牌附近冒出小星星 |

### 特殊場景與事件

部分風格支援額外的 OSC 事件：

- **`storm`**：收到 `/shadow` 時，人物會短暫出現半透明殘影。
- **`mrt`**：
  - `/station`：觸發列車進站。
  - `/line 0/1`：切換淡水信義線與板南線。
  - 若沒有收到 `/station`，每 16 個 kick 會自動進站。
- **`family_mart`**：
  - `/chime`：觸發自動門開啟，並讓客人走出來。
  - 若沒有收到 `/chime`，每 16 個 kick 會自動出現客人。

所有風格平時也都有基本動態，例如亮光掃過、sine 起伏和 noise 流動，不會在沒有音樂事件時完全靜止。

## 疑難排解

### 按 Run 後沒有聲音

1. 在 VS Code 開啟命令選擇區（`Cmd+Shift+P`）。
2. 執行 `Sonic Pi: Check Install`，確認 Sonic Pi 的安裝路徑。
3. 執行 `Sonic Pi: Start Server`，重新啟動 server。

如果 Sonic Pi 安裝在其他位置，請在設定 `vscode-sonic-pi.sonicPiRootDirectory` 中指定路徑。

### 終端機失去焦點後，畫面變得很卡

macOS 的 App Nap 會在終端機切換到背景時降低其執行效能，也會影響在終端機內執行的 VJ。

使用 `VJ_LOG` 測量後發現，背景執行時每幀運算速度約慢 3 倍，終端機讀取輸出的速度則慢了 4 倍以上，而且是否插電都不影響結果。

關閉終端機的 App Nap 即可解決。依照使用的終端機執行對應指令：

```bash
# iTerm2
defaults write com.googlecode.iterm2 NSAppSleepDisabled -bool YES

# Terminal.app
defaults write com.apple.Terminal NSAppSleepDisabled -bool YES
```

執行後，必須按 `Cmd+Q` 完全結束終端機，再重新開啟才會生效。

若要恢復原設定，將指令中的 `YES` 改成 `NO` 即可。

如果畫面仍然卡頓，可以用以下指令啟動 VJ，記錄每秒的運算、輸出和睡眠時間：

```bash
VJ_LOG=/tmp/vj.log ruby vj.rb storm
```

各欄位的意義請參考 `vj.rb` 中的 `Stats`。

## 開發

### Sonic Pi 歌曲編寫注意事項

**1. `.pi` 檔案大小限制**

`.pi` 檔案請不要超過約 9 KB。

VS Code 擴充功能會將整個檔案透過單一 UDP 封包傳送給 Sonic Pi。macOS 的 UDP 封包大小上限為 9216 bytes，超過時按 Run 會完全沒有反應，也不會顯示錯誤訊息。

中文字等非 ASCII 字元通常佔 3 bytes，因此較長的說明請寫在 `song_meta.md`，不要放在 `.pi` 檔案裡。

**2. Run 不會停止其他 live_loop**

再次按 Run 時，Sonic Pi 會用新程式碼更新同名的 `live_loop`，但不會中斷其他已經在執行的 loop。

- 要全部停止：按 `Alt+S`。
- 要現場調整參數：修改程式碼後直接再次按 Run。

### OSC 協定

Sonic Pi 透過 `osc_send` 將音樂事件傳送給 VJ。

請將 `osc_send` 放在觸發聲音的程式碼之前，例如：

```ruby
live_loop :kick do
  osc_send "127.0.0.1", 4561, "/kick", 1.0   # 力度 0..2，決定視覺反應強度
  sample :bd_haus
  sleep 1
end
```

#### 支援的事件

| OSC 位址 | 說明 | 適用風格 |
|---|---|---|
| `/kick` | Kick 鼓點 | 所有風格 |
| `/snare` | Snare 鼓點 | 所有風格 |
| `/hat` | Hi-hat 鼓點 | 所有風格 |
| `/glitch` | 全域數位雜訊效果 | 所有風格 |

各風格會自行決定如何反應，沒有實作的事件會直接忽略。`storm`、`mrt` 和 `family_mart` 另外支援專用事件，見「視覺風格」的「特殊場景與事件」。

#### `/glitch` 全域效果

`/glitch` 由 `vj.rb` 統一處理，所有風格都能使用。

觸發後，畫面會出現短暫的數位雜訊，包括：

- 畫面水平撕裂
- RGB 色彩錯位
- 畫面區塊損壞
- 霓虹掃描線

不使用 `VJ.pixels` 的文字風格，則會出現畫面撕裂和彩色雜訊方塊。

OSC 傳入的力度會決定效果強度，並在幾個影格內逐漸消失。

#### 環境變數

| 變數 | 說明 | 預設值 |
|---|---|---|
| `VJ_PORT` | OSC 接收埠 | `4561` |
| `VJ_DEBUG=1` | 將收到的 OSC 事件輸出至 stderr | 關閉 |

### 新增視覺風格

可以從最簡單的 `styles/blocks.rb` 開始：

1. 複製 `styles/blocks.rb`。
2. 修改 class 名稱。
3. 將檔案存成 `styles/<新名稱>.rb`。

不需要額外註冊，新風格就能透過以下指令啟動：

```bash
ruby vj.rb <新名稱>
```

每個風格都是繼承 `VJ::Style` 的 class，需要實作以下方法：

| 方法 | 說明 |
|---|---|
| `setup` | 配置緩衝區。`w`、`h` 分別代表終端機的欄數與列數；視窗縮放時會再次呼叫。 |
| `on_event(addr, args)` | 處理收到的 OSC 事件。`addr` 是 OSC 位址，例如 `"/kick"`；`args` 是數字陣列，`args[0]` 通常代表力度。 |
| `update` | 推進一個影格的狀態。 |
| `render` | 回傳整個畫面的 ANSI 字串。每一列都需要使用 `\e[列;1H` 定位。 |

#### 像素風格

以下風格使用像素繪圖：

`gem`、`gems`、`blocks`、`gem_spin`、`veggies`、`space`、`storm`、`christmas`、`synthwave`、`mrt`、`family_mart`

首先使用 `VJ.pixel_grid(w, h)` 取得像素格大小：

```ruby
@pw, @ph = VJ.pixel_grid(w, h)
```

接著填入 `[r, g, b]` 陣列，再透過 `VJ.pixels` 轉換成 ANSI 字串：

```ruby
VJ.pixels(pix, @pw, @ph)
```

每個終端機字元格可以顯示上下兩個像素，使用半格字元 `▀`：

- 前景色：上方像素。
- 背景色：下方像素。

因此，一個像素的大小是 1 個字元寬、半列高，比例大約是正方形。

像素格的大小為：

- `pw = w`
- `ph = h * 2`

#### 新增音樂事件

如果希望貝斯、旋律等其他聲音也能觸發視覺：

1. 在 Sonic Pi 的 `.pi` 檔案中加入 `osc_send`。
2. 在視覺風格的 `on_event` 方法中，加入對應的 `when` 判斷。

### 專案結構

- `vj.rb`：共用執行器，負責終端機初始化與還原、OSC 接收、視窗縮放偵測、30 FPS 迴圈。
- `styles/<名稱>.rb`：每種視覺風格一個檔案，檔名就是 `ruby vj.rb <名稱>` 使用的名稱。
- `lib/gem_shape.rb`：`gem`、`gems` 共用的 2D 寶石幾何。
- `lib/glitch.rb`：`/glitch` 全域雜訊效果，像素風格與文字風格各有一種做法。
- `beat.pi`：Sonic Pi 範例，有 kick / snare / hat 三個 `live_loop`，各自送出 OSC。
- `songs/<歌名>/`：完整的歌曲，包含一個或多個 `.pi` 檔案，以及記錄編曲與現場操作方式的 `song_meta.md`。

---

<a id="english"></a>

# Ruby on Rave: A Terminal VJ Demo Driven by Sonic Pi

[中文](#chinese) | **English**

This is the demo material for the event [Ruby on Rave! An Algorave Year-End Party with Live Coding!](https://day1taipei.com/events/ruby-jam-a-monthly-meetup-for-the-ruby-p-2026-12-17).

During a live-coded DJ set, Sonic Pi sends OSC messages to a Ruby program whenever a musical event (such as a drum hit) is triggered. The Ruby program draws visuals in the terminal that react to the rhythm.

The visuals need no extra packages. Ruby 3.x and a terminal with truecolor support are recommended.

New to Sonic Pi? Start with the handout (in Traditional Chinese). There are three ways to practice:

- [`docs/handout.md`](docs/handout.md): Read it on GitHub. The link under each example opens it in the Sonic Pi web app.
- [`docs/handout.html`](docs/handout.html): Download it and open it in your browser. The examples are embedded in the page, so you don't have to leave it.
- `songs/tutorial.pi`: Practice in VS Code.

## Quick start

### 1. Install

1. Install [Sonic Pi](https://sonic-pi.net/) (v4 or later).
2. To edit and play from VS Code, install the **Sonic Pi Extension** (publisher `s00500`, ID `s00500.sonic-pi-extension`).
   - If you run into issues on macOS, see [this fix](https://github.com/umbrella-h/vscode-sonic-pi/tree/fix/macos-daemon-launch) first. You may need to package and install it yourself with [vsce](https://code.visualstudio.com/api/working-with-extensions/publishing-extension#vsce).
   - Once installed, `.pi` files are recognized as Sonic Pi files, and a Run button appears in the editor.

### 2. Start the VJ

Open a terminal at the project root and run:

```bash
ruby vj.rb gem_spin
```

- `gem_spin` is the name of a visual style. See "Visual styles" below.
- If no style is specified, `gem_spin` is used by default.
- Press `Ctrl-C` to quit the VJ.

### 3. Play music

1. Open `beat.pi`, or any `.pi` file under `songs/`, in VS Code.
   - The first time you open a file, the extension starts the Sonic Pi server in the background. Give it a few seconds.
   - You don't need to open the Sonic Pi window separately.
2. Click inside the editor and press `F5` or `Alt+R` (Run) to start playback.
3. The visuals in the terminal will react to the music events in sync.

Other shortcuts:

- `Alt+S`: Stop the music.
- `Alt+T`: Run only the selected lines.

## Songs

- **Single-file songs:** For example, `songs/family_mart/family_mart.pi`. Open the file and press Run.
- **Multi-file songs:** For example, songs made of `1_rhythm.pi`, `2_chord.pi` and `3_lead.pi`. Open each file in numbered order and press Run once in each.

  **Note:** `1_rhythm.pi` provides the bar clock that the other files' loops sync to, so always run it first. It also sends the OSC messages the VJ needs.

Each song has a `song_meta.md` that records its key, structure and how to perform it live (add or remove the `#` in front of `stop` inside a loop, then press Run).

### Suggested VJ styles

| Song | Suggested style |
|---|---|
| `songs/ambient/undetectable_danger.pi` | `storm` (sends `/shadow`) |
| `songs/family_mart` | `family_mart` |
| `songs/lofi_pop` | `christmas` |
| `songs/maze_in_tpe_main_station` | `mrt` |
| `songs/synthwave` | `synthwave` |

The other songs are under `songs/`. Any song that sends OSC messages works with any VJ style.

The following two songs send no OSC messages, so they make sound only and the visuals won't react:

- `songs/tutorial.pi`: practice piece for the [handout](docs/handout.md) (in Traditional Chinese)
- `songs/ambient/sacred_ambient.pi`

## Visual styles

Each style has its own scene and its own visual reactions to the kick, snare and hat events.

| Style | Scene | kick | snare | hat |
|---|---|---|---|---|
| `gem` | Front view of a Ruby gem on a tiled background | Light travels outward from the center; the gem grows and shrinks back | A random facet flashes purple | Background tiles flash |
| `gem_spin` | A spinning octagonal gem | Turns one facet; light flows from top to bottom | A random facet flashes purple | A random vertex sparkles |
| `gems` | A row of small gems | Light spreads outward from the center; gems grow | A random gem flips over | A random gem sparkles |
| `blocks` | Symmetric LED spectrum bars | The center bar changes | Mid-range bars on both sides change | Short bars at the edges change |
| `veggies` | A row of gently swaying vegetables on a tablecloth | Vegetables jump in sequence from the center outward | A random vegetable is sliced open and rejoins | A random vegetable sends up a sparkle |
| `space` | Nebula, a flying starfield, a ringed planet and a moon | Warp jump; stars stretch into streaks | A meteor streaks across | Stars twinkle with small crosses |
| `storm` | A stormy beach with a figure watching the sea from behind | A big wave crashes ashore | Lightning strikes the distant sea | A gust of wind blows as the rain gets heavier |
| `synthwave` | An 80s Outrun-style sunset highway, with a sports car driving over a neon grid | The grid surges forward; the car bounces | Brake lights come on; the sun flashes | Stars twinkle with small crosses |
| `christmas` | A Christmas Eve living room, where a dog and a cat play with a ball of yarn | The dog and cat nod; the tree brightens | One bats the yarn ball to the other, who catches it | Random lights on the tree twinkle |
| `mrt` | Side view of the Taipei MRT, with a route map above and a moving train below | The train accelerates; passengers nod | Door lights blink; the current station on the map glows | Sparks fly from the wheels |
| `family_mart` | A Taiwanese street-corner convenience store at night | Snacks on the shelves hop in turn; lights brighten | A reflection sweeps across the glass | Small stars appear near the sign |

### Special scenes and events

Some styles support additional OSC events:

- **`storm`**: `/shadow` briefly shows a translucent afterimage of the figure.
- **`mrt`**:
  - `/station`: Triggers a station arrival.
  - `/line 0/1`: Switches between the Tamsui–Xinyi and Bannan lines.
  - Without `/station`, the train arrives automatically every 16 kicks.
- **`family_mart`**:
  - `/chime`: Opens the automatic door and sends a customer outside.
  - Without `/chime`, a customer appears automatically every 16 kicks.

All styles also have baseline motion, such as sweeping highlights, sine undulation and flowing noise, so the visuals are never completely still, even when no music events arrive.

## Troubleshooting

### No sound after pressing Run

1. Open the Command Palette in VS Code (`Cmd+Shift+P`).
2. Run `Sonic Pi: Check Install` to verify the Sonic Pi installation path.
3. Run `Sonic Pi: Start Server` to restart the server.

If Sonic Pi is installed in a different location, specify its path in the `vscode-sonic-pi.sonicPiRootDirectory` setting.

### Visuals stutter when the terminal loses focus

macOS App Nap reduces the performance of apps in the background. When the terminal moves to the background, it also slows down the VJ running inside it.

Measurements using `VJ_LOG` showed that in the background, per-frame computation is about 3× slower and the terminal reads output more than 4× slower, whether or not the machine is plugged in.

Disabling App Nap for the terminal fixes the issue. Run the command for your terminal:

```bash
# iTerm2
defaults write com.googlecode.iterm2 NSAppSleepDisabled -bool YES

# Terminal.app
defaults write com.apple.Terminal NSAppSleepDisabled -bool YES
```

After running the command, quit the terminal completely with `Cmd+Q` and reopen it for the change to take effect.

To restore the default behavior, replace `YES` with `NO`.

If the visuals still stutter, start the VJ with the following command to log the compute, output and sleep times once per second:

```bash
VJ_LOG=/tmp/vj.log ruby vj.rb storm
```

See `Stats` in `vj.rb` for the meaning of each field.

## Development

### Notes for writing songs in Sonic Pi

**1. Keep `.pi` files under about 9 KB**

The VS Code extension sends the entire file to Sonic Pi in a single UDP packet, and macOS limits UDP packets to 9216 bytes.

If the file exceeds this limit, pressing Run does nothing and no error message is shown.

Non-ASCII characters (such as Chinese) take 3 bytes each, so put longer notes in `song_meta.md` instead of the `.pi` file.

**2. Run is additive**

Pressing Run again updates the `live_loop`s with the same names using the new code. It does not stop other loops that are already running.

- To stop everything: press `Alt+S`.
- To tweak parameters live: edit the code and press Run again.

### OSC protocol

Sonic Pi sends musical events to the VJ with `osc_send`.

Place the call before the line that triggers the sound, for example:

```ruby
live_loop :kick do
  osc_send "127.0.0.1", 4561, "/kick", 1.0   # intensity 0..2, controls the visual strength
  sample :bd_haus
  sleep 1
end
```

#### Supported events

| OSC address | Description | Applies to |
|---|---|---|
| `/kick` | Kick drum hit | All styles |
| `/snare` | Snare drum hit | All styles |
| `/hat` | Hi-hat hit | All styles |
| `/glitch` | Global digital noise effect | All styles |

Each style decides how to react to an event. Events a style does not implement are ignored. `storm`, `mrt` and `family_mart` also support their own events; see "Special scenes and events" under "Visual styles".

#### The global `/glitch` effect

`/glitch` is handled centrally by `vj.rb` and works in every style.

When triggered, the screen briefly breaks into digital noise, including:

- Horizontal tearing
- RGB offset
- Corrupted screen blocks
- Neon scanlines

Text styles that do not use `VJ.pixels` get screen tearing and colored noise blocks instead.

The OSC intensity controls the strength of the effect, which fades away within a few frames.

#### Environment variables

| Variable | Description | Default |
|---|---|---|
| `VJ_PORT` | OSC listening port | `4561` |
| `VJ_DEBUG=1` | Print received OSC events to stderr | Disabled |

### Adding a visual style

Start with `styles/blocks.rb`, the simplest style:

1. Copy `styles/blocks.rb`.
2. Rename the class.
3. Save the file as `styles/<new_name>.rb`.

No registration is required. Start the new style with:

```bash
ruby vj.rb <new_name>
```

Each style is a class inheriting from `VJ::Style` and must implement the following methods:

| Method | Description |
|---|---|
| `setup` | Allocate buffers. `w` and `h` are the terminal's columns and rows. Called again when the window is resized. |
| `on_event(addr, args)` | Handle incoming OSC events. `addr` is the OSC address (e.g. `"/kick"`); `args` is an array of numbers, and `args[0]` is usually the intensity. |
| `update` | Advance the state by one frame. |
| `render` | Return the entire frame as an ANSI string. Each row must be positioned with `\e[row;1H`. |

#### Pixel styles

The following styles use pixel-based rendering:

`gem`, `gems`, `blocks`, `gem_spin`, `veggies`, `space`, `storm`, `christmas`, `synthwave`, `mrt`, `family_mart`

First, get the pixel grid size with `VJ.pixel_grid(w, h)`:

```ruby
@pw, @ph = VJ.pixel_grid(w, h)
```

Then fill an array of `[r, g, b]` values and convert it to an ANSI string with `VJ.pixels`:

```ruby
VJ.pixels(pix, @pw, @ph)
```

Each terminal character cell holds two vertically stacked pixels, using the half-block character `▀`:

- Foreground color: the top pixel.
- Background color: the bottom pixel.

So each pixel is one character wide and half a row tall, which is roughly square.

The pixel grid size is:

- `pw = w`
- `ph = h * 2`

#### Adding new music events

To have other sounds, such as bass or melody, trigger visuals:

1. Add an `osc_send` call in the Sonic Pi `.pi` file.
2. Add a matching `when` branch in the style's `on_event` method.

### Project structure

- `vj.rb`: Shared runner. Handles terminal setup and restore, OSC receiving, resize detection and the 30 FPS loop.
- `styles/<name>.rb`: One file per visual style. The file name is the name used in `ruby vj.rb <name>`.
- `lib/gem_shape.rb`: 2D gem geometry shared by `gem` and `gems`.
- `lib/glitch.rb`: The global `/glitch` noise effect, with one approach for pixel styles and one for text styles.
- `beat.pi`: Sonic Pi example with three `live_loop`s (kick / snare / hat), each sending OSC.
- `songs/<song>/`: Complete songs, made of one or more `.pi` files plus a `song_meta.md` describing the arrangement and how to perform it live.
