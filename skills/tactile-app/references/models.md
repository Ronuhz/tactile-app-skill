# Models without model files

Contents: [Choosing](#choosing) · [Profiles](#outline-through-a-profile) · [Flat things](#flat-things-with-thickness) · [Per-pixel solids](#solids-worked-out-per-pixel) · [Cloth and paper](#cloth-and-paper) · [Part lists](#part-lists)

Made in code, a model is sharp at any size, weighs nothing, and every part can move, change colour or take its shape from data.

## Choosing

Ask what the camera will see. A thing that turns fully needs a mesh or slices. A thing seen from one side can be a quad with a good shader. Glass and liquid look wrong as meshes and right as rays.

Start with 5 to 8 parts at true proportions in grey. If the silhouette isn't recognisable in black, more detail won't save it.

## Outline through a profile

Nearly everything mechanical is an **outline** (circle, rounded box, gear, star) pushed through a **profile**, a list of `(distance from the outline, depth, corner radius)`. Circle outline: doors, dials, knobs, cups, bells. Rounded box: bolts, shelves, blocks. Gear: wheels, knurling.

The corner radius is the important part. Rounded edges catch the light, and that is most of what makes something look machined. On parts 0.1 to 1 in size use 0.004 to 0.03. Radius 0 only where nobody sees it.

```swift
import simd
typealias F2 = SIMD2<Float>
typealias F3 = SIMD3<Float>
struct Corner { var out: Float, z: Float, r: Float }
struct Ring { var at: F2, normal: F2 }  // (out, z)

/// Walk the section with the outside on the right. Each inner corner becomes a small arc.
func rounded(_ c: [Corner], steps: Int = 5) -> [Ring] {
  let p = c.map { F2($0.out, $0.z) }
  func way(_ i: Int) -> F2 { normalize(p[i + 1] - p[i]) }
  func right(_ d: F2) -> F2 { F2(d.y, -d.x) }
  var rings = [Ring(at: p[0], normal: right(way(0)))]
  for i in 1..<(p.count - 1) {
    let a = way(i - 1), b = way(i), r = c[i].r
    let half = acos(simd_clamp(dot(a, b), -1, 1)) / 2
    // How far before the corner the arc starts. A radius of 0 leaves a hard edge.
    let cut = r * tan(half), from = p[i] - a * cut, to = p[i] + b * cut
    let side: Float = a.x * b.y - a.y * b.x > 0 ? 1 : -1, middle = from - right(a) * r * side
    for s in 0...steps {
      let n = normalize(right(a) + (right(b) - right(a)) * Float(s) / Float(steps))
      rings.append(Ring(at: r > 0 ? middle + n * r * side : (s < steps ? from : to), normal: n))
    }
  }
  rings.append(Ring(at: p.last!, normal: right(way(p.count - 2))))
  return rings
}
```

Then for each ring and each outline point `(position, normal)` make a vertex at `position + normal * ring.at.x`, depth `ring.at.y`, with normal `(outline normal * ring.normal.x, ring.normal.y)`, and join neighbours with two triangles. Cap the ends with a fan. For a circle the outline position is zero and only the normal counts.

A simple knob is five corners: `(0,0) (.13,0) (.13,.05) (.05,.12) (0,.12)` with radii `0, .02, .02, .03, 0`.

Then:

- **Join** shapes that move together into one mesh.
- **Clearance:** a thing that swings through a hole must taper. Lockbox's door plug narrows from 0.87 to 0.74, or it would cut through the frame.
- **Gears:** radius `r + depth * tanh(2.2 * sin(angle * teeth))` gives flat-topped teeth. Mesh two by the ratio of their teeth.
- **Gems:** rings of radius and height, every face with its own flat normal.
- **Long flat sides** need extra points along them if the shader bends anything per vertex.
- Build what nobody sees in the first second on a background task.

## Flat things with thickness

A ticket, card or coin is a quad whose shape is a **signed distance** in the fragment shader: a rounded box, minus corner notches, minus a punched star, minus a row of perforations. Sharp at every size, and variants cost one `if`.

Thickness comes from drawing the quad 8 to 16 times, a hair apart, back to front for whichever side faces the camera. The first and last slice are printed. The ones between are only the edge, and an edge of split colour looks like laminated foil.

```metal
#include <metal_stdlib>
using namespace metal;
static float box(float2 p, float2 h, float r) {
  float2 d = abs(p) - h + r;
  return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - r;
}
/// Below zero is card. `h` is half its size, `line` the height of the perforation.
static float ticket(float2 p, float2 h, float line) {
  float d = box(p, h, .045);
  d = max(d, .038 - length(float2(abs(p.x) - h.x, p.y - line)));     // a bite at each end of the line
  float x = (fract(p.x * 26) - .5) / 26;
  d = max(d, .0062 - length(float2(x, p.y - line)));                 // the holes between them
  return d;
}
static float cover(float d) { return saturate(.5 - d / max(fwidth(d), 1e-5)); }  // one soft pixel at the edge
```

Print the face once into textures and keep them. Reel uses two for each side: **colour**, and a **plate** that says how each point is finished (foil or paper, how high it is pressed, which way its grating runs). The shader then does the light. Sample the grating's angle without filtering: angles wrap, and blending them draws wrong lines.

**Tearing:** draw the two halves separately, cut along one shared ragged line (three octaves of noise, about 0.006 of the width), with bare paper fibre showing beside it. They fit again because they share the line. Bend the loose half in the vertex shader from the front of the tear, with 48 columns.

## Solids worked out per pixel

One quad covering the thing. For each pixel make a ray and solve the shape: a sphere exactly, anything else by marching a distance.

- **Snow globe:** the ray enters the glass, bends into the water, travels to the far wall and leaves. What lies behind comes out upside down, and that is what sells it. Ink is a small 3D noise texture gathered along the ray into a low-resolution volume. The foot and the floating photos are ordinary meshes, placed where the water makes them appear to be.
- **Planet:** a sphere hit, then clouds from noise. Draw the weather once into a texture in strips while the screen before is up. No land, unless the app can say truthfully where something was.
- **Black hole:** follow each ray once, ahead of time, and keep it in a lookup table. The frame only reads the table.
- **Bubble or lens:** the normal from the distance to the middle, what is behind sampled at a bent position, slightly differently for red, green and blue.
- **Zip slider, puller:** a marched distance in a small area. Check a bounding box first; most of the zip is only teeth.

Write true depth from the fragment if meshes stand inside.

## Cloth and paper

**Curtain:** no cloth simulation. The free edge is nine springs from hem to rail: stiff where it is held, softer and less damped below, each pulled a little by its neighbours. Shading comes from a pleat function whose folds bunch up as the cloth gathers.

```metal
#include <metal_stdlib>
using namespace metal;
/// Height of the cloth. `k` counts pleats from the free edge, `y` goes up. Slope of it = the normal.
static float drape(float k, float y) {
  float w = k + .16 * sin(k * 2.1 + y * .55);                  // they wander on the way down
  float deep = .72 + .28 * fract(sin(floor(w) * 91.7) * 437.5);  // and no two are alike
  return deep * pow(.5 + .5 * cos((fract(w) - .5) * 6.2831853), .8);
}
```

**A turning page:** a strip rolled round a cylinder whose middle moves with the finger. Fast pages bow more.

**Canvas over a frame:** the photo carries on round the edges, the cloth folds over itself at the corners, and the back has bars with mitred joints, staples and pencil. People turn things over. Reward it.

## Part lists

Use these as patterns for how much is enough.

| Object | Parts |
|---|---|
| Safe | Body with a round hole, jamb, felt lining, shelf, 4 feet, tapered door plug, 8 bolts with guides and keepers, hinge arm, barrel and screws, dial band, ring, face with drum counters, grip, gear train on the inside of the door |
| Foil ticket | Face, back, foil disc, big year in foil, engraved pattern, perforation, stub with barcode made from real weekly totals, punch, serial number |
| Snow globe | Glass, water, ink, photos as flakes, mound of snow, lathed wooden foot, brass band, plate with the year |
| Ring binder | Two boards, spine, three rings, pages of clear film, pockets, leather grain with stitches |
| Trinkets (24 finds) | 2 to 6 profile parts each in 2 or 3 materials: bell, chess pawn, hourglass, die, crown, gem. Recognisable as a dark outline, because that is how the ones not found yet are shown |

Something behind the thing helps too: gears on the inside of a door, pine on the back of a canvas. It is a small cost, and people show it to each other.
