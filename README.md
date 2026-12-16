# VJ demo:Sonic Pi 驅動的終端機視覺

**中文** | [English](#english)

Sonic Pi 每打一個鼓點,就用 OSC 通知一支 Ruby 程式,Ruby 在終端機裡畫出會跟著節奏變化的視覺。預期展演時在 VS Code 開一個 terminal pane 跑視覺,另一邊用 Sonic Pi 寫音樂。

單檔零相依(只用 Ruby 標準庫),需要 Ruby 3.x(開發時用 3.4.2)和支援 truecolor 的終端機。終端機若支援同步輸出(DEC 2026,例如 iTerm2、Ghostty、kitty、WezTerm、Alacritty),畫面不會有由上往下掃的撕裂;macOS 內建 Terminal.app 不支援。

## 快速開始

### 1. 安裝

1. 安裝 [Sonic Pi](https://sonic-pi.net/)(v4 以上)。macOS 放在 `/Applications/Sonic Pi.app` 即可,擴充會自己找到。
2. 在 VS Code 安裝擴充 **Sonic Pi Extension**(發行者 `s00500`,ID `s00500.sonic-pi-extension`)。裝好後 `.pi` 檔會自動被當成 Sonic Pi 語言。
3. 確認 `ruby -v` 是 3.x。

### 2. 開啟視覺

在專案根目錄開一個終端機(建議 iTerm2 等支援同步輸出的終端機,或 VS Code 的 terminal pane):

```
ruby vj.rb gem_spin      # 風格名稱見下表;不給名稱預設 perlin;Ctrl-C 離開
```

### 3. 播放 Sonic Pi 檔案

1. 在 VS Code 開 `beat.pi`(或 `songs/` 底下任一個 `.pi`)。第一次開啟時擴充會在背景啟動 Sonic Pi server,等幾秒鐘;不需要另外打開 Sonic Pi 的視窗。
2. 游標點進編輯區,按 `F5` 或 `Alt+R`(擴充的「Run」)就會有聲音,終端機裡的畫面同步反應。
3. 停止音樂按 `Alt+S`。只想執行選取的幾行,按 `Alt+T`。

注意:

- **按了 Run 沒聲音:** 從命令選擇區(`Cmd+Shift+P`)執行 `Sonic Pi: Check Install` 確認安裝路徑,再執行 `Sonic Pi: Start Server`。如果 Sonic Pi 裝在別的地方,在設定 `vscode-sonic-pi.sonicPiRootDirectory` 指定路徑。
- **`.pi` 檔不能超過約 9 KB。** 擴充會把整個檔案用一個 UDP 封包送給 Sonic Pi,macOS 限制 UDP 封包最大 9216 bytes,超過時按 Run 完全沒反應,也沒有錯誤訊息。中文字一個佔 3 bytes,所以長說明請寫在 `song_meta.md`,不要寫在 `.pi` 裡。
- **Run 是累加的。** 再按一次 Run 會用新程式碼更新同名的 `live_loop`,不會中斷其他已經在跑的 loop;要全部停掉用 `Alt+S`。現場改參數就是改完直接再按 Run。

### 4. 播放 `songs/` 裡的歌

- **單檔的歌**(例如 `songs/the_new_and_the_past_family/the_new_and_the_past_family.pi`):開檔按 Run 即可。
- **分成多個檔案的歌**(`1_rhythm.pi`、`2_chord.pi`、`3_lead.pi`…):依編號順序,每個檔案各開一次、各按一次 Run。`1_rhythm.pi` 裡有節拍時鐘,其他檔案的 loop 會等它對齊,所以一定要先跑 `1_rhythm.pi`。VJ 的 OSC 也是由 `1_rhythm.pi` 送出。
- 每首歌的 `song_meta.md` 寫了 BPM、段落結構、現場操作方式(把 loop 裡 `stop` 前面的 `#` 加上或拿掉再按 Run),以及搭配的 VJ 風格:

| 歌 | VJ 風格 |
|---|---|
| `songs/synthwave` | `ruby vj.rb synthwave` |
| `songs/lofi_pop` | `ruby vj.rb christmas` |
| `songs/maze_in_tpe_main_station` | `ruby vj.rb mrt` |
| `songs/the_new_and_the_past_family` | `ruby vj.rb family_mart` |
| `songs/techno` | `ruby vj.rb techno` |
| `songs/trance` | `ruby vj.rb trance` |
| `songs/dnb` | `ruby vj.rb dnb` |
| `songs/wdta_remix` | `ruby vj.rb wdta` |

  其他有送 OSC 的歌可以搭任何一個風格。`songs/tutorial.pi` 和 `songs/ambient/sacred_ambient.pi` 沒有送 OSC,只有聲音、畫面不會反應。

### 疑難排解

終端機沒 focus 時畫面會卡:macOS 的 App Nap 會在終端機切到背景後,把終端機和在裡面跑的 VJ 一起降速(用 `VJ_LOG` 量到每幀運算慢 3 倍、終端機收輸出慢 4 倍以上;插不插電都一樣)。關掉終端機的 App Nap 就解決了,執行後要按 Cmd-Q 整個結束再打開才會生效(改回來把 `YES` 換成 `NO`):

```
defaults write com.googlecode.iterm2 NSAppSleepDisabled -bool YES   # iTerm2
defaults write com.apple.Terminal NSAppSleepDisabled -bool YES      # Terminal.app
```

還是卡的話,用 `VJ_LOG=/tmp/vj.log ruby vj.rb storm` 啟動,每秒記一行運算、輸出、睡眠的時間(各欄位的意思見 `vj.rb` 的 `Stats`)。

環境變數:`VJ_PORT`(OSC 埠,預設 4561)、`VJ_DEBUG=1`(把收到的 OSC 事件印到 stderr)。

## 檔案

```
vj.rb                共用執行器:終端機初始化與還原、OSC 接收、視窗縮放偵測、30fps 迴圈
styles/<名稱>.rb     每個視覺風格一個檔案;檔名就是 `ruby vj.rb <名稱>` 的名稱
lib/gem_shape.rb     gem、gems 共用的 2D 寶石幾何
lib/glitch.rb        /glitch 全域雜訊效果(像素風格與文字風格各一種做法)
beat.pi              Sonic Pi 端範例:kick / snare / hat 三個 live_loop,各自送 OSC
songs/<歌名>/         完整的歌:一或多個 .pi,加上說明編曲與現場操作的 song_meta.md
```

## 風格

| 風格 | 類型 | 畫面 | kick | snare | hat |
|---|---|---|---|---|---|
| `perlin` | 曲線 | Perlin noise 等高線(像指紋或年輪),文字背景上色,畫面上的字是這個檔案自己的原始碼 | 中心擴散漣漪,色盤跳一格 | 隨機位置小漣漪 | 格子閃爍 |
| `flash` | 方塊(最小範例) | 全螢幕純色 | 整個畫面閃紅 | 隨機一條橫線閃紫 | 無 |
| `gem` | 直線 | 正面的 Ruby 寶石,9 個三角形切面,背景是方格磚 | 亮光從中心逐面向外傳遞,寶石放大再縮回 | 隨機一個切面閃紫 | 背景隨機方格磚閃爍 |
| `gem_spin` | 直線 / 3D | 八角形寶石,固定光源平面著色,繞垂直軸旋轉 | 轉一個切面,亮光從頂部流到底部 | 隨機一個切面閃紫 | 隨機頂點出現閃光十字 |
| `gems` | 直線 | 磚塊式排列的一整排小寶石,每顆是不同深淺的紅色 | 亮光從畫面中心向外擴散,寶石隨之放大 | 隨機一顆整個翻轉 | 隨機一顆的一個切面閃光 |
| `blocks` | 方塊 | LED 方塊矩陣,左右對稱的頻譜條,頂端有會緩慢掉落的峰值標記 | 中央的長條 | 兩側中段的長條 | 外緣的短條 |
| `veggies` | 像素 | 格子桌布上站著一排蔬菜(番茄、紅蘿蔔、茄子、花椰菜、玉米),平時輕輕搖擺 | 全部從中心向外依序跳起來,桌布閃一下 | 隨機一顆被一刀切開,兩半分開再合回 | 隨機一顆冒出往上飄的亮點 |
| `space` | 像素 / 3D | 太空:緩慢飄動的星雲、朝鏡頭飛來的 3D 星空、右下角有環的氣體巨行星,一顆衛星繞著它轉(會繞到行星後面) | 曲速跳躍:星星拉成往外衝的光線,行星環發亮 | 一顆流星劃過天空 | 隨機幾顆星星閃出小十字 |
| `storm` | 像素 | 陰天暴風雨的海灘:厚重烏雲隨風飄過,雲後透出一點光;海面像長曝光的海景,遠處在霧裡和天空融在一起,近處是暗色的長筆觸湧浪,光在海面拉出一條碎銀色的倒影;半透明的蕾絲狀浪花在沙灘上來回沖刷並留下濕沙,一直下著斜雨;沙灘中間站著一個穿長大衣的人背對鏡頭看海,圍巾被風吹向一側。`/shadow` 會讓這個人的半透明殘影短暫出現在別處(本人留在原地):殘影和本人是同一套身形(大衣、圍巾、逆光輪廓),出現在左邊或右邊,有時往那一側慢慢走開、有時從畫面邊緣朝中間走進來 | 大浪拍岸:浪線衝上沙灘,浪花飛濺 | 閃電:分岔的雷擊打在遠方海面,整個畫面閃爍,人保持黑色剪影、輪廓光變亮 | 一陣強風:雨變大、斜得更厲害,圍巾和大衣下擺被吹得更猛 |
| `synthwave` | 像素 / 3D | 80 年代 Outrun 風格的夕陽公路:紫到粉紅的漸層夜空和星星,一顆黃橘粉漸層的復古太陽,下半部被橫條切開、條紋慢慢往下飄;兩側是霓虹青色稜線的山,山上有淡淡的等高線;地面是往地平線延伸的洋紅色透視網格,遠處融進粉紅色的霧;中間一台從後面看的跑車在網格上開,車道輕輕左右飄。搭配 `songs/synthwave` | 網格往前衝一下、線條變亮,車子顛一下 | 剎車燈亮起、周圍暈開紅光,太陽同時閃一下 | 隨機幾顆星星閃出小十字 |
| `christmas` | 像素 | 聖誕夜溫馨的客廳,電影感的 lofi 畫面:左邊坐著一隻戴聖誕帽的德國牧羊犬幼犬(黃褐色毛、披風般的黑色背鞍、黑色口鼻和額頭紋路、大立耳),右邊坐著一隻戴紅項圈和金鈴鐺的黑貓(黃綠色大眼睛、白鬍鬚),兩隻在中間的針織圓地毯上把紅色毛線球推來推去,毛線球後面拖著一條毛線,兩隻的眼睛都會跟著球轉。後牆中間是聖誕樹,樹下堆著包裝好的禮物;左邊有下雪的窗戶,右邊有花圈,上面掛著燈串。牆和樹在淺景深裡是模糊的,燈是圓形散景光點;動物畫得比房間大一些好看清楚臉,動物、禮物、地毯和毛線是清楚的貼紙風格(蠟筆線條、抗鋸齒),主光是中間聖誕樹的暖光,整張再加暗角和底片顆粒。平時兩隻會呼吸眨眼、狗尾巴搖、貓尾巴晃。搭配 `songs/lofi_pop` | 狗點頭吐舌頭、尾巴搖得更用力,貓跟著點頭、鈴鐺閃一下,聖誕樹和燈串變亮 | 拿著毛線球的那隻伸手把球拍過去,球一路滾、彈到對面,另一隻伸手接住,開心地瞇起眼睛(狗還會吐舌頭搖尾巴);接球時再來一下 snare 會直接拍回去 | 聖誕樹上隨機幾顆燈閃亮,窗外星星閃一下 |
| `mrt` | 像素 | 台北捷運側面:上方是車廂內的路線圖(線別標誌 R / BL、站名、12 個站、台北車站的轉乘記號、黃色列車位置),下方是銀色列車在隧道裡跑,車身有線別色帶,亮著的車窗裡坐著乘客,上方日光燈往後流過,下方是鐵軌和枕木。`/station` 進站:列車減速停在磁磚月台(掛著站名牌),開門、關門再開走;`/line 0/1` 切換淡水信義線(紅)/ 板南線(藍),換線時在台北車站轉乘。沒收到 `/station` 時每 16 個 kick 自動進站。搭配 `songs/maze_in_tpe_main_station` | 加速、燈光拉長變亮,車身彈一下,乘客點頭 | 車門燈閃爍,路線圖上目前這站發出一圈光 | 車輪噴出火花 |
| `family_mart` | 像素 | 台灣街角便利商店的夜晚,可愛像素風:公寓一樓的店面(樓上有鐵窗、冷氣機、頂樓水塔),招牌是綠白藍條紋加 OPEN 24H,透明玻璃後面是飲料冰箱、零食貨架、櫃台後的店員和冒煙的關東煮鍋,中間是自動門;隔壁店家鐵捲門拉下,門口坐著一隻橘貓,路上偶爾有機車騎過。`/chime` 自動門打開、飄出音符、一位客人提著袋子走出來;沒收到 `/chime` 時每 16 個 kick 自動有客人出來。搭配 `songs/the_new_and_the_past_family` | 貨架上的零食輪流跳一下,天花板燈和騎樓地面的光變亮,店員和貓點頭 | 玻璃上掃過一道反光,招牌條紋閃亮 | 招牌附近冒出小星星 |
| `techno` | 像素 / 3D | 凌晨四點的柏林混凝土地下碉堡,一點透視往裡看的長隧道:天花板和兩側牆上一排排紅色燈管(每四根有一根白的)一路延伸到發光的盡頭,煙霧瀰漫;前景是背對鏡頭的人群黑色剪影,頭頂鑲著一圈紅光,一路往霧裡排過去。綠色和白色雷射從遠端兩角、天花板和兩側牆面發射,打到混凝土上有亮點,平常是暗的,只在鼓點時硬切亮起,每次換圖樣或位置:橫向掃過、上下擺動的光片、原地開合的扇形、兩側交叉的 X、平行光束一起滑動。`/kick` 力度 1.5 以上是 impact:全白閃光,一圈白紅色光環沿著隧道衝出來,所有雷射同時打出密集的交叉光網再硬切熄滅,人群舉手。搭配 `songs/techno` | 燈管從遠端往鏡頭一波波亮起,煙霧變亮,人群跟著點頭;雷射亮起幾幀並換圖樣 | 白色閃光,雷射爆亮一下並加上白色光束 | 雷射單幀閃爍,煙霧裡閃出小亮點 |
| `trance` | 像素 | 雲海上的日出:天空從深藍、紫一路漸層到地平線的洋紅和金色,一顆巨大的太陽坐在雲頂上,光芒緩慢旋轉;三層背光、鑲金邊的積雲以不同速度飄過,暖色光點往上飄,高處還掛著幾顆星。snare roll 會累積能量:越密越強,地平線越燒越亮、光芒轉得越快、光點升得越快越多;roll 結束後第一個 kick 是 drop,能量一次釋放成白金色閃光、從太陽擴散的光環和一陣火花。搭配 `songs/trance` | 太陽脈動、光暈變大,光芒變亮變長,雲邊發亮,一道橫向鏡頭光條閃過 | 累積 build-up 能量(依力度),drop 時釋放 | 星星閃出十字,雲邊冒出小亮點 |
| `dnb` | 像素 | 夜晚的霓虹叢林:好幾層樹冠、棕櫚、香蕉樹和蕨類以不同速度橫向飄移,後面是被葉子半遮住的淡色月亮;兩個下角是巨大的龜背芋葉片,頂端垂著一圈葉子。蘑菇、花、藤蔓尖端和苔蘚發出青色 / 萊姆綠 / 洋紅色的光,地面有霧,螢火蟲到處飛。174 BPM 很快,所有反應大約 6 到 10 幀內就退掉。搭配 `songs/dnb` | 發光變亮,每顆蘑菇周圍的地面擴散出光環,前景葉片往下一沉,霧氣起漣漪 | 力度 1.0:青白色閃光從隨機一點掃過樹冠,葉緣和葉脈亮起來,葉子和藤蔓晃動;ghost(力度 0.3):隨機一個蘑菇、花或藤蔓尖端閃一下白光 | 幾隻螢火蟲變亮,閃出小星芒 |
| `wdta` | 像素 | 雨夜的街道側面:兩棟公寓隔著馬路相對,各有一扇亮著燈的陽台窗,窗裡的人影低頭看手機,臉被藍色螢幕照亮;中間是彎月、飄過的雲和遠方天際線,下面有路燈的光錐、紫青色霓虹招牌、粉紅霓虹愛心,濕馬路倒映著所有燈光。平時其中一人偶爾抬頭再低頭,偶爾有車帶著車燈光條開過。搭配 `songs/wdta_remix` | 城市窗戶、天際線和霓虹愛心一起亮一下,路面倒影起漣漪、濺起水圈,兩個人點頭 | 一邊的手機(左右輪流)冒出「…」對話泡泡,螢幕閃一下,泡泡飄到街道中間就碎成光點,訊息永遠到不了對面 | 雨滴反光,星星和幾扇窗戶閃爍 |

所有風格平時都會有基本動態(高光掃過、sine 起伏、noise 流動),不會在沒有事件時完全靜止。

## OSC 協定

Sonic Pi 端用 `osc_send`(訊息要在鼓點發聲前送出,見下方「已知限制」):

```ruby
osc_send "127.0.0.1", 4561, "/kick", 1.0   # 第一個參數是力度 0..2,縮放視覺強度
```

目前事件:`/kick`、`/snare`、`/hat`(`storm` 另外接受 `/shadow`;`mrt` 另外接受 `/station` 與 `/line`;`family_mart` 另外接受 `/chime`)。各風格自己決定怎麼反應;沒處理的事件會被忽略。

`/glitch` 是全域效果,由 `vj.rb` 處理,所有風格都有:畫面出現數位雜訊(橫向撕裂、RGB 錯位、壞掉的區塊、霓虹掃描線;`perlin`、`flash` 這類文字風格則是撕裂加上彩色雜訊方塊),力度決定強度,幾幀內就消失。

## 新增風格

複製 `styles/flash.rb`(最小範例),改 class 名稱,放在 `styles/<新名稱>.rb`,不需要註冊。一個風格是繼承 `VJ::Style` 的 class,實作:

| 方法 | 說明 |
|---|---|
| `setup` | 配置緩衝。`w`、`h` 是終端機欄數與列數;視窗縮放時會再呼叫一次 |
| `on_event(addr, args)` | 收到 OSC。`addr` 例如 `"/kick"`,`args` 是數字陣列,`args[0]` 通常是力度 |
| `update` | 推進一幀的狀態 |
| `render` | 回傳整幀的 ANSI 字串(每列要用 `\e[列;1H` 定位) |

像素類的風格(`gem`、`gems`、`blocks`、`gem_spin`、`veggies`、`space`、`storm`、`christmas`、`synthwave`、`mrt`、`family_mart`、`techno`、`trance`、`dnb`、`wdta`)用 `@pw, @ph = VJ.pixel_grid(w, h)` 取得像素格大小,填好 `[r,g,b]` 陣列後回傳 `VJ.pixels(pix, @pw, @ph)` 轉成 ANSI。每個字元格是上下兩個像素(半格字元 `▀`,前景色 = 上、背景色 = 下),所以一個像素 = 1 個字寬 × 半列高(大約是正方形),`pw = w`、`ph = h * 2`。

## perlin 風格的運作方式與參數

每一幀依序:

1. **算 noise 場。** `field(x, y)` = 兩層 Perlin noise(第二層頻率 2.3 倍、權重 0.2)。座標會隨時間加上 `DRIFT`,整個圖樣緩慢滑動,避免某些區域看起來不動。
2. **只在粗網格上取樣。** 每 2 個像素才算一次 noise(存在 `@fgrid`),其餘用雙線性內插,noise 呼叫減為 1/4。
3. **畫等高線。** 場值乘上 `BANDS`,取到最近整數的距離,再除以局部梯度換算成「像素距離」,所以每條線在螢幕上寬度一致(`LINE_PX`)。線擠得比約 `1/MAX_GRAD` 像素還近時淡出,避免摩爾紋。
4. **粒子。** 粒子沿等高線切線方向(垂直於梯度)移動,經過的格子寫進 `@glow`(每幀乘以 `GLOW_DECAY` 衰減),把該格子的顏色提亮。
5. **事件。** kick / snare 會加入一個擴散中的漣漪(`@rings`),直接疊加在 noise 場上,所以等高線會被推擠變形;kick 另外讓色盤偏移一格(`@hue`)。
6. **輸出。** 一格 = 一個像素 = 2 個字寬 × 1 列高。字元來自檔案自己的原始碼(只留可見 ASCII),按位置固定排列;顏色放在文字背景。

可調參數(`styles/perlin.rb` 上方):

| 參數 | 目前值 | 作用 |
|---|---|---|
| `SCALE` | 0.011 | 越小,圈越大 |
| `BANDS` | 24.0 | 每單位 noise 的等高線數,越大線越密 |
| `LINE_PX` | 0.5 | 線的半寬(像素) |
| `MAX_GRAD` | 0.7 | 線密到這個程度會淡出 |
| `SPEED` | 0.001 | 每幀時間步進,越小動得越慢 |
| `DRIFT` | `[7.0, 4.5]` | 圖樣滑動速度(像素 / 單位 t) |
| `PARTICLE_STEP` | 0.12 | 粒子每幀移動的像素數 |
| `GLOW_DECAY` | 0.75 | 粒子殘影衰減,越大拖尾越長 |
| `SATURATION` | 1.2 | 色盤飽和度,1.0 為原色 |
| `DIM` | `#1c1a29` | 沒著色的字的顏色(底色 `BASE` 是 `#191724`) |
| `RING_LIFE` | 90 | 漣漪存活幀數 |

## 目前狀態與已知限制

- **`vj.rb` 與 `styles/` 底下的風格,都還沒有人在真正的終端機裡搭配 Sonic Pi 看過。** 只有舊的單檔 `perlin.rb`(已刪除,可從 git 歷史找回)實際配 Sonic Pi 跑過(有聲音、畫面有反應)。新結構的驗證都是用腳本:語法、用假的 OSC 送端測 OSC 解析與事件接收、把畫面轉成文字確認輪廓(`gem`、`gem_spin`、`gems`、`blocks`)、`gem` 比對過 kick 前後畫面確實不同、200×50 下每幀耗時(各風格約 0.1 到 12 ms,預算是 33 ms)。所有顏色、速度、強度都是憑推測調的,請每個風格都實際跑一次。
- **聲畫同步沒有實測。** Sonic Pi 會提前排程聲音,預期 `osc_send` 與聲音同時間送出,若實際上畫面比聲音早或晚,需要在 `vj.rb` 加一個延遲參數。
- **`gems` 在小視窗只有 2 到 3 顆。** 寶石大小由視窗高度決定;想要更密就調 `setup` 裡的 `2.3`(間距)和 `1.95`(大小)。
- **`gem_spin` 的高光偏亮。** 鏡面反射(`HALF` 的 28 次方)加上 kick 的白光疊在一起時,某些切面會接近純白,可調 `face_color` 裡的係數。
- **`DIM` 非常接近背景(perlin)。** 和 `BASE` 只差幾個色階,在低亮度螢幕上沒著色的程式碼幾乎看不見。想看見隱約的程式碼,可調回 `#201e2f` 或 `#26233a`。
- **平緩區域線會很稀疏(perlin)。** 這是等高線的特性(線寬已用梯度正規化,不會再糊成一團)。
- **效能瓶頸通常是終端機本身。** 每幀輸出量大時,繪製速度取決於終端機。
- **事件只有 `/kick`、`/snare`、`/hat`。** 想要別的聲音(貝斯、旋律)觸發視覺,在 `.pi` 加 `osc_send`,並在風格的 `on_event` 加一個 `when`。

## 設計歷程(perlin)

1. 最初版本:彩色 Perlin noise 粒子沿流場移動,半格字元 `▀` 顯示。
2. 改用 Rosé Pine 配色。
3. 改成等高線(指紋 / 年輪感),再加回沿線流動的粒子。
4. 效能優化:noise 展開、粗網格內插、色碼去重與快取、同步輸出。
5. 修「糊成一坨」:線寬改用梯度換算成螢幕像素。
6. 加 `DRIFT`,避免有區域看起來不動。
7. 改用本檔案原始碼當像素,先是字色上色,後改成文字背景上色。
8. 加入 OSC 接收與漣漪,再抽成 `vj.rb` + `styles/` 的結構,並加入直線 / 方塊類的風格。

---

<a id="english"></a>

# VJ demo: terminal visuals driven by Sonic Pi

Every time Sonic Pi plays a drum hit, it notifies a Ruby program over OSC, and Ruby draws visuals in the terminal that change with the rhythm. The intended live setup is a VS Code terminal pane running the visuals on one side, with music being written in Sonic Pi on the other.

A single file with zero dependencies (Ruby standard library only). Requires Ruby 3.x (developed on 3.4.2) and a terminal with truecolor support. If the terminal supports synchronized output (DEC 2026, e.g. iTerm2, Ghostty, kitty, WezTerm, Alacritty), there is no top-to-bottom tearing; macOS's built-in Terminal.app does not support it.

## Quick start

### 1. Install

1. Install [Sonic Pi](https://sonic-pi.net/) (v4 or later). On macOS, putting it at `/Applications/Sonic Pi.app` is enough; the extension finds it on its own.
2. In VS Code, install the **Sonic Pi Extension** (publisher `s00500`, ID `s00500.sonic-pi-extension`). Once installed, `.pi` files are recognized as Sonic Pi automatically.
3. Make sure `ruby -v` reports 3.x.

### 2. Start the visuals

Open a terminal at the project root (ideally one with synchronized output such as iTerm2, or a VS Code terminal pane):

```
ruby vj.rb gem_spin      # style names in the table below; defaults to perlin if omitted; Ctrl-C to quit
```

### 3. Play a Sonic Pi file

1. Open `beat.pi` (or any `.pi` under `songs/`) in VS Code. The first time, the extension starts the Sonic Pi server in the background; give it a few seconds. You don't need to open the Sonic Pi window.
2. Click into the editor and press `F5` or `Alt+R` (the extension's "Run"). You'll hear sound and the visuals in the terminal will react in sync.
3. Press `Alt+S` to stop the music. To run only the selected lines, press `Alt+T`.

Notes:

- **No sound after Run:** from the Command Palette (`Cmd+Shift+P`), run `Sonic Pi: Check Install` to verify the install path, then `Sonic Pi: Start Server`. If Sonic Pi is installed somewhere else, set the path in the `vscode-sonic-pi.sonicPiRootDirectory` setting.
- **`.pi` files must stay under about 9 KB.** The extension sends the whole file to Sonic Pi in a single UDP packet, and macOS caps UDP packets at 9216 bytes. Anything larger does nothing at all when you press Run, with no error message. Non-ASCII characters (e.g. Chinese) take 3 bytes each, so put long notes in `song_meta.md`, not in the `.pi` file.
- **Run is additive.** Pressing Run again updates the `live_loop`s with the same names using the new code, without interrupting other loops that are already running; use `Alt+S` to stop everything. Live tweaking is just editing and pressing Run again.

### 4. Play the songs in `songs/`

- **Single-file songs** (e.g. `songs/the_new_and_the_past_family/the_new_and_the_past_family.pi`): open the file and press Run.
- **Songs split into several files** (`1_rhythm.pi`, `2_chord.pi`, `3_lead.pi`, …): open each file in numbered order and press Run once in each. `1_rhythm.pi` holds the bar clock that the other files' loops sync to, so always run `1_rhythm.pi` first. The VJ OSC messages are also sent from `1_rhythm.pi`.
- Each song's `song_meta.md` lists the BPM, the song structure, how to perform it live (add or remove the `#` in front of `stop` inside a loop, then press Run), and the matching VJ style:

| Song | VJ style |
|---|---|
| `songs/synthwave` | `ruby vj.rb synthwave` |
| `songs/lofi_pop` | `ruby vj.rb christmas` |
| `songs/maze_in_tpe_main_station` | `ruby vj.rb mrt` |
| `songs/the_new_and_the_past_family` | `ruby vj.rb family_mart` |
| `songs/techno` | `ruby vj.rb techno` |
| `songs/trance` | `ruby vj.rb trance` |
| `songs/dnb` | `ruby vj.rb dnb` |
| `songs/wdta_remix` | `ruby vj.rb wdta` |

  Other songs that send OSC work with any style. `songs/tutorial.pi` and `songs/ambient/sacred_ambient.pi` send no OSC: they make sound only and the visuals won't react.

### Troubleshooting

The visuals stutter when the terminal is not focused: macOS App Nap slows down the terminal and the VJ running inside it once the terminal goes to the background (measured with `VJ_LOG`: per-frame compute is 3× slower and the terminal reads output more than 4× slower, plugged in or not). Disabling App Nap for the terminal fixes it. After running the command, quit the terminal completely with Cmd-Q and reopen it for the change to take effect (to revert, replace `YES` with `NO`):

```
defaults write com.googlecode.iterm2 NSAppSleepDisabled -bool YES   # iTerm2
defaults write com.apple.Terminal NSAppSleepDisabled -bool YES      # Terminal.app
```

If it still stutters, start with `VJ_LOG=/tmp/vj.log ruby vj.rb storm`, which logs compute, output and sleep times once per second (see `Stats` in `vj.rb` for what each field means).

Environment variables: `VJ_PORT` (OSC port, default 4561), `VJ_DEBUG=1` (print received OSC events to stderr).

## Files

```
vj.rb                shared runner: terminal setup and restore, OSC receiving, resize detection, 30fps loop
styles/<name>.rb     one file per visual style; the file name is the name used in `ruby vj.rb <name>`
lib/gem_shape.rb     2D gem geometry shared by gem and gems
lib/glitch.rb        /glitch global noise effect (one approach for pixel styles, one for text styles)
beat.pi              Sonic Pi example: three live_loops (kick / snare / hat), each sending OSC
songs/<song>/        full songs: one or more .pi files plus a song_meta.md on the arrangement and live performance
```

## Styles

| Style | Type | Scene | kick | snare | hat |
|---|---|---|---|---|---|
| `perlin` | Curves | Perlin noise contour lines (like fingerprints or tree rings), colored on the text background; the characters on screen are this file's own source code | Ripple spreading from the center, palette shifts one step | Small ripple at a random position | Cells flicker |
| `flash` | Blocks (minimal example) | Full-screen solid color | Whole screen flashes red | A random horizontal line flashes purple | None |
| `gem` | Straight lines | Front view of a Ruby gem with 9 triangular facets, on a checkered tile background | Light travels outward facet by facet from the center; the gem grows then shrinks back | A random facet flashes purple | Random background tiles flicker |
| `gem_spin` | Straight lines / 3D | Octagonal gem, flat-shaded with a fixed light source, rotating around the vertical axis | Rotates one facet; light flows from top to bottom | A random facet flashes purple | A sparkle cross appears at a random vertex |
| `gems` | Straight lines | A whole row of small gems in a brick layout, each a different shade of red | Light spreads outward from the screen center; gems grow as it passes | A random gem flips over | One facet of a random gem sparkles |
| `blocks` | Blocks | LED block matrix: a symmetric spectrum bar display with slowly falling peak markers on top | Center bars | Mid bars on both sides | Short bars at the outer edges |
| `veggies` | Pixel | A row of vegetables (tomato, carrot, eggplant, cauliflower, corn) standing on a checkered tablecloth, gently swaying | All jump in turn from the center outward; the tablecloth flashes | A random one is sliced in half; the halves separate and rejoin | A random one emits a rising spark |
| `space` | Pixel / 3D | Space: slowly drifting nebula, a 3D starfield flying toward the camera, a ringed gas giant in the lower right with a moon orbiting it (passing behind the planet) | Warp jump: stars stretch into streaks rushing outward, planet rings glow | A meteor streaks across the sky | A few random stars twinkle with small crosses |
| `storm` | Pixel | A stormy beach on an overcast day: heavy dark clouds drift by on the wind with a little light showing through; the sea looks like a long-exposure seascape, blending into the sky in the mist far away, with dark long-stroke swells up close and light stretching a broken silver reflection across the water; translucent lace-like foam washes back and forth on the sand leaving wet sand behind, under constant slanting rain; in the middle of the beach a figure in a long coat stands with their back to the camera looking out to sea, scarf blown to one side. `/shadow` briefly makes a translucent afterimage of the figure appear elsewhere (the figure stays put): the afterimage has the same silhouette (coat, scarf, rim light), appears on the left or right, and sometimes slowly walks away toward that side, sometimes walks in from the screen edge toward the center | A big wave crashes ashore: the wave line surges up the sand, spray flies | Lightning: a forked bolt strikes the distant sea, the whole screen flashes, the figure stays a black silhouette with a brighter rim light | A gust of wind: rain gets heavier and more slanted, scarf and coat hem whip harder |
| `synthwave` | Pixel / 3D | An 80s Outrun-style sunset highway: purple-to-pink gradient night sky with stars, a retro yellow-orange-pink gradient sun whose lower half is cut by horizontal stripes that slowly drift down; neon-cyan-ridged mountains on both sides with faint contour lines; a magenta perspective grid stretching to the horizon, fading into pink fog in the distance; a sports car seen from behind drives on the grid in the middle, drifting gently left and right. Pairs with `songs/synthwave` | Grid surges forward with brighter lines, the car bounces | Brake lights come on with a red glow; the sun flashes at the same time | A few random stars twinkle with small crosses |
| `christmas` | Pixel | A cozy living room on Christmas Eve, cinematic lofi look: on the left sits a German Shepherd puppy in a Santa hat (tan fur, cape-like black saddle, black muzzle and forehead markings, big upright ears); on the right sits a black cat with a red collar and gold bell (big yellow-green eyes, white whiskers). They bat a red ball of yarn back and forth on the round knit rug between them, the ball trailing a strand of yarn, and both pairs of eyes follow the ball. A Christmas tree stands in the middle of the back wall with wrapped presents underneath; a snowy window on the left, a wreath on the right, string lights hanging above. The wall and tree are blurred with shallow depth of field and the lights are round bokeh; the animals are drawn a bit larger than the room so their faces are clear; animals, presents, rug and yarn are crisp sticker-style (crayon outlines, anti-aliased); the key light is the warm glow of the central tree, with vignette and film grain over everything. At rest, both breathe and blink, the dog wags its tail, the cat swishes its tail. Pairs with `songs/lofi_pop` | The dog nods and sticks out its tongue, wagging harder; the cat nods along, its bell flashes; the tree and string lights brighten | Whoever has the yarn ball bats it over; it rolls and bounces to the other side, where the other one reaches out to catch it and squints happily (the dog also sticks out its tongue and wags); another snare right after the catch bats it straight back | Random lights on the tree twinkle, stars outside the window flash |
| `mrt` | Pixel | Side view of the Taipei MRT: above is the in-car route map (line badge R / BL, station names, 12 stations, transfer mark at Taipei Main Station, yellow train position marker); below, a silver train runs through a tunnel, the car body has a line-colored stripe, passengers sit in the lit windows, fluorescent lights stream past above, rails and sleepers below. `/station` arrives at a station: the train slows and stops at a tiled platform (with a station name sign), doors open, close, and it departs; `/line 0/1` switches between the Tamsui–Xinyi line (red) and the Bannan line (blue), transferring at Taipei Main Station. Without `/station`, it automatically arrives at a station every 16 kicks. Pairs with `songs/maze_in_tpe_main_station` | Accelerates, lights stretch and brighten, the car body bounces, passengers nod | Door lights blink, the current station on the route map pulses a ring of light | Sparks fly from the wheels |
| `family_mart` | Pixel | A Taiwanese street-corner convenience store at night, cute pixel style: a ground-floor shop in an apartment building (window bars, air conditioners and a rooftop water tank above), a sign with green-white-blue stripes and OPEN 24H; behind the clear glass are drink fridges, snack shelves, a clerk behind the counter and a steaming oden pot, with an automatic door in the middle; the shop next door has its rolling shutter down, an orange cat sits in front of it, and scooters occasionally ride by. `/chime` opens the automatic door, music notes float out and a customer walks out carrying a bag; without `/chime`, a customer comes out automatically every 16 kicks. Pairs with `songs/the_new_and_the_past_family` | Snacks on the shelves hop one after another, ceiling lights and the arcade floor brighten, the clerk and cat nod | A reflection sweeps across the glass, sign stripes flash | Little stars pop out near the sign |
| `techno` | Pixel / 3D | A Berlin concrete bunker at 4 a.m., a long tunnel in one-point perspective: rows of red light tubes (every fourth one white) run across the ceiling and up the walls toward a hazy, glowing far end; in front, a crowd of black silhouettes seen from behind, red light along the tops of their heads, recedes into the fog. Green and white lasers fire from the far corners, the ceiling and both walls, with hot dots where they hit the concrete. They are dark between hits and cut on hard on the beat, each time in a new pattern or position: a horizontal scan, tilting sheets, a fan opening and closing in place, an X from opposite walls, or parallel beams sliding together. `/kick` with velocity 1.5 or more is an impact: a full white strobe, a white-red ring shooting down the tunnel, every laser firing at once in a dense crossing web before a hard cut, and hands going up. Pairs with `songs/techno` | Tubes fire in a wave from the far end toward the camera, the haze brightens, the crowd dips; lasers cut on for a few frames in a new pattern | White strobe, lasers fire a quick bright burst with extra white beams | Single-frame laser flickers, specks sparkle in the haze |
| `trance` | Pixel | Sunrise above a sea of clouds: a navy-to-violet sky fades into magenta and gold at the horizon, a huge sun sits on the cloud tops with slowly turning god rays, three layers of backlit gold-edged cumulus drift at different speeds, warm light specks float upward and a few last stars hang high up. The snare roll builds energy: the denser it gets, the hotter the horizon burns, the faster the rays spin and the faster and thicker the specks rise; the first kick after the roll is the drop, releasing it all as a white-gold flash, light rings expanding from the sun and a shower of sparks. Pairs with `songs/trance` | The sun pulses and its glow swells, rays brighten and reach further, cloud edges flare, a horizontal lens streak flashes | Adds build-up energy (by velocity), released at the drop | Stars twinkle with a cross, sparkles flicker along cloud edges |
| `dnb` | Pixel | A neon jungle at night: layers of canopy, palms, banana plants and ferns drift sideways at different speeds under a pale moon half hidden by leaves; huge slit monstera leaves frame the bottom corners and a leafy fringe hangs from the top. Mushrooms, flowers, vine tips and moss glow cyan / lime / magenta, mist lies along the ground and fireflies wander. At 174 BPM everything is fast, so each reaction dies away within about 6-10 frames. Pairs with `songs/dnb` | The glow pulses brighter with rings spreading on the ground around every mushroom, the foreground leaves dip, a ripple runs through the mist | Velocity 1.0: a cyan-white flash sweeps through the canopy from a random point, lighting leaf edges and veins, leaves and vines shake; ghost (velocity 0.3): one mushroom, flower or vine tip flickers white | A few fireflies blink brighter with a small star burst |
| `wdta` | Pixel | A rainy night street seen from the side: two apartment blocks face each other across the road, each with one lamp-lit balcony window where a silhouette looks down at a phone glowing blue on their face; between them a crescent moon, drifting clouds and a distant skyline; below, a streetlamp's cone of light, a lilac/teal neon sign, a pink neon heart and a wet road mirroring all the lights. Now and then one of them looks up from the phone, and a car passes with headlight streaks. Pairs with `songs/wdta_remix` | City windows, skyline lights and the neon heart pulse, road reflections ripple with splash rings, both figures nod | A "…" typing bubble launches from one phone (alternating sides) and that screen flashes; the bubble floats out over the street and breaks into sparkles halfway, so the message never arrives | Raindrops glint, stars and a few windows flicker |

Every style has some baseline motion (sweeping highlights, sine undulation, noise flow), so nothing is ever completely still when no events arrive.

## OSC protocol

On the Sonic Pi side, use `osc_send` (send the message before the drum sounds; see "Known limitations" below):

```ruby
osc_send "127.0.0.1", 4561, "/kick", 1.0   # first argument is intensity 0..2, scales the visual strength
```

Current events: `/kick`, `/snare`, `/hat` (`storm` also accepts `/shadow`; `mrt` also accepts `/station` and `/line`; `family_mart` also accepts `/chime`). Each style decides how to react; unhandled events are ignored.

`/glitch` is a global effect handled by `vj.rb` and available in every style: the screen breaks into digital noise (horizontal tearing, RGB offset, corrupted blocks, neon scanlines; text styles like `perlin` and `flash` get tearing plus colored noise blocks instead). The intensity sets the strength, and it fades within a few frames.

## Adding a style

Copy `styles/flash.rb` (the minimal example), rename the class, and save it as `styles/<new_name>.rb`; no registration needed. A style is a class inheriting from `VJ::Style` that implements:

| Method | Description |
|---|---|
| `setup` | Allocate buffers. `w`, `h` are the terminal's columns and rows; called again on resize |
| `on_event(addr, args)` | OSC received. `addr` is e.g. `"/kick"`, `args` is an array of numbers, `args[0]` is usually intensity |
| `update` | Advance state by one frame |
| `render` | Return the whole frame as an ANSI string (each row must be positioned with `\e[row;1H`) |

Pixel styles (`gem`, `gems`, `blocks`, `gem_spin`, `veggies`, `space`, `storm`, `christmas`, `synthwave`, `mrt`, `family_mart`, `techno`, `trance`, `dnb`, `wdta`) get the pixel grid size with `@pw, @ph = VJ.pixel_grid(w, h)`, fill an array of `[r,g,b]`, and return `VJ.pixels(pix, @pw, @ph)` to convert it to ANSI. Each character cell holds two pixels stacked vertically (half-block character `▀`, foreground = top, background = bottom), so one pixel = 1 character wide × half a row tall (roughly square), with `pw = w` and `ph = h * 2`.

## How the perlin style works, and its parameters

Each frame, in order:

1. **Compute the noise field.** `field(x, y)` = two octaves of Perlin noise (the second at 2.3× frequency, weight 0.2). Coordinates are offset by `DRIFT` over time so the whole pattern slides slowly, avoiding regions that look frozen.
2. **Sample only on a coarse grid.** Noise is computed every 2 pixels (stored in `@fgrid`) and bilinearly interpolated in between, cutting noise calls to 1/4.
3. **Draw contour lines.** Multiply the field value by `BANDS`, take the distance to the nearest integer, and divide by the local gradient to convert it to a "pixel distance", so every line has the same on-screen width (`LINE_PX`). Lines closer together than about `1/MAX_GRAD` pixels fade out to avoid moiré.
4. **Particles.** Particles move along the contour tangent (perpendicular to the gradient); the cells they pass are written into `@glow` (decayed by `GLOW_DECAY` each frame), brightening those cells' colors.
5. **Events.** kick / snare add an expanding ripple (`@rings`) that is added directly onto the noise field, so the contour lines get pushed and warped; kick also shifts the palette by one step (`@hue`).
6. **Output.** One cell = one pixel = 2 characters wide × 1 row tall. Characters come from the file's own source code (visible ASCII only), laid out at fixed positions; color goes on the text background.

Tunable parameters (top of `styles/perlin.rb`):

| Parameter | Current value | Effect |
|---|---|---|
| `SCALE` | 0.011 | Smaller means bigger rings |
| `BANDS` | 24.0 | Contour lines per unit of noise; larger means denser lines |
| `LINE_PX` | 0.5 | Line half-width (pixels) |
| `MAX_GRAD` | 0.7 | Lines fade out once they get this dense |
| `SPEED` | 0.001 | Time step per frame; smaller means slower motion |
| `DRIFT` | `[7.0, 4.5]` | Pattern slide speed (pixels / unit t) |
| `PARTICLE_STEP` | 0.12 | Pixels a particle moves per frame |
| `GLOW_DECAY` | 0.75 | Particle trail decay; larger means longer trails |
| `SATURATION` | 1.2 | Palette saturation; 1.0 is the original colors |
| `DIM` | `#1c1a29` | Color of uncolored characters (the background `BASE` is `#191724`) |
| `RING_LIFE` | 90 | Ripple lifetime in frames |

## Current status and known limitations

- **None of `vj.rb` or the styles under `styles/` have been watched by anyone in a real terminal alongside Sonic Pi.** Only the old single-file `perlin.rb` (deleted, recoverable from git history) actually ran with Sonic Pi (sound played, visuals reacted). The new structure was verified only with scripts: syntax, OSC parsing and event receipt using a fake OSC sender, rendering frames to text to check outlines (`gem`, `gem_spin`, `gems`, `blocks`), confirming `gem` frames differ before and after a kick, and per-frame time at 200×50 (about 0.1 to 12 ms per style, against a 33 ms budget). All colors, speeds and intensities were tuned by guesswork; please run every style at least once.
- **Audio-visual sync has not been measured.** Sonic Pi schedules sound ahead of time, and `osc_send` is expected to go out at the same time as the sound. If the visuals turn out to be early or late relative to the sound, `vj.rb` will need a delay parameter.
- **`gems` shows only 2 to 3 gems in a small window.** Gem size is driven by the window height; for more density, tweak `2.3` (spacing) and `1.95` (size) in `setup`.
- **`gem_spin` highlights are on the bright side.** Specular reflection (`HALF` to the 28th power) stacked with the kick's white light pushes some facets close to pure white; adjust the coefficients in `face_color`.
- **`DIM` is very close to the background (perlin).** It is only a few shades away from `BASE`, so uncolored source code is nearly invisible on dim screens. To see the code faintly, change it back to `#201e2f` or `#26233a`.
- **Lines are sparse in flat regions (perlin).** This is inherent to contour lines (line width is already gradient-normalized, so they no longer smear into blobs).
- **The bottleneck is usually the terminal itself.** When each frame outputs a lot, drawing speed depends on the terminal.
- **The only events are `/kick`, `/snare`, `/hat`.** To have other sounds (bass, melody) trigger visuals, add an `osc_send` in the `.pi` file and a `when` in the style's `on_event`.

## Design history (perlin)

1. First version: colored Perlin noise particles moving along a flow field, displayed with the half-block character `▀`.
2. Switched to the Rosé Pine palette.
3. Switched to contour lines (fingerprint / tree-ring look), then added back particles flowing along the lines.
4. Performance work: unrolled noise, coarse-grid interpolation, color code dedup and caching, synchronized output.
5. Fixed "smearing into a blob": line width now converted to screen pixels via the gradient.
6. Added `DRIFT` so no region looks frozen.
7. Used this file's own source code as pixels, first coloring the text foreground, later the text background.
8. Added OSC receiving and ripples, then split into the `vj.rb` + `styles/` structure and added straight-line / block styles.
