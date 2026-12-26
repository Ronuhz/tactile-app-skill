# Rendering

Light, materials, speed and pitfalls. For shapes see [models.md](models.md).

Contents: [Passes](#order-of-drawing) · [Light](#light) · [Metal and lacquer](#metal-and-lacquer) · [Foil](#foil) · [Other materials](#other-materials) · [Pitfalls](#pitfalls) · [Speed](#speed)

## Order of drawing

For a solid object in a room:

1. Shadow map, 2048², from the key light. Leave out the floor, inside lining and glow.
2. Backdrop: a full-screen triangle, no depth writing.
3. Things: one pipeline, one `switch` on the material number. 4× multisampling, high-range colour (`rg11b10Float`).
4. Glow: additive, no depth writing.
5. Dust: small instanced quads. Each particle is a function of its number and the time, so nothing is stored.
6. Bright parts blurred at 1/4 and 1/16 size, then film curve, vignette and a little grain.

For cards that fill the screen: full-screen layers back to front, each a fragment function with a handful of `float4`s, sharing one mipmapped array of all the user's photos.

## Light

- **Key** from the upper left front (-0.52, 0.80, 0.95), strength 1.55, slightly warm.
- **The room is a function, not a picture.** Polished things reflect it, so it matters more than the lights:

```metal
#include <metal_stdlib>
using namespace metal;
/// What a polished thing sees in direction `r`. `tone` is the wall's colour, `rough` blurs the edges.
static float3 room(float3 r, float3 tone, float rough, float2 tilt) {
  r = normalize(r + float3(tilt * .9, 0));
  float s = .05 + rough * .85;
  float3 c = mix(tone * .2, tone * .5, smoothstep(-.5 - s, .5 + s, r.y));
  float above = smoothstep(.26 - s, .26 + s, r.y) * smoothstep(.8 + s, .8 - s, r.y) * smoothstep(.62 + s, .62 - s, abs(r.x));
  float left = smoothstep(-.5 + s, -.5 - s, r.x) * smoothstep(.72 + s, .72 - s, abs(r.y));
  float right = smoothstep(.62 - s, .62 + s, r.x) * smoothstep(.8 + s, .8 - s, abs(r.y));
  float3 light = float3(3.1, 2.9, 2.7) * above + float3(1.3, 1.5, 1.7) * left + float3(1.5, .9, .5) * right;
  return c + light / (1 + rough * 1.8);
}
```

- One long softbox above, a cool strip on one side, a warm one on the other. Tilt slides them over the metal, and that is half of what makes it look real.
- **Everything takes its colour from the wall:** sky, floor bounce and night. A new wall colour gives a room that fits.
- **Lamp inside** the object, warm (1, .62, .30). It is what the payoff looks like.
- **Night:** the wall falls to nearly nothing, the key to 0.42, the reflections to 0.40. The drop says "locked" before a word is read.
- **Shadows** are sharp at the foot of a thing and wide where they fall from high up. Look for what blocks the light first, then widen the blur by how far away it is.
- **Lamps over pictures:** a cone from above, a pool on the wall, and a shadow from how far the canvas stands off it.

## Metal and lacquer

- **Brushed and turned metal:** take 7 to 9 reflections spread *across* the grain and average them. On a lathed part the grain runs round. Add fine noise to colour and roughness.
- **Lacquer:** base colour, slight orange peel, a clear coat with its own sharp reflection, duller where hands have been, bare metal on worn corners.
- **Printed marks:** draw letters and symbols into one single-channel texture with mipmaps, and use it as ink, engraving or bumps.
- A dark line where two parts meet is cheap, and makes them look assembled.

## Foil

Foil is a grating: each point splits light along one direction, and that direction is what you draw with. Turn it round a disc and it looks like a CD. Give each shard its own and it looks like cracked ice.

```metal
#include <metal_stdlib>
using namespace metal;
static float3 hump(float3 x) { return max(0.0, 1 - x * x); }
/// The colours of six orders of light. `u` is how far the path differs along the grating.
static float3 grating(float u) {
  float3 c = 0; u = abs(u);
  for (int n = 1; n <= 6; n++) c += hump(3.6 * (2 * u / n - 1 - float3(.72, .47, .20))) * (n == 1 ? 1 : .72);
  return c;
}
/// `across` is the grating's direction in the world, `l` and `rim` point at two lights, `v` at the eye.
static float3 foil(float3 across, float3 l, float3 rim, float3 v) {
  return grating(dot(l + v, across) * 3.1) + .85 * grating(dot(rim + v, across) * 2.7);
}
```

- Two lights, so some part is always split into colour.
- Mix with the room's reflection, or it looks like a rainbow gradient: roughly `(grey * (.25 + env) + split * (.66 + .8 * env)) * art + gloss`. `env` is the brightness of the reflection, held between about 0.15 and 1.1. Take about half of both if the disc goes white: foil needs dark gaps between the colours.
- **Gold and copper:** take the brightness of the same split, in one colour, with about a tenth of the spectrum left in.
- **Oil:** slow swirling bands, `.5 + .5 * cos(6.28 * (phase + float3(0, .33, .67)))`.
- Pressed areas need lit walls: take the slope of the height layer and bend the normal.
- Paper beside the foil stays plain and matt. The contrast makes the foil.

## Other materials

- **Velvet:** darkest looked at straight on, glowing where it turns away: `pow(1 - n.z, 2.2)` in a lighter shade of the colour. Add slow noise for the pile, and darkness deep in the folds.
- **Canvas:** threads over and under each other, about 100 across the picture. Square to the viewer the photo keeps its own colours; shade only at the edges.
- **Pine:** stretched noise for the rings, which darken slowly and end sharply, fine fibres along them, a rare knot. Pencil catches on the raised fibres.
- **Glass and water:** see the snow globe in [models.md](models.md). A window reflected at the top left, a bright rim at the right, and a spot of light in its own shadow.
- **Gem:** no real refraction. Look up the room three times with slightly different bending, once for each colour.
- **Scratch-off:** a low-resolution mask painted by the finger with a ragged edge, a raised lip and shavings that fall. When enough is gone, clear the rest.
- **Felt or lining:** very rough, a little light at grazing angles, darker with depth.

## Pitfalls

**Fine grain shimmers.** Fade any pattern before it is finer than a pixel: multiply by `saturate(1.6 - fwidth(x) * k)`. True for brushing, weave, carving, fibres and teeth.

**A black ring pops in when the door closes.** Light drawn as an opaque ring turns black as it fades. Draw anything that is only light with additive blending. Reproduce it with the *slow* version of the movement.

**Light jumps when a state flips.** Light through a gap should depend on the measured gap, not on `isShut`, and reach its end value before the state changes.

**A hard bright patch flashes on the floor.** A sharp projection of the hole is right on paper and wrong in motion. Give it a wide falloff, and uncover it from the open side as the door swings.

**The payoff light arrives with everything else.** Keep the room dark until the seal has broken, so the light is seen getting out.

**White dots, or exploding bloom.** Clamp the specular (24 to 40) and the samples in the bright pass (8).

**Bands in a smooth wall.** Add a little noise, about 1/90 to 1/300, in the last pass.

**The first frame of a card hitches.** Compile pipelines and set type before it is shown, off the main thread. Spread heavy one-time work over the frames of the card before.

**Wrong colours in one place.** Decide once where colour is linear. Colour textures are `_srgb`. Masks, heights and angles are not.

## Speed

- About 8 ms for 120 fps. Print frame rate and GPU time every two seconds behind a debug switch, and measure on a phone. The simulator says nothing about speed.
- Draw at 2.5 pixels a point instead of 3. It is still sharp, with a third less to fill.
- **Ease off on slower phones:** if the smoothed GPU time is over the frame's budget for about 45 frames, step the scale down (2.5 → 2.2 → 1.9 → 1.6). Go down only, or it flickers between two.
- `discard` in a shader stops the GPU from skipping hidden pixels. Return zero in additive passes instead.
- Keep multisample targets `.memoryless`.
- Soft things (ink, fog, blur) can be worked out at a quarter size.
