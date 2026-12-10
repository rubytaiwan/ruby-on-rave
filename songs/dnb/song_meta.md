BPM = 174
Key: D Minor
Scale: D E F G A Bb C
Chord Progression: i - VI - III - VII (Dm - Bb - F - C), 2 bars per chord
Rhythm: Two-Step Breakbeat
Form (reference): Intro 16 → Drop 16 → Breakdown 8 → Drop 2 16 → Outro 8 (64 bars total)
Arrangement: Live coding. The performer toggles loops and tweaks parameters in real time (see 1_rhythm.pi for the controls)

## Form Blueprint
| Section   | Bars  | Sounds                                                                 |
| --------- | ----- | ---------------------------------------------------------------------- |
| Intro     | 1–16  | Pad (1) → + Hi-hat (5) → + Amen Break (9, very thin) → + Stab (13)      |
| Drop      | 17–32 | Impact + Kick, Snare, Reese Bass come in; Amen Break gets thicker       |
| Breakdown | 33–40 | Drums and Bass drop out; Pad, Stab, Lead                               |
| Drop 2    | 41–56 | Impact + every part + Lead, the strongest section of the song           |
| Outro     | 57–64 | Lead, Stab, Bass, Pad drop out one by one, leaving only drums           |

## Lead
- `[10] intro lead`: high bell playing only the verse's opening three-note motif, from Intro bar 5. Push `intro_cutoff` slowly from 70 to 110 to build, and turn it off before the verse.
- `[9] verse lead`: mid-low register with lots of space; fits the late Intro, Drop 1 and Breakdown.
- `[8] dsaw lead` (hook): high register, repeating riff; save it for Drop 2. Don't run it together with the verse lead.
