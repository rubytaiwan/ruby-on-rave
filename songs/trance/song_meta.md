BPM = 138 (classic Uplifting Trance is usually 136–140)
Key: A Minor
Scale: A B C D E F G
Chord Progression: i - VI - III - VII (Am - F - C - G)
Form (reference): Intro 8 → Breakdown 8 → Build-up 8 → Climax 16 → Outro 8 (48 bars total)
Arrangement: Live coding. The performer toggles loops and tweaks parameters in real time (see 1_rhythm.pi for the controls)
VJ: `ruby vj.rb trance` (sunrise above a sea of clouds: kick = sun pulse, snare roll = build-up energy, first kick after the roll = drop burst, hat = star twinkle)

## Six Traits of Trance
| Element | Traits                                                     |
| ------- | ---------------------------------------------------------- |
| BPM     | Usually 125–150; classic Uplifting Trance is 136–140       |
| Rhythm  | Four-on-the-floor, kick on every beat                      |
| Bass    | Offbeat bass, rolling bass                                 |
| Chords  | Usually minor; focus on harmonic cycles and emotional tension |
| Synth   | Supersaw lead, arpeggio, pad, pluck                        |
| Drop    | After a long build-up, releases the main melody and full rhythm |

## Form Blueprint
| Section   | Bars  | Sounds                                                                    |
| --------- | ----- | ------------------------------------------------------------------------- |
| Intro     | 1–8   | Kick, Arp (filter slowly opening) → + Hi-hat, Clap (3) → + Bass (5)        |
| Breakdown | 9–16  | Drums disappear; Pad, Arp, verse melody (tr_verse) surface               |
| Build-up  | 17–24 | Riser + snare roll (4 → 8 → 16 → 32), trance gate filter opening step by step, last beat left silent |
| Climax    | 25–40 | Crash + Fireworks + everything in: Kick, Bass, Gate, Pad, Arp; stop tr_verse, start tr_lead |
| Outro     | 41–48 | Only Kick, Bass, Hi-hat, Arp (filter slowly closing), for DJ mixing        |

## Live Coding Guide
- Add or remove the `#` in front of a loop's `stop`, then press Run; it takes effect on the next bar.
- Loops: kick, hat, roll in 1_rhythm.pi; bass, gate, pad in 2_chord.pi; arp, arp_down, verse, lead (chorus) in 3_lead.pi. Run only one of verse / lead at a time.
- Main parameters: bass_style, bass_cutoff, gate_cutoff, gate_amp, pad_octave, pad_amp, arp_cutoff, arp_amp, arp_down_amp, verse_cutoff, verse_octave, verse_amp, lead_cutoff, lead_amp, roll_hits, TR_GAP.
- Reverb / Echo wrap the outside of the live_loop (so tails aren't cut every bar); after changing their parameters, Stop and then Run.

## Mix Layout
- Register: Bass A1–G2, Pad / Gate G3–F4, Arp A3–C5, Verse E4–F5, Chorus C5–C6, Arp Down C5–G6.
- The Arp and Gate sit right under the verse, so they run quieter (arp_amp 0.22, gate_amp 0.22) and the verse uses less reverb/echo than the chorus. If the verse still hides, set verse_octave 12.
- Arp Down shares the chorus register; keep arp_down_amp around 0.1 while tr_lead plays.
- The Pad stays in the Gate's octave (pad_octave 0) so the low end belongs to the Bass; pad_octave -12 thickens it but muddies the bass.
- Stereo: Arp alternates -0.5 / 0.5, Gate -0.3 / 0.3, Arp Down -0.7 / 0.7; Kick, Bass, Pad, melody stay centered.

## Trance Subgenres
| Subgenre           | BPM     | Traits                                                | Artists             |
| ------------------ | ------- | ----------------------------------------------------- | ------------------- |
| Uplifting Trance   | 136–142 | Big melodies, emotional breakdowns, bright supersaws  | Armin van Buuren    |
| Progressive Trance | 128–136 | Subtle layering and gradual change                    | Above & Beyond      |
| Psytrance          | 138–150 | Fast rolling bass, psychedelic effects, dense rhythm  | Astrix              |
| Tech Trance        | 138–145 | Hard techno drums + trance melodies                   | Maddix (some tracks) |
