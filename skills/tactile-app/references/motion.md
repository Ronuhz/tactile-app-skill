# Motion

Units: radians, seconds, and world units where the object is about 2 wide. Start from these and change them for the new object's weight.

Contents: [Basics](#basics) · [Weight](#finding-the-weight) · [Door](#a-heavy-door-or-lid) · [Dial](#a-dial-with-notches) · [Commit](#hold-to-commit) · [Crank](#a-crank) · [Card](#a-card-in-the-hand) · [Zip](#a-zip-or-slider) · [Press](#press-until-it-bursts) · [Tear](#tearing) · [Throw](#carrying-and-throwing) · [Pull](#something-that-pulls-back) · [Shake](#shaking) · [Curtain](#a-curtain) · [Bolts](#parts-that-shoot-home) · [Camera](#camera) · [End](#the-end-of-a-timer) · [Rest](#rest)

## Basics

```swift
import Foundation
/// The same pace at any frame rate. `rate` 4 drifts, 9 is soft, 26 is quick, 48 snaps.
func follow(_ x: inout Float, _ goal: Float, _ rate: Float, _ dt: Float) { x += (goal - x) * (1 - exp(-dt * rate)) }

struct Spring {
  var at: Float = 0, speed: Float = 0
  mutating func step(to goal: Float, stiff: Float, drag: Float, _ dt: Float) {
    let n = max(1, Int((dt * 240).rounded(.up))), h = dt / Float(n)
    for _ in 0..<n { speed += ((goal - at) * stiff - speed * drag) * h; at += speed * h }
  }
}
```

Drag of `2 * sqrt(stiff)` stops without overshoot. Half of that wobbles nicely. Above a stiffness of about 2000 take smaller steps.

Smooth the finger's speed (`mix(speed, delta / dt, min(1, dt * 28))`), or the last touch sample decides every throw.

## Finding the weight

| Heavier | Lighter |
|---|---|
| Softer hand spring, more lag | Stiffer hand spring |
| Less drag when let go | Stops sooner |
| Small bounce (0.2 to 0.35) | Bigger bounce |
| Camera and other objects react | Only the thing itself moves |

## A heavy door or lid

```swift
/// One small step. 0 is shut. `pull` is where the hand wants it. Returns how hard it landed, 0.22...1.
func swing(_ angle: inout Float, _ speed: inout Float, pull: Float?, armed: Bool, _ h: Float) -> Float? {
  if let pull { speed += ((pull - angle) * 46 - speed * 9.5) * h } else {
    speed -= speed * 0.85 * h
    if armed, angle < 0.62 { speed -= 5.2 * (1 - angle / 0.9) * h }  // near the frame it falls shut by itself
  }
  speed = min(max(speed, -6.5), 6.5)
  angle += speed * h
  guard angle <= 0 else { return nil }
  let hard = min(max((-speed - 0.2) / 3.6, 0.22), 1)
  angle = 0; speed = 0
  return hard
}
```

- Falling shut by itself is what makes closing it satisfying. Switch it off (`armed`) after the door pops ajar at the end, or it shuts again. Switch it on past 1.0 rad.
- Fully open is 1.80 rad, bouncing back with 0.22 of its speed. A screen width of drag is 2.7 rad.
- The latch clicks at 0.10 rad, just before the landing. The small sound first makes the slam feel bigger.
- `hard` drives sound, haptics, shake, camera push, dust and hopping blocks.
- A tap gives one push (-2.4 to close, 2.9 to open), then its own weight does the rest.
- A locked door gives by a hair, rattles, and won't rattle again for 0.55 s.

## A dial with notches

- 24 notches a turn. Under the finger it hangs and then falls: with `r` from -1 to 1 across a notch, show it at `(r³ * 0.72 + r * 0.28) / 2`, followed at rate 48.
- Let go, it is drawn to the nearest notch by `-sin(2π * at) * 95`, drag 3.4. Below 7 notches/s the notch has it.
- Past the ends it gives at most 0.28 of a notch, with `tanh`.
- Ticks get quieter with speed and alternate between two pitches. Every full hour is a deeper notch.
- Steps grow with the value: 5 minutes up to an hour, 15 up to three hours, then 30.
- Ignore turning within 18 pt of the middle. A press there that moves more than 26 pt becomes a turn.

## Hold to commit

Charges in 0.85 s, drains in 0.2 s. The part sinks under the finger, ratchet clicks rise in pitch at every tenth, and the camera leans in with the square of the charge.

## A crank

**The handle stays under the finger**, both ways and however fast. An early Lockbox handle lagged to feel heavy, and it felt broken. Put the weight into the click, the rumble and the sound instead.

- Unwrap the angle about the hub and clamp it to what a hand can do, so cutting across the middle isn't half a turn.
- *Work as the price* (Lockbox's early exit): count only time spent turning at 0.6 turns/s or more, 60 s in all. Hurrying doesn't help. Holding still keeps your place. Letting go gives 1.2 s of grace, then it winds back, slowly and then quickly. Show progress on the object itself.
- *Scrubbing* (Reel's film viewer): whichever way it is turned first is forwards. It races where there is a lot and drags where there is nothing. At the longest gap it **jams**: the handle bends, strain builds for about a second, and it breaks free with a bang. Resistance is how data becomes touch.
- 12 teeth a turn, clicks at least 40 ms apart, or they run together.

## A card in the hand

It turns any way and always comes to rest on a face:

```swift
import Foundation
struct Spin {
  var yaw: Float = 0, speed: Float = 0, face: Float = 0, held = false
  mutating func drag(_ points: Float) { held = true; yaw += points * 0.0105 }
  mutating func letGo(_ pointsPerSecond: Float) {
    held = false
    speed = min(max(pointsPerSecond * 0.0105, -16), 16)
    face = ((yaw + speed * 0.32) / .pi).rounded() * .pi  // whichever side the spin carries it to
  }
  mutating func flip() { held = false; face += .pi; speed = min(18, speed + 5) }
  mutating func step(_ h: Float) {  // 240 a second
    guard !held else { return }
    speed += ((face - yaw) * 26 - speed * 5.6) * h
    yaw += speed * h
  }
}
```

- Pitch: 0.006 rad a point, harder the further it leans, at most 0.85. It springs back (60, drag 9).
- A finger that rests on it without moving is a brake (no pull, drag 16).
- Every tap is another half turn, however quickly they come.
- The finger that pulled a thing free no longer holds it. Otherwise it stops the spin it has just caused.

## A zip or slider

- A swipe the right way anywhere on the screen moves it, even if it missed the puller.
- It coasts when let go (decay 2.6/s) and gives only a quarter backwards.
- Past about 85 % it finishes by itself.
- The puller swings on its own spring (90, drag 5) towards real down.
- One tooth sound for each tooth passed, at least 30 ms apart, with a scale rising underneath.

## Press until it bursts

`press += dt * (0.42 + 0.75 * press)`: about 1.4 s, faster and faster. Let go and it leaks at 0.7/s, so quick jabs get there too. Letting go at 92 % counts. Rumble rises with the square of `press` and the jolt with its cube. The thing leans after the finger and wobbles (240, drag 5).

## Tearing

- Count **bridges** of paper between the holes, not pixels. Each one that gives has a sound and a knock.
- The first is the hardest. Below that it only strains, and the card leans towards the hand.
- It never heals under the finger. If the finger is far ahead, bridges go faster (40 + 25 for each one behind, a second).
- A flick, or the last few bridges, finishes it at once with one long sound in place of many.
- Free, the piece drops, swings and settles close by. The other half springs up.
- Show once that it comes off: a corner opens and closes again.

## Carrying and throwing

- Held: follow the finger at rate 26 to 40, lean by the speed, swing behind it (160, drag 15), 14 pt above the finger so it can be seen.
- Where it lands is decided by where it **would get to**: position + velocity × 0.10.
- The flight is a planned curve of about 0.4 s, not free physics, so it always arrives.
- Landing: a small hop, bounce 0.34, at most two.
- Under 10 pt and 0.35 s is a tap, and does the same as dragging. Touch radius 42 pt.

## Something that pulls back

A black hole, a magnet, a slingshot:

- Near it, the held thing is dragged out of the hand: the offset grows with `1 / r²`, up to a limit.
- Thrown things orbit with small steps (240 a second), a speed limit, and drag that grows close in and with time. Nothing gets away for good.
- The edge of the screen is a soft spring, never a wall.
- Each one swallowed makes it larger and louder, and sends one wave across the screen.

## Shaking

- Use `userAcceleration`, and add a finger going back and forth. Not everyone wants to shake a phone, or can.
- Ignore less than 0.22 g. Progress follows the **square root** of the strength, so gentle shaking gets there.
- Count changes of direction, at least 90 ms apart, for the rattle.

## A curtain

The rail follows the hand, solved exactly for the whole step so 60 and 120 fps agree. Nine points down the edge follow the rail: stiffness 620 where it is held, 62 at the hem. It hangs along real gravity and sways when the phone is thrown about. Let go early and it falls back. If nobody has pulled it yet, it comes out 15 % by itself and falls back, at most three times.

## Parts that shoot home

- Bolts: spring 2600, drag 62, with a trace of overshoot.
- One after the other, 85 ms apart when locking and 95 ms when opening. Then one deep sound when all are home.
- Pan each one to where it is on screen, and give each its own pitch, 0.94 to 1.07.

## Camera

- About a 21° lens, far away. Wide lenses make objects look like toys.
- One pose for each state. It follows the door's angle, so the hand is moving the camera. Rate 4.2 when shut, 7 when open.
- Impacts push the camera's own spring (210, drag 15). Shake decays at 5.5 to 6.5/s. Use two slow frequencies: noise in every frame looks like a fault.
- Tilt: 0.22 of yaw and 0.16 of pitch. The resting angle drifts to how the phone is held, so there is no wrong way to sit.

## The end of a timer

Bolts off one by one with a bell, a pause of 0.16 s, the seal lets go with a gulp of air, the door moves by a crack and warm light pours out. Then it waits. The user opens it. Count the last ten seconds in sound and touch, each a little stronger.

## Rest

Keep one `calm` test (no touch, no speed, no effects running) and lower the frame rate with it. Pause drawing in the background.
