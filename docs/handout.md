# 教學手冊

## Sonic PI

Sonic Pi 是一套由 Sam Aaron 開發開源的程式音樂創作與即時演奏環境（Live Coding Environment）。最初希望透過音樂讓學生學習程式設計，但後來也被用於電子音樂創作、現場演出及 Algorave。

不同於傳統使用 DAW（Digital Audio Workstation）編排音軌的方式，Sonic Pi 可以讓使用者透過撰寫程式碼來控制音樂。

如果你學過樂理或真的玩過一點音樂，就會發現音樂中到處都是數學與工程。

而Sonic Pi 最有趣的地方，就是讓我們可以用「程式語言／數學語言」去描述音樂的編排。

```ruby
use_bpm 120

live_loop :drums do
  sample :bd_haus
  sleep 1
end

live_loop :melody do
  use_synth :prophet
  play :E4
  sleep 0.5
  play :Gs4
  sleep 0.5
end
```

在音樂播放的過程中，演奏者可以直接修改程式碼，改變節奏、旋律與音色，而不需要停止音樂。這就是 Live Coding 的主要特色。

Sonic Pi 最初是英國劍橋大學 Computer Laboratory 與 Raspberry Pi Foundation 合作的研究計畫，目前提供免費的桌面版與網頁版。

## DSL 是什麼？

DSL（Domain-Specific Language）指專門針對某個領域而設計的程式語法。

相對於 GPL（General-Purpose LanguageL），DSL 通常**能更貼近該領域的抽象概念**，讓開發者不必處理太多底層實作細節。

DSL 又可以分為兩種：

- **External DSL**：具有獨立的語法與解析機制，例如 SQL。
- **Internal DSL**：建立在既有的程式語言之上，利用宿主語言（Host Language）的語法與特性來表達特定領域的概念。

Sonic Pi 就是 Internal DSL 的一個例子，而他的宿主語言就是 Ruby 💎！

舉個例子

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=2AADtAgCgnDpFRuCt4HJENF3WNJXGhuGC4IIW_NhTLZxIuMoZYbEKUJzRRtzi6yw3kdrRv-0j5jA-GelTVX7ktflTEU4aSTavvnCzuPnstGZgAMKHICtqFhcw_dR6NnAy7U0)

## 播放單音（play）

我們先來隨便發一個聲音

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=1Aw8XAwA)

## 播放音效（sample）

那如果我們要放的是鼓呢？

Sonic Pi 有 Sample 可以用，並且可以用 amp 來指定音量大小

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=1g7ZqDPWMAA)

## 重複（N.times）

如果要敲四下，可以這樣做：

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=1m-oNLHGY3zPvYe5gfsq8hHk580sgezJYpPOBSTus2WOoB7k1sgkA)

在 Sonic Pi 裡面，`sleep` 是用來控制兩次聲音觸發之間的時間間隔。

而且 Sonic Pi 的 `sleep` 單位是 Beat（拍），不是秒。

## 決定速度（use_bpm）

如果要快一點，可以指定 bpm

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=1A2VDC2Bj3htY8DC_Z97D3MH8lHkJ83Lml0D2ZLBI5wOTdljrx1APcnlkEwA)

## 循環（live_loop）

如果要一直持續下去，可以用 `live_loop`，`:kick` 是指這個 live_loop 的名稱。

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=1g2bDqd7Agof5PfMe5g7mp8xLmJczvwSyJ4NFOuGdX5N22I1chnpGsPJFAQA)

## 音量、截止音頻（amp, cutoff）

不知道大家有沒有聽到很高頻、刺耳的聲音？

在 sample 當中，我們可以用 `cutoff` 來指定截止頻率，把高頻的聲音切掉

![](assets/image.png)

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=1g2bDqd7Agof5PfMe5g7mp8xLmJczvwSyJ4NFOuGdX5N22I1c4H3koK4drJRRAAA)

## 律動！

有個這樣的概念，就可以來試試在 2、4 拍的拍手聲，增加律動！

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=1g2bDqd7Agof5PfMe5g7mp8xLmJczvwSyJ4NFOuGdX5N22I1c4H3koK4dopSZCrr6UQFqxjPmbuZeINkJpF8wNzJvgpkEnowHH_UKigpQwWAH21y6F2YWAA)

## 效果器（with_fx）

聽起來有點單調，拍手應該要是響亮的感覺對不對。

這時我們可以用 `with_fx` 幫拍手聲包一層效果器。我們這邊用的是 reverb。

Reverb 是一種音效處理技術，模擬聲音在空間中反射和衰減的效果，讓聲音聽起來更有空間感和深度。（room: 模擬的房間大小，mix: 原始聲音與效果聲音的混合比例）

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=2AAD9AgDwnAPvA7wDiKcD6ZOJNDEuMiDmA4sDjYnoA4EDsuC9FfyGmF1nYb7q-XPGz84i9M9tE2-uhQxhMzUnCYhRR4Gfl4S7x2nwZyIOQTi19xW7lMV39SbBwyHxsAknwWWuAQ)

## 暫停（stop）

如果要臨時暫停某個樂器，可以用 stop。重新開始註解掉就好了

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=2AAANAwD4nAPvA7wDiKcD6ZOJNDEuMiDmA4sDjYnoA4EDsmPgvRb8iZi9Z2E-7Pkzx8_OJfTPcxPfl-JRQpSqOc49DES448DPU8Dduxr8-YFDEJLa-9ou3-K1epPgdkgM2IST4A_X)

## 拍點對齊（live_loop :bar_clock）

等一下，有沒有發現各個樂器的拍子沒有完全對上？

這是因為我們雖然設定了相同的 BPM，但各個 `live_loop` 的啟動時間可能不同，因此節拍的起點不一定一致。

這時候，我們可以建立一個**主時鐘（Master Clock），並在所有的 live_loop 用**`sync`**這個參數指定用這個主時鐘對齊拍點**，讓所有樂器都依照同一個時間基準開始演奏。

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=2AAB1AwBEApxhcgPvA7wDiKcD6ZOJNDEuMiDmA4sDjYnoA4EDsmOVxuHgvRn8vJgdbmG-Bfrz08_OWPTPz574cicqwrhccY1lN8lYHsSewvbelW_QD2KCkOSr7RUrYW00PyfCBO9qctWpXeJ0hwt4yfYDDA)

## 更多的律動！有速度的律動 ＞>>>＞>>>＞>>>＞>>>

好現在讓我們加入更多律動感，來加一點腳踏鈸（hi-hat）

接下來，在每個小節會敲擊 16 次 Closed Hi-Hat（閉合踩鈸），形成有速度感的聽覺。

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=2AABNCQBEB5xhcgPvA7wDiKcD6ZOJNDEuMiDmA4sDjYnoA4EDsmOVxuHgvZUtluUDkAOIuAOpA-m44oogKGksIJWvA4-b5wOaA4Ss5IDpA58Ds4fog4yFA7a7sAOP4pAgMDMs4qcgKGktveW2lQO4nAOotwOm6ZOlj-OCS_ixHUKOWVg7hTYDpnYpVGDDASZHzQ7QxrEbZ5tMnQLHlOM3iPpk8jNs7RFrjoBwfLlfs_s_JtTVaR7g6erJs4dzyZqaP3LKBSWtH3ztlEnqTfi-vF_v6LFIFTfbyTJsSFyf0wH-bqIFYLBebbeFF0MHt9CkBfrP0880sWjUw574ZCcEITGucKxiUlleij2T7b2T2qB_xAQh52vyipWp2smPVZjg3ZhcPbVLsN_0BbxQf4E)

## 聲音的包絡（Envelope: attack, decay, sustain, release）

這邊剛好可以來解釋一下 **Envelope（包絡）**

Envelope 是用來描繪聲音隨「時間」變化的輪廓與特性曲線。

最經典的包絡線結構為 **ADSR** 四個參數：

- **Attack（起音）**：從按下按鍵到聲音達到最大音量（或最高峰值）所需的時間。
- **Decay（衰減）**：聲音從最大音量衰減到維持音量（Sustain）的時間。
- **Sustain（持續）**：只要按鍵持續按著，聲音所維持穩定狀態的音量大小。
- **Release（釋音）**：放開按鍵後，聲音從維持音量降到完全安靜（無聲）的時間。

![](assets/image%201.png)

## 編排的層次

現在就可以來試試開開關關，製造節奏層層遞進的感覺。

我示範一次。

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=2AAAtCQD0BpxhcgPvA7wDiKcD6ZOJxq4g5gOLA42J6AOBA7Jj4L2VLZblA5ADiLgDqYgDuOKKIChpLCCVrwOPm-cDmgOErOSA6QOfA7OH6IOMhQO2u7ADj-KQIDAzLOKnIChpLb3ltpUDuJwDqLcDpumTpY_jgkz4oR1SkFVYe9wNpnYpVmDDhUlRMwZocezFmU1S58Eh5dwGqSqZ_Axbe9iaIyAcH-6v2f8_CXV1igZ4unvy7FUuta7mEZyigKDl914xZZJ6E74v79c7eopUc7OdLMMUcq0QVtlzp_JfMgrW9hD0YoviFg4x0K9A_Qw6i17Zntj0I4p2OM_HHmPkYsfInn_33okO-pNElmPRe3e-ea_Y9haUrgyFCW6ryVCndnHofC7g3RUBBg)

## 和弦（chord）

接下來，我們要來寫「和弦」。

在音樂當中，一首歌的調性（Key）、和弦（Chord）、和弦進行（Chord Progression）決定了樂曲的感覺。

- 調性（Key）： 調性決定了音樂中的組成音符和和弦的範圍，會影響整首歌的情緒和氛圍。
- 和弦（Chord）：和弦是由三個或以上的音符同時發聲所形成的音樂結構，通常用來支撐旋律和創造和聲效果。
- 和弦進行（Chord Progression）：和弦進行是指一系列和弦的排列順序，會影響音樂的情感表達和旋律的流動。

大家不用擔心自己不會這些樂理，我做了一個小應用可以讓大家任君挑選

🔗 [chord_helper.html](assets/chord_helper.html)（互動小工具，請下載後用瀏覽器開啟）

## 合成器（use_synth）

好了，挑好了之後，我們來做 Bass 的部分。

這邊會用到 `use_synth`，這是用來做合成器音色的語法。

Synthesizer 合成器是一種電子樂器，可以產生各種不同的聲音，通常用於創作旋律、和弦和音效。

常見的合成器類型包括：

- Sine（正弦波）：聲音純淨、柔和
- Saw（鋸齒波）：聲音明亮、尖銳，有金屬感、反叛感
- Square（方波）：聲音厚重、有力，帶有電子感、未來風
- Tri（三角波）：聲音介於正弦波和方波之間，柔和且有點厚度

在 Sonic Pi 裡，`.tick` 是用來依序取得 List 中的元素，並讓索引每個循環後往前推進一格。

我們可以用剛剛挑好的根音來做一段 bass：

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=2AAAlCwAkCJxhcgPvA7wDiKcD6ZOJlcauIOYDiwONiegDgQOyY-C9lS3pA5blA5ADiLgDqQPpuOKKIChpLCCVrwOPm-cDmgOErOSA6QOfA7OH6IOMhQO2u7ADj-KQIDAzLOKnIChpLb3ltpUDuJwDqLcDpumTpY_j5AO9A45i4GYyXSngLCA04IJa-GGdUlSVUEOdNgMLX8Q6BmhqYi3j8vC8jzzcnrEKEdB6Im7sTb9t28L0wcVZ-uSO5iwfj1Cm0I2RhsANF5t8NVOAdgdonM_kda4YoFzfoNcgU79ma4807Aio4ZF7M7v9c0I7nuqAmS43ufZ8LlPf8kFOedBLC4PvknKfehMoYK6wd_RYpNrN9rGcGhKgD1WI-QMABETWdot-MURzC1050P-kfibfohF7T3wCioLw-K9s7DcpmU9lT-S9d4cH_WUiy4fSe1e_ua_YdguirvuGCW7VZLhTuzh0Ji7gLRUBBg)

聽起來有點像… 老人走路？我們讓節奏快一點，讓他每個小節有四個音

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=2AAAVCwAUCJxhcgPvA7wDiKcD6ZOJlcauIOYDiwONiegDgQOyY-C9lS3pA5blA5ADiLgDqQPpuOKKIChpLCCVrwOPm-cDmgOErOSA6QOfA7OH6IOMhQO2u7ADj-KQIDAzLOKnIChpLb3ltpUDuJwDqLcDpumTpY_j5AO9A45iZjJdKW4g4ILg4Fr4UZ1CkpVUBXVaMxIoLJAYBtzI0fLwlo88UpGxKOLPcg43nsNvw19YemA_u0E5o7nN4xFJFLpf0sMfwwNnQc0QoJEDNs5NcnWajVKO3iDqWqYbZ2sPZOwIqOmd-zn7_sWEEp7mAZwub9LvfS6xns4HOQUCkxYCvjZFPPUmOGCasHfkLFLtZvtYTg0JqI9R3PwpAMUra7tpvxi6uYUeHOj_Uj9TbtFIvifegfIhxPmVGNuYlJmfsmf33jvhQX-byPJb6b1T38ZXbCMFva6pwgS3YTL6qV1cfv4X8OaKBQI)

有點單調？我們調整一下

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=2AABtCwBUCJxhcgPvA7wDiKcD6ZOJlcauIOYDiwONiegDgQOyY-C9lS3pA5blA5ADiLgDqQPpuOKKIChpLCCVrwOPm-cDmgOErOSA6QOfA7OH6IOMhQO2u7ADj-KQIDAzLOKnIChpLb3ltpUDuJwDqLcDpumTpY_j5AO9A45iZjJdvYvgKzEy4YIg4IJc-OJiEmRKSgyDcmoZ9g1ctXrh_EGMYjUmKgNzy0M4PvLmp4xFBf8s13Djafw2vIVlB9az282ZzW0RjwhNofuTnnsZHnwW1LQAmp2qcQaTrJNgvHJ9g1D7TFOYrT08sSOgVffcm9nhXxO68dQOyHQXk2zvcxm1kkdyygdPWhD4lknWqTchAWOFvSN3kWQ329KyakixPlQR83cAFICs7cb6xZDNLTTkQH-Q-pl8i0blPfEBFAKh8F_ZWG9yMp_Knsd77zoe9MNElntK7x3_Nr5iOy3IuugbJrhNkzFO7WLTubmAt6kIMA)

## 定義（define）

現在我們已經有了節奏、Bass 和和弦，但好像還缺少一個讓人可以跟著哼唱的東西，對不對？接下來，我們要來寫「主旋律（Lead）」。

在 Sonic Pi 裡面，我們可以用 `define` 定義一個函式，這邊我們把旋律的編排獨立出來，方便等一下在演奏的過程中修改。

這邊有幾個音符的表示方式：

- `:c4`：第四個八度的 C 音（中央 Do）。
- `:c5`：比 `:c4` 高一個八度的 C 音。
- `:cs4`：C♯，升半音。
- `:r`：Rest（休止符），代表這個位置不發出聲音。

我們將每個小節分成 8 個位置，每個位置佔半拍，因此一個小節剛好是 4 拍。

▶ [在 Sonic Pi 網頁版開啟範例](https://sonic-pi.net/code.html#code=2AAidDwAUCpxhcgPvA7wDiKcD6ZOJlcauIOYDiwONiegDgQOyY-C9lS3pA5blA5ADiLgDqYjiiiAoaSwgla8Dj5vnA5oDhKzkgOkDnwOzh-iDjIUDtruwA4_ikCAwMyzipyAoaS295baVA7icA6i3A6bpk6WP4-QDvQOOYmYyXSngbuArMTLhgiBBLSCXA4u-56iOA5Jb4XIs4V0sZ3Jd4IIp4-Pj4-PjgIa40NYac1JiGIZaRhAGJSW1DPsGJKEXH5TGvOOkpKolHowVcReLCrHrg7kGTzxioTcAbjrnyeQVehBprpxft86ofd5j09IOkLjPKNjloOlhbR9NTFoIJNs1LvP3Vag1nB8Aw5bUQGRRxP6mIA-fn9EiKLg7qWw0azlwqNXtR7JegcQbUelosjykwkd-LBkL7f9ZIoQb_-G3MTxsCYmcBSIHNOc5HumIQneRzjJggMLpUOcJqEL4RktEWNBwWLl4g1prMrmerT2Y7AhI2T33bfb684RKPPUBN903qT2bS6if_MgpHrC0Bvj-VD71JmTAbGHvCFwktZvts1wb0vZiEaYZvxxQbZW1XTF-MeK5hegO9Hypn5Nv0eS9J4gD26AKf9mWyhRn0is7C--9GTzo5Ymsw0nvbfbxecUGUoq91cIED6PJk07touhBu4C3uXUC)
