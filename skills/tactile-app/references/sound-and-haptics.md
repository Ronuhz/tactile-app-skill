# Sound and haptics

Contents: [Which](#synthesised-recorded-or-only-felt) · [Impacts](#building-an-impact) · [Moving](#moving-things) · [Music](#music-that-follows-the-hand) · [Playing](#playing) · [Haptics](#haptics)

## Synthesised, recorded, or only felt

- **Synthesise** knocks, clicks, latches, whooshes and rustles. They can answer to strength, no two are the same, and nothing needs a licence.
- **Record** music and tuned notes. Real instruments (CC0 libraries such as VSCO 2 Community Edition) sound far better than anything synthesised. Paper tearing is also better recorded.
- **Only feel** small, frequent things: buttons, a block landing, a page. Lockbox first gave all of these a sound, and taking most of them away made it feel better made. Keep sound for the notch, the slam, the bolts and the reward.

Write synthesis without iOS code, so it can be compiled on a Mac and written to WAV files to listen to while tuning.

## Building an impact

Layer these:

1. **Air** or friction: filtered noise, before or at the contact.
2. **Body:** a short tone falling in pitch, for the weight. The safe's slam falls from 150 to 46 Hz.
3. **Ring:** 10 to 44 modes, out of tune with each other, each split in two.
4. **A second, weaker landing** 30 to 60 ms later. Real heavy things land twice.
5. **Rattle:** a few tiny strikes, each quieter.
6. Overtones for the phone's speaker, then a room.

```swift
import Foundation
/// Something solid, struck. High modes die first, and a soft contact never wakes them.
func strike(_ out: inout [Float], rate: Double = 48_000, from low: Double, to high: Double, modes: Int, ring: Double, dull: Double, contact: Double) {
  for k in 0..<modes {
    let u = (Double(k) + .random(in: 0..<0.9)) / Double(modes), f = low * pow(high / low, u)
    let life = ring * .random(in: 0.7...1.25) / (1 + pow(f / dull, 1.2))
    let loud = 1 / (1 + pow(f * contact, 2)) * pow(f / low, -0.25) / Double(modes).squareRoot()
    for i in 0..<min(out.count, Int(life * rate)) {
      let t = Double(i) / rate
      out[i] += Float(sin(2 * .pi * f * t) * exp(-6.9 * t / life) * loud)
    }
  }
}
```

| Value | Effect | Slam | Tick |
|---|---|---|---|
| `from`, `to` | Size: lower is bigger | 88–1500 Hz | 620–7600 Hz |
| `ring` | How long it rings | 0.55 s | 0.045 s |
| `dull` | Above this it dies quickly | 700 | 2600 |
| `contact` | Hardness: longer is softer | 1.1 ms | 0.14 ms |
| `modes` | Richness | 34 | 20 |

A mechanical click is two sounds: the spring lifting, and 7 to 9 ms later the tooth landing.

**Phone speakers have little below about 200 Hz.** Bend the low part with `tanh` so it gets overtones the speaker can play. The ear fills in the bottom. Without it a slam is a thin click on a phone and only good on headphones.

Soft materials: cloth, paper and foil are noise with the hiss filtered off two or three times and the rumble once. They swell in and never strike.

## Moving things

Loops (hinge, air, foil, gears) run all the time at volume 0. Each frame, speed sets volume and pitch. Use `v` for friction and `v²` for air, which is only heard when something is fast. Fold the end of a noise loop into its start with an equal-power fade, so there is no seam.

## Music that follows the hand

For a run of toys, each card has:

- a quiet **bed** that loops,
- a second layer, the **heat**, in time with the bed, that comes up with progress,
- a **hit** at the payoff, on its own, with everything else ducked,
- a **rest** to look at the result by.

Notes under a finger come from the key of the card, in a scale without wrong neighbours, so a run of them sounds good in any order. Leave real silence before the largest moment.

## Playing

- A pool of 20 players into a peak limiter. A volume change on a mixer takes about 25 ms, so put the volume of short clicks into the samples.
- 6 takes for ticks, 3 or 4 for impacts, never the same twice running. Pitch wanders by 2 %, volume by a few percent. Tuned notes don't wander.
- `setPreferredIOBufferDuration(0.005)`, so hand and ear agree.
- **Respect the silent switch.** `.ambient` for a tool that is used every day; other apps' music goes on too. `.playback` only when the user has pressed Play on something with a soundtrack, and back to `.ambient` afterwards.
- Make sounds on a background task at launch. Start the engine again after configuration changes, calls and headphones.
- Events closer than about 30 ms can't be told apart. Drop the extra ones.

## Haptics

Describe a feeling as a list of beats, and let sound and touch come from the same event:

```swift
/// Length 0 is a knock, otherwise a rumble that dies away. Sharp 0 is a thud, 1 a click.
struct Beat { var time = 0.0, length = 0.0, strength: Float, sharp: Float }
let slam = [
  Beat(strength: 1, sharp: 0.3), Beat(time: 0.012, strength: 0.9, sharp: 0.1),
  Beat(time: 0.012, length: 0.5, strength: 0.9, sharp: 0),
  Beat(time: 0.053, strength: 0.6, sharp: 0.3),  // the second landing, when it is heard too
  Beat(time: 0.095, strength: 0.35, sharp: 0.7), Beat(time: 0.162, strength: 0.2, sharp: 0.8),
]
```

Turn them into `CHHapticEvent`s: transient for knocks, continuous with `decayTime` for rumbles.

| Event | Beats |
|---|---|
| Notch | one knock, 0.62 strong, 0.8 sharp |
| Deep notch | one knock, 1.0, 0.45 |
| Button | one knock, 0.4, 0.6 |
| Picking something up | one knock, 0.5, 0.7 |
| Bolt home | knock, 0.45 sharp, and a 90 ms rumble |
| Tooth of a zip | knock, 0.42 rising to 0.77, 0.85 sharp |

- A continuous rumble follows whatever is in the hand. Update it each frame, stop the player at zero, and make a new one after an engine reset.
- Knocks less than 28 ms apart turn into a buzz. Let only a clearly harder one through.
- One haptic engine for the whole app. The system gives out only a few.

## Can't be checked here

The simulator has no haptics, and a Mac's speakers aren't a phone's. A test can check that every sound is finite, not silent and not clipped. How it feels needs a person with a phone, so say that.
