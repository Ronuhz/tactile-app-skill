# A run of toys, and the keepsake

The second form: 5 to 8 cards, each one physical thing to do, ending in an object made only from the user's own data. The example is Reel.

Contents: [Cards](#cards) · [One interface](#one-interface-for-every-toy) · [Transitions](#from-one-card-to-the-next) · [Dealing](#dealing-a-play) · [The keepsake](#the-keepsake) · [Collection](#the-collection) · [Home](#home)

## Cards

Three kinds, mixed:

- **Games** (2 or 3): one gesture, 5 to 15 seconds, no way to fail.
- **Cards that play by themselves** (1 or 2): a rest for the hand, cut to music.
- **Word cards** (up to 2): one cheeky line that is true, told by a thing: a departure board, a till receipt, a museum label.

Each game is a **fact, a gesture and a material** that belong together:

| Fact | Gesture | Thing |
|---|---|---|
| Biggest month | Press and hold until it bursts | Iridescent bubble |
| Best photo | Scratch | Foil |
| Busiest hour | Spin, then fall in | Earth with clouds |
| Longest streak, longest gap | Crank: it races, then jams until forced | Film viewer |
| A day with one photo | Shake | Instant photo developing |
| Colours of the year | Shake | Snow globe with ink |
| Busiest day | Turn the ring until it's sharp | Camera lens |
| The total | Pull back and let go | Slingshot into the machine that prints the ticket |

Rules:

- The number comes **after** the gesture, large, with one plain line under it. It is the payoff, not the caption.
- Leave the result up long enough to look at: 4 to 6 seconds. Nothing is skipped by tapping, because a finger is on the glass all the time.
- Only show a card if the data makes it interesting, and every line has to be true for this user.
- The first is always the opening (a zip) and the last always leads into the keepsake. Between them the order changes.
- No instructions. Help appears after about 30 seconds without progress: a drop of glass that shows the move, and two or three words.

## One interface for every toy

Give every toy the same small surface, so they can be made one at a time and dealt in any order.

```swift
import simd
/// The hand, in units where the screen is 2 wide, x right, y up from the middle.
struct Hand {
  var at: SIMD2<Float>?
  var drag = SIMD2<Float>.zero, speed = SIMD2<Float>.zero
  var began = false, lifted = false
  var shake = SIMD2<Float>.zero, down = SIMD2<Float>(0, -1), tilt = SIMD2<Float>.zero
}
@MainActor protocol Toy: AnyObject {
  var hand: Hand { get set }
  var calm: Bool { get set }       // Reduce Motion
  var name: String { get }         // for VoiceOver: "Press the bubble until it bursts"
  func step(_ dt: Float)
  func draw() -> [Layer]           // back to front
  func solve()                     // does it for you
  var gone: Bool { get }           // finished and off the screen
}
enum Layer { case sheet(String, [SIMD4<Float>]), words(String, y: Float, size: Float), mesh(String) }
```

One runner owns the finger, clock, camera shake and hints. It reads touches once a frame and also keeps a tap that began and ended between two frames.

Shared shake: each hit adds to `jolt`, capped at 1.2. It comes on over a frame or two and dies at 6.5 a second, and it outlives the card that caused it.

## From one card to the next

Cards don't fade. **Each one does something physical to the picture of the one before**: tears it, burns it, rolls paint over it, shreds it into strips, drops it, closes it up inside the globe, winds it into the black hole.

- As a card ends, draw its last frame into a texture. The next card gets it as a material.
- In its first frame the new card must look *exactly* like the old one, or there is a jump.
- Prepare the next card's textures and pipelines during the one before.
- With Reduce Motion, cross-fade over 0.4 s.

## Dealing a play

A repeat play should feel new without being random noise:

- Use a seeded generator: the content's seed mixed with the number of plays. Bugs can be reproduced, and closing early keeps the same deal.
- Don't repeat a game from the last play while there are others. Lean the *first* play towards what stands out in this user's data.
- Keep out pairs that end alike or tell the same fact.
- Never show the same photo twice in a play. Save the best one for the card that deserves it.
- Remember which written lines were used. One comes back only when all the other true ones have been heard.
- Test by dealing a thousand plays and counting how often each card comes up.

## The keepsake

The end is an object that could only be theirs.

**Everything about it is drawn from a seed made from their content**, so the same year always prints the same ticket. A few independent choices multiply into tens of thousands of designs: ink pair, foil, engraving, disc pattern, edge, punch.

```swift
/// SplitMix64. Don't use Swift's Hasher: it gives other numbers on every launch.
struct Dice {
  var state: UInt64
  mutating func roll(_ n: Int) -> Int {
    state &+= 0x9E37_79B9_7F4A_7C15
    var z = state
    z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
    z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
    return Int((z ^ (z >> 31)) % UInt64(n))
  }
}
struct Edition {
  let rare: Bool, ink: Int, foil: Int, edge: Int
  init(seed: UInt64) {
    var dice = Dice(state: seed)
    // Once released this order is fixed. New choices go last, or everyone's keepsake changes.
    rare = dice.roll(100) == 0
    ink = dice.roll(12); foil = dice.roll(5); edge = dice.roll(4)
  }
}
```

- Print real data into the ornament: the barcode is the weekly totals, the disc is the days.
- One in a hundred is special (black, with its own light). It costs nothing and is never sold.
- **The arrival is the best moment in the app.** A slot glows, the machine feeds it out far enough to grab, and it holds against the finger tooth by tooth. It comes free with a flash, a ring of light, foil flakes and a chord, spins, and settles facing you.
- Then it is theirs to hold: tilt for the foil, drag to spin, tap to turn over. It always comes to rest on one side.
- Give it one thing to do with someone else. Reel's stub tears off, is signed with a finger, and changes places with a friend's when two iPhones are held together.

## The collection

A real container (a binder with a pocket for each year) that flies out of its small button and goes back into it. Empty pockets are an invitation, and opening one makes what is missing. Dates can do small things: a stamp for opening it on New Year's Eve.

## Home

The home screen is a place, not a menu. Reel's is a gallery: photos hang under their own lamps, a velvet curtain opens on the next room, and Play zips it shut. Before there is any content the room is bare, with nails and pencil marks. A long import becomes a show: each picture is hung as it is found.
