BPM = 150 (half-time feel: snare on beat 3)
Key: C Major
Scale: C D E F G A B
Hook (numbered notation, 1 = C): 3 1 5 1 2 5 X 2 3 2 5 1  →  E5 C5 G4 C5 D5 G5 (rest) D5 E5 D5 G4 C5
Chord Progression: I - V - vi - IV (Cadd9 - G11 - Am7 - Fadd9), 1 bar per chord
Style: Kawaii Future Bass (the earlier Nu-Disco version was replaced)
Form (reference): Intro 8 → Build 8 → Drop 16 → Break 8 → Drop 2 16 → Outro 8 (64 bars total)
VJ: `ruby vj.rb family_mart`. :fm_chime sends `/chime` each time the chime plays: the automatic door opens and a customer walks out
Arrangement: Live coding. Every loop syncs to :fm_clock and reads the shared bar counter (fm_bar), so a loop switched on mid-song lands on the right chord; Melody waits for the next even bar to start its 2-bar phrase, Verse starts from the bar it is switched on

## Parts
| Loop        | Content                                                                 |
| ----------- | ----------------------------------------------------------------------- |
| :fm_kick    | Half-time kick (steps 1, 7, 11), bd_haus + bd_tek                        |
| :fm_snare   | Snare + snap on beat 3, with reverb                                      |
| :fm_hat     | 8th hats, every other bar ends in a 16th trill                           |
| :fm_chord   | Supersaw + square chords; each beat swells in to fake sidechain pumping. `chord_chop = true` switches to chopped stabs; `chord_cutoff`, `chord_amp` |
| :fm_bass    | Sine sub + triangle, pumping with the chords                             |
| :fm_perc    | Cute elec_blip2 blips on the offbeats, pitched to the chord              |
| :fm_arp     | 16th pluck sparkle arp two octaves up                                    |
| :fm_chime   | The hook straight on a bell, like a shop door chime (off by default)     |
| :fm_verse   | Verse melody `1X1X6,(7,1)XX XXX34321` (2 bars, repeats); on piano; `verse_hold`, `verse_octave`, `verse_vel`, `verse_amp` |
| :fm_melody  | Square lead with a small pitch scoop + bell + sine layers; 8 bars of hook variations; `melody_octave`, `lead_cutoff`, `lead_amp` |

`fm_jianpu(str, hold)`: turns numbered notation into notes. 1–7 = degree (1 = C5), `,` = octave down, `'` = octave up, `X` = rest (or hold), `(ab)` = two 16ths in one 8th slot.

`fm_riser`: 8-beat noise sweep + snare roll (4 → 8 → 16 → 32). In another buffer, run `sync :fm_clock` then `fm_riser` two bars before a drop.

## Mix Layout
- Register: Bass F1–C2 + octave, Chords A3–G5, Melody G4–C6, Verse piano around C5, Arp C6–G7.
- The hook shares the chord register, so the chords run quieter: chord_amp 0.8 is the total across all 5 notes (supersaw 75%, square 25%), and lead_amp 0.9 is the total of the lead's 3 layers. Keep the lead louder than the chords.
- Reverb / Echo wrap the outside of the live_loop (so tails aren't cut); after changing their parameters, Stop and then Run.

## Form Blueprint
| Section | Bars  | Sounds                                                                |
| ------- | ----- | --------------------------------------------------------------------- |
| Intro   | 1–8   | Chime + Arp, Chords with chord_cutoff 80                              |
| Build   | 9–16  | + Hat, Perc, Verse; open chord_cutoff; fm_riser at bar 15 |
| Drop    | 17–32 | Everything in, melody_octave 0                                        |
| Break   | 33–40 | Drop Kick, Snare, Bass; Chime, Arp, Chords with chord_chop = true     |
| Drop 2  | 41–56 | Everything in, chord_chop = true for extra energy                     |
| Outro   | 57–64 | Drop Melody, drums, Bass in turn; end on a single chime               |
