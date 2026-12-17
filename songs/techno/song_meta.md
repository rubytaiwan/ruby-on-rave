BPM = 130
Key: F Minor
Scale: F G Ab Bb C Db Eb
Chord Progression: i - i - i - VII (Fm - Fm - Fm - Eb)
Form (reference): Intro 8 → Groove 16 → Breakdown 8 → Peak 16 → Outro 8 (56 bars total)
Arrangement: Live coding. The performer toggles loops and tweaks parameters in real time (see the guide below)
VJ: `ruby vj.rb techno` (concrete bunker tunnel: kick = tube wave + strobed lasers in a new pattern, clap = white strobe + laser burst, hat = laser flicker; `te_impact` = full strobe, ring down the tunnel, every laser at once)

## Form Blueprint
| Section   | Bars  | Sounds                                                              |
| --------- | ----- | ------------------------------------------------------------------- |
| Intro     | 1–8   | Kick (1) → + Hi-hat (3) → + Clap (5), Drone in the background        |
| Groove    | 9–24  | Full drums + Perc + Dub Stab; Acid Bass comes in at bar 17          |
| Breakdown | 25–32 | Kick and Rumble drop out; Drone, Stab, Acid (filter gradually opening), Lead surfaces in the second half, Perc fill on the last bar |
| Peak      | 33–48 | Impact + Kick and Rumble return; every part + fully open Acid                  |
| Outro     | 49–56 | Drums only: Clap (53) and Hi-hat (55) drop out, leaving just the Kick |

## Live Coding Guide
- Run 1_rhythm.pi; it loads 2_chord.pi and 3_lead.pi.
- Add or remove the `#` in front of a loop's `stop`, then press Run; it takes effect on the next bar.
- Loops: te_kick, te_rumble, te_clap, te_hat, te_perc in 1_rhythm.pi; te_acid, te_stab, te_drone in 2_chord.pi; te_lead in 3_lead.pi.
- Main parameters: rumble_amp, perc_hits, acid_cutoff, lead_cutoff, lead_amp.
- Impact: in another buffer, type `sync :te_bar_clock` and `te_impact`, then press Run.
- Reverb / Echo / LPF wrap the outside of the live_loop (so tails aren't cut every bar); after changing their parameters, Stop and then Run.

## Mix Layout
- Register: Acid F2–F3, Stab F3–Eb4, Lead G4–G5 plus a 5th and an octave on top (up to G6).
- Rumble: bd_klub runs through a big reverb and a 60 LPF that sit outside the loop, so the low tail rolls into the next kick. Turn te_rumble off for a tighter low end.
- Lead: three pulse voices (root, +7, +12). lead_amp sets the root; the 5th and octave run at 80% of it.
- Stereo: Lead 5th / octave at -0.35 / 0.35, Perc random within -0.5 / 0.5; Kick, Rumble, Clap, Acid, Stab, Lead root stay centered.
