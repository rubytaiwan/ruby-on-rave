BPM = 124 (Nu-Disco is usually 118–126)
Key: G Minor
Scale: G A Bb C D Eb F
Chord Progression: i - VII (Gm - F), currently used in the string fill; full progression to be decided in 2_chord.pi
Style: Nu-Disco (reference: Purple Disco Machine - Bad Company)
Form (reference): Intro 8 → Verse 16 → Breakdown 8 → Chorus 16 → Outro 8 (56 bars total)
Arrangement: Live coding. The performer toggles loops and tweaks parameters in real time. Every loop syncs to :bar_clock, so Stop and then Run before starting to line everything up

## Current Parts (1_rhythm.pi)
| Loop           | Content                                                                 |
| -------------- | ----------------------------------------------------------------------- |
| :bar_clock     | Sends a cue every bar (4 beats); every loop aligns to it                |
| :kick          | Four-on-the-floor, :bd_haus on every beat                               |
| :clap          | Beats 2 and 4, :perc_snap + :drum_snare_soft layered, with a little reverb |
| :open_hat      | Offbeat open hi-hat (ts–tss–ts–tss)                                     |
| :lead          | 2-bar main melody on :dsaw, each note written as [note, beats]          |
| :string_fill   | String fill once every 4 bars (see below)                               |

## String Fill (:string_fill, 16 beats per cycle)
| Position                         | Content                                                    |
| -------------------------------- | ---------------------------------------------------------- |
| Bar 1, beat 1                    | Gm hit (chord + root an octave down) + top note G5 falling to G4 (fall) |
| Bar 4, beats 1.5 – 3.5           | 16th-note rising scale Bb3 → Bb4 (octave unison, string run) |
| Bar 4, beat 3.5                  | F hit                                                      |
| Bar 4, 2nd 16th of beat 4        | F hit (0.75 beats after the previous one, syncopated)      |
| Next section, beat 1             | Back to the Gm hit + fall                                  |
All three hits are 0.75 beats apart (F → F → Gm); the syncopation pushes everyone into the next section.
To hear it every bar while testing: change sleep 12.2 to sleep 0.2 (0.3 + 0.2 + 2 + 0.75 + 0.75 = 4 beats).

## Form Blueprint
| Section   | Bars  | Sounds                                                                 |
| --------- | ----- | ---------------------------------------------------------------------- |
| Intro     | 1–8   | Kick, Open Hat; Clap comes in at bar 5                                 |
| Verse     | 9–24  | Full drums + Lead; string fill every 4 bars                            |
| Breakdown | 25–32 | Kick drops out; only Hi-hat and Lead (cutoff lowered); a string fill on the last bar brings it back |
| Chorus    | 33–48 | Everything in; string fill + Lead fully open                           |
| Outro     | 49–56 | Lead and strings drop out in turn, leaving only drums for DJ mixing    |

## Nu-Disco vs. Classic Disco
| Element    | Classic Disco (1970s)                   | Nu-Disco (2000s on)                                  |
| ---------- | --------------------------------------- | ---------------------------------------------------- |
| Instruments| Live band + string section, horns       | Synths imitating strings and horns, frequent sampling |
| Rhythm     | Live drums, four-on-the-floor           | Drum machines, four-on-the-floor, heavier and cleaner kick |
| Sound      | Warm, wide studio reverb                | Filter sweeps, sidechain, heavier compression        |
| Strings    | String-section runs, falls, stabs       | Synths recreate the same runs, falls, stabs, often as fills |
| Artists    | Chic, Bee Gees                          | Purple Disco Machine, Dimitri From Paris             |
