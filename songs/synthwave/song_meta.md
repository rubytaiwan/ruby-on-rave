BPM = 100 (Synthwave usually sits at 80–118; 100 is a mid-tempo, driving groove)
Key: A Minor
Scale: A B C D E F G
Chord Progression: i - VI - III - VII (Am7 - Fmaj7 - Cadd9 - G)
Sound: 80s analog synths: wide :dsaw pad (two layers panned L/R, ducked on every beat), :pulse arpeggio (dotted-8th echo), pulsing :saw bass, sax lead built from :fm + :saw (scoop + vibrato); gated-reverb snare + gated tom fills
Form (reference): Intro 8 → Verse 8 → Chorus 16 → Breakdown 8 → Final Chorus 16 → Outro 8 (64 bars total)
Arrangement: Live coding. The performer toggles loops and tweaks parameters in real time (see the guide below)
VJ: `ruby vj.rb synthwave` (sunset, neon grid, sports car: kick = grid dash, snare = brake lights, hat = stars)

## Traits of Synthwave
| Element  | Traits                                                                      |
| -------- | --------------------------------------------------------------------------- |
| BPM      | 80–118 (relaxed, immersive); punchier tracks 128–140                        |
| Drums    | Four-on-the-floor kick, gated-reverb snare (big tail suddenly cut), gated tom fills |
| Bass     | Root notes pulsing in 16ths, often jumping octaves, mimicking sidechain breathing |
| Chords   | Mostly minor; nostalgic, uplifting progressions like i–VI–III–VII           |
| Timbre   | Prophet-5, Juno, DX7-style analog synths: wide pads, square-wave arps; leads often sax |
| Space    | Dotted-8th delay + big reverb, like neon bleeding into the night            |

## Form Blueprint
| Section      | Bars  | Sounds                                                           |
| ------------ | ----- | ---------------------------------------------------------------- |
| Intro        | 1–8   | Pad (pad_cutoff 70) + Arp (arp_cutoff 80), filters slowly opening |
| Verse        | 9–16  | Kick, Hat, Bass come in; start sw_verse (verse_cutoff 100) |
| Chorus       | 17–32 | Gated Snare comes in; stop sw_verse, start sw_lead (sax_cutoff 95), open_hat = true |
| Breakdown    | 33–40 | Drop Kick, Bass, Snare; only Pad, Arp, sw_verse (verse_cutoff 90); trigger sw_fill manually on the last bar |
| Final Chorus | 41–56 | Everything returns; sw_lead with sax_cutoff 105 |
| Outro        | 57–64 | Drop Lead, Snare, Bass, Kick in turn, leaving Pad and Arp        |

## Live Coding Guide
- Add or remove the `#` in front of a loop's `stop`, then press Run; it takes effect on the next bar.
- Loops: kick, snare, hat in 1_rhythm.pi; pad, bass, arp in 2_chord.pi; verse and lead (chorus) in 3_lead.pi. Run only one of verse / lead at a time.
- Main parameters: pad_cutoff, pad_duck, pad_amp, bass_cutoff, arp_cutoff, arp_amp, arp_order, verse_cutoff, verse_octave, sax_cutoff, lead_octave, snare_gate, open_hat, fill_every_8.
- Manual tom fill: in another buffer, type `sync :sw_bar_clock` and `sw_fill`, then press Run.
- Reverb / Echo wrap the outside of the live_loop (so tails aren't cut every cycle); after changing their parameters, Stop and then Run.

## Mix Layout
- Register: Bass A1–A3, Pad G3–G4, Lead G4–C6 (lead_octave 0), Arp A4–A5. Keep the Lead above the Pad so the sax is not masked; lead_octave -12 drops it into the Pad.
- Sidechain: the Pad dips to 25% at each beat and slides back over 0.6 beats, leaving room for the kick. Set pad_duck = false for a flat pad.
- Stereo: Pad layers at pan -0.5 / 0.5, Arp alternates -0.4 / 0.4; Kick, Snare, Bass, Lead stay centered.
- Levels: the Arp (A4–A5) shares the verse register, so keep arp_amp around 0.3 while the sax plays; push it up only when the sax is out (Intro, Outro). The verse sax uses less reverb/echo than the chorus so it sounds closer.

## Lead Parts
- Verse (sw_verse loop): bars 1–4 stay around A4–E5, bars 5–8 lift to G5–A5 as a build; phrases start on the off-beat with rests, and bar 8 holds D5 as an open ending into the chorus.
- Chorus (sw_lead loop): longer notes, climbs to C6; the hook.
- Both are 8 bars and follow sw_bar % 8, so toggling them on a bar that is a multiple of 8 starts the phrase from the top.

## How the Gated Reverb Works
`sw_gated` sends the snare into a big room: 1 reverb wrapped in a `:level` FX.
After `snare_gate` beats, `control` pulls the level to 0 within 0.03 beats, so the tail gets "cut off".
This is how the explosive drum sound of 80s tracks like Phil Collins' "In the Air Tonight" was made.

> Note: macOS caps a UDP packet at 9216 bytes, and the VS Code extension sends the whole file to Sonic Pi over UDP.
> A file larger than that does nothing at all when you press Run. Non-ASCII characters take 3 bytes each, so keep long notes here, not in the .pi files.
