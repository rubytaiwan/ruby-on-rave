BPM = 174
Key: D Minor
Scale: D E F G A Bb C
Chord Progression: i - VI - III - VII (Dm - Bb - F - C), 2 bars per chord
Rhythm: Two-Step Breakbeat
Form (reference): Intro 16 → Drop 16 → Breakdown 8 → Drop 2 16 → Outro 8 (64 bars total)
Arrangement: Live coding. The performer toggles loops and tweaks parameters in real time (see the guide below)
VJ: `ruby vj.rb dnb` (neon jungle: kick = glow rings around the mushrooms, snare = cyan flash through the canopy (ghosts = a small flicker), hat = fireflies blink)

## Form Blueprint
| Section   | Bars  | Sounds                                                                 |
| --------- | ----- | ---------------------------------------------------------------------- |
| Intro     | 1–16  | Pad (1) → + Hi-hat (5) → + Amen Break (9, very thin) → + Stab (13)      |
| Drop      | 17–32 | Impact + Kick, Snare, Reese Bass come in; Amen Break gets thicker       |
| Breakdown | 33–40 | Drums and Bass drop out; Pad, Stab, Lead                               |
| Drop 2    | 41–56 | Impact + every part + Lead, the strongest section of the song           |
| Outro     | 57–64 | Lead, Stab, Bass, Pad drop out one by one, leaving only drums           |

## Lead
- `[9] verse lead`: mid-low register with lots of space; fits the late Intro, Drop 1 and Breakdown.
- `[8] dsaw lead` (hook): high register, repeating riff; save it for Drop 2. Don't run it together with the verse lead.

## Live Coding Guide
- Run 1_rhythm.pi; it loads 2_chord.pi and 3_lead.pi.
- Add or remove the `#` in front of a loop's `stop`, then press Run; it takes effect on the next bar (2-bar parts wait for the next even bar).
- Loops: d_kick, d_snare, d_hat, d_break in 1_rhythm.pi; d_bass, d_pad, d_stab in 2_chord.pi; d_lead, d_verse in 3_lead.pi.
- Main parameters: snare_ghost, hat_open, break_hpf, break_fill, bass_cutoff, bass_duck, kick_beats, pad_amp, stab_amp, lead_up, lead_cutoff, lead_detune, lead_dirt, verse_up, verse_cutoff, verse_amp.
- Impact: in another buffer, type `sync :d_bar_clock` and `d_impact`, then press Run.
- Reverb / Echo / HPF wrap the outside of the live_loop (so tails aren't cut); after changing their parameters, Stop and then Run. Distortion stays inside, so bass and lead_dirt stay live.

## Mix Layout
- Register: Bass sub D2–Bb1 + Reese D3–D4, Pad C3–E5, Stab C4–Bb4, Verse G4–G5, Lead A4–C6.
- Sidechain: the Reese bass dips to 30% on each kick and slides back over 0.4 beats. kick_beats = [0, 2.5, 4, 6.5] matches the default two-step kick over 2 bars; if you switch to another kick pattern, update kick_beats or set bass_duck = false.
- Levels: chord parts share their amp across notes (pad_amp is the total per layer), so a 5-note chord is no louder than one note. The Stab shares the verse's lower notes, so keep stab_amp around 0.4 (or lower) while d_verse plays.
- Stereo: Stab alternates -0.25 / 0.25, hats -0.3 / 0.3; Kick, Snare, Bass, Pad, leads stay centered.
