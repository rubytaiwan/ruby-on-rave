BPM = 72 (Lofi Hip Hop usually sits at 60–90; 72 is slow and relaxed)
Key: C Major (starting from the relative minor Am: major-key warmth with a touch of late-night melancholy)
Scale: C D E F G A B
Chord Progression: vi9 - ii9 - V13 - Imaj9 (Am9 - Dm9 - G13 - Cmaj9)
Sound: Focus version: clean piano chords, sparse celesta melody (pretty_bell an octave up), clean fingerpicked guitar, round bass, very light drums (LPF + compressor), quiet vinyl hiss underneath
Form (reference): Intro 4 → Verse 8 → Melody 8 → Break 4 → Melody 2 8 → Outro 4 (36 bars total)
Arrangement: Live coding. The performer toggles loops and tweaks parameters in real time (see the guide below)
VJ: `ruby vj.rb christmas` (a living room on Christmas Eve: a German Shepherd and a black cat playing with a ball of yarn in front of the tree and presents)

## Six Traits of Lofi Hip Hop
| Element    | Traits                                                                     |
| ---------- | -------------------------------------------------------------------------- |
| BPM        | 60–90 (up to 70–100 for lighter tracks), 4/4                               |
| Rhythm     | Boom-bap drums + swing (offbeats deliberately late), soft hits, space between beats |
| Chords     | Jazz / neo-soul extended chords: maj7, m7, 9, 13; common ii–V–I, vi–ii–V–I |
| Timbre     | Rhodes, jazz piano, clean electric guitar, warm bass                       |
| Aging      | LPF to shave highs, bitcrusher, tape wobble for unstable pitch             |
| Ambience   | Vinyl crackle; reverb, delay and chorus for space and a sense of company  |

## Form Blueprint
| Section  | Bars  | Sounds                                                       |
| -------- | ----- | ------------------------------------------------------------ |
| Intro    | 1–4   | Vinyl, piano (piano_cutoff 85, muffled)                      |
| Verse    | 5–12  | Drums, bass, guitar come in; open piano_cutoff to 105        |
| Melody   | 13–20 | Celesta melody (lp_celesta) comes in                         |
| Break    | 21–24 | Drop kick and bass; only hat, piano, guitar remain           |
| Melody 2 | 25–32 | Everything returns; raise celesta_amp (e.g. 0.06 → 0.1)      |
| Outro    | 33–36 | Drop melody, drums, bass, guitar in turn, leaving vinyl and piano |

## Live Coding Guide
- Add or remove the `#` in front of a loop's `stop`, then press Run; it takes effect on the next bar.
- Loops: vinyl, kick, snare, hat in 1_rhythm.pi; piano, bass, guitar in 2_chord.pi; celesta (main melody) in 3_lead.pi.
- Main parameters: SWING (1_rhythm.pi, shared by drums and guitar), piano_cutoff, bass_cutoff, bass_amp, guitar_cutoff, celesta_amp.
- Swing: SWING = 0.04 beats makes every offbeat 16th late; 0 is straight, around 0.06 gets heavy.
- Stereo: guitar at pan -0.3, hats at 0.2, piano spread by stereo_width.
- Reverb wraps the outside of the live_loop (so tails aren't cut every cycle); after changing its parameters, Stop and then Run. For real-time tweaks, use the cutoffs inside the loops.

> Note: macOS caps a UDP packet at 9216 bytes, and the VS Code extension sends the whole file to Sonic Pi over UDP.
> A file larger than that does nothing at all when you press Run. Non-ASCII characters take 3 bytes each, so keep long notes here, not in the .pi files.
