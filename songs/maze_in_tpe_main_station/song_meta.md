# Maze in TPE Main Station

BPM = 104 (1 beat = dotted quarter; the original score is 12/8 at dotted quarter = 78, sped up for a lighter feel)
Key: D Major
Source: 淡水信義線 (Tamsui-Xinyi Line) piano score by 雷光夏 + 板南線 (Bannan Line) score, melodies transcribed onto a triplet grid
Style: Bouncy shuffle pop (12/8 swing, triplet 8th = 1/3 beat)
Chord Progression (32-bar cycle):
- Tamsui theme (bars 1–16): Gmaj9 | G | D | Dmaj9 | Bm9 | G | A9 | A9 | ×2, bar 16 resolves to D
- Bannan pass 1 (bars 17–24): D | D | Gmaj9 | Em9 | A9 (walk A B C# E) | D | Bm9 | A9 (walk A E B C# → D)
- Bannan pass 2 (bars 25–32): D | D | Gmaj9 | Em9 | A9 (walk A B C# E) | Fmaj9 | Dm9 | A9 (walk A C# E F# → G)

## Bannan section (16 bars, same length as the Tamsui theme)
Taken from the Bannan Line score (A major, 5/4), moved to D major and fitted into 4-beat bars.
Both passes share bars 1–5; only the last three bars differ, like the Tamsui theme's two endings.
- Bar 1: the opening fanfare 1 5 1 2 5 1' (D A D E A D6)
- Bars 2–4: the 3 5 1 2 x motif (F# A D E + G / B / low B), first two notes bounced long-short
- Bar 5: the long held 5 (A4) over a walking bass, like the original bar 5
- Pass 1, bars 6–8: the score's climb (3 5 1 2 4 / 3 5 1 2 6 / 5 1' 3 4 5) kept in D, ending on A7 to lead into pass 2
- Pass 2, bars 6–7: the same climb up a minor 3rd in F major, like the score's A → C key change
- Pass 2, bar 8: turnaround back to D: Dm pivots to A7, melody falls A G E C# A into the theme's B4, bass walks up to G
VJ: `ruby vj.rb mrt`. :ts_melody sends `/station` every 4 bars and `/line` (0 = red Tamsui-Xinyi during the theme, 1 = blue Bannan during the Bannan section), so the train transfers at Taipei Main when the section changes
Arrangement: Live coding. Every loop syncs to :ts_clock; Stop and then Run before starting

## Parts
| Loop        | Content                                                          |
| ----------- | ---------------------------------------------------------------- |
| :ts_kick    | Kick on beats 1 and 3 plus a shuffle bounce before beat 4         |
| :ts_snare   | Snare + snap on 2 and 4                                           |
| :ts_hat     | Shuffle hats (triplets 1 and 3), open hat at the end of the bar   |
| :ts_keys    | Piano chord bounce on the shuffle offbeats; `keys_vel`            |
| :ts_pad     | Soft blade pad; `pad_cutoff`                                      |
| :ts_bass    | FM bass, root on the beat and octave on the shuffle note          |
| :ts_arp     | Triplet pluck arp two octaves up, above the melody                    |
| :ts_melody  | Main theme on tri + square + bell (Tamsui theme 16 bars, then Bannan section 16 bars); `melody_octave`, `lead_cutoff` |

## Form Blueprint
| Section | Bars  | Sounds                                   |
| ------- | ----- | ---------------------------------------- |
| Intro   | 1–8   | Keys + Arp + Pad                         |
| Verse   | 9–24  | + Melody, Bass, Hat                      |
| Chorus  | 25–40 | Everything in, melody_octave 1 on repeat |
| Outro   | 41–48 | Drop drums, then Bass; end on Keys + Pad |
