---
name: tactile-app
description: Design and build iOS apps made of physical 3D things you handle, with real weight, procedural Metal models and materials (lacquer, metal, foil, glass, cloth, paper), synthesised sound, haptics and a payoff worth filming. Covers two proven forms, one object that is the whole app (Lockbox, a 3D safe that locks distracting apps away) and a run of hands-on toys that ends in a keepsake (Reel, a year of photos that becomes a foil ticket). Use when the user wants a tactile, skeuomorphic, 3D, toy-like, "wrapped" or "feels great and films well" app, wants something like Lockbox or Reel, needs procedural 3D models in Metal without model files, or wants better feel, physics, materials, sound, haptics or onboarding in such an app.
---

# Tactile app

The interface is a thing, not a picture of a thing. The user does the job by handling it, and every part has weight, sound and a purpose.

The numbers in this skill come from two finished apps. Use them as a tuned starting point, then change them for the new object. Snippets show a technique; write the app's own code around them. Don't copy the two apps: take the method and find another object.

## 1. Pick the form

| | One object | A run of toys |
|---|---|---|
| Example | **Lockbox**: a safe for distracting apps | **Reel**: a year of photos, played with, ending in a ticket |
| Fits | Something done often: focus, timers, saving, habits | Something looked back on: a year, a trip, a season, a report |
| Home screen | The object itself | A place where the material lives (a gallery wall) |
| Loop | prepare → commit → wait → payoff | open → 5 to 8 cards → keepsake → collection |
| Reason to return | It is useful, and leaves a find each time | Every play is dealt differently, and there is a binder to fill |
| Look | One lit object in a coloured room, serif headlines | A new material on each card, heavy wide headlines |

If in doubt, choose one object. It is a third of the work. For the second form also read [references/toys-and-keepsake.md](references/toys-and-keepsake.md).

## 2. Choose the object

Write these down before any code. If one has no good answer, choose another object.

- **The job in one verb.** Lockbox: put away. Reel: unwrap.
- **An object that already does that job**, so nobody needs it explained. A safe holds things shut. A progress ring doesn't.
- **What each part does.** Every control is a part. Every visible part works, or is there because the object needs it.
- **The one moment people will film.** Lockbox: the door falls shut and eight bolts shoot home. Reel: the ticket tears free of its slot. Spend a third of the effort there.
- **What the hand does**, in one gesture per part: turn, pull, press, throw, tear, scratch, shake. Two parts shouldn't want the same one.

| Part of the safe | What it is in the app |
|---|---|
| Coloured blocks | The things to block, dragged or thrown in |
| Door | Moves from choosing to setting |
| Dial with a counter | The timer |
| Holding the middle | Confirm |
| Bolts, dark room | Locked, and nothing else to press |
| Crank | The way out, slow on purpose |
| Tin on the shelf | The reward |
| Paint | The theme |

Data becomes material, not a chart. In Reel the biggest month is a bubble pressed until it bursts, the longest gap jams a crank, the colours of the year are ink in a snow globe, and the busiest hour is a turn of the Earth. Ask what the number would *feel* like.

Don't put a standard screen beside the object that does the same job. Lists, statistics and purchases go in sheets.

## 3. Shape the loop

- Prepare is playful and can't go wrong. Commit takes a deliberate gesture (Lockbox: hold for 0.85 s while it winds up).
- While waiting there is almost nothing to do. That is the benefit, so don't fill it.
- The payoff is physical, and the **user** sets it off: light gets out and the door pops ajar, but they open it. The machine offers the ticket, but they pull it.
- Two lines of text carry the state: a headline of a few words, and one sentence saying what to do or what it means. Write them for every state before drawing.

## 4. Build in this order

1. **Grey object, right weight.** Physics, drag and camera with plain materials. Don't go on until handling it is fun with the sound off.
2. **Sound and haptics** on every event, sent from the same function as the event.
3. **Shapes, materials, light.**
4. **The real function.** Until it works, say so in the app and to the user.
5. **Theme, onboarding, rewards, statistics.**
6. **Widgets, sharing, purchase.**
7. **Accessibility, Reduce Motion, release checks.** Keep them working from step 1; this is the final pass.

## 5. Structure

UIKit or SwiftUI around one Metal view, SwiftUI for sheets and widgets. No game engine, no model files.

| Piece | Job | Rule |
|---|---|---|
| The object | State, physics, events, saving | Never draws. All tuning numbers are here |
| Stage | Metal, camera, screen ↔ world | Reads the object, never changes it |
| Room or screen | Touches, words, buttons, VoiceOver | Turns a touch into "door is at 1.2 rad" |
| Sound, feel | Play voices and beats | Know nothing about the object |
| Shapes, shaders | Geometry and materials | |
| Shared | Theme and status | Compiled into every extension |

Each frame: step the object with `dt`, aim the camera, draw. Cap `dt` at 1/24 s. Ask for 120 fps while anything moves, and let it drop at rest. iPhone Pro needs `CADisableMinimumFrameDurationOnPhone` in Info.plist, or it stays at 60.

Save the end of a timer as a **date**, so it runs out with the app closed. Decode old saves field by field with defaults: an update must never lose what someone has kept.

## 6. Rules for feel

- The hand pulls through a spring. A heavy thing always comes along a little late, but a thing you *grip* stays under the finger.
- Everything keeps its speed when let go, and settles by itself.
- Frame-rate independent: `1 - exp(-dt * rate)` for easing, small steps for springs.
- One number, how hard it landed, scales sound, haptics, shake, dust and how far loose things hop.
- Edges give a little. Nothing just stops.
- A tap does what a drag does, because people try tapping first. A gesture that misses the handle but clearly means it counts too.
- Close enough is done: finish the last few percent for them.
- Big events happen in sequence: strain, release, movement, settling. Not all in one frame.
- If a gesture is interrupted, let go cleanly.

Doors, dials, zips, tears, throws, shakes, cards and cameras, with numbers: [references/motion.md](references/motion.md)

## 7. Models and materials

Everything is made in code. Pick the cheapest method that holds up from the angles it is seen at:

| Thing | Method |
|---|---|
| Machined parts, furniture, trinkets | Outline pushed through a rounded profile → mesh |
| Tickets, cards, coins, labels | A signed-distance outline on a stack of flat slices |
| Glass, liquid, a planet, a black hole | One quad, with the ray worked out per pixel |
| Cloth, paper, film | A height function for shading, a few springs for the edge |
| Canvas, binder, frames | A small mesh with a material number on every vertex |

How to build each, with part lists: [references/models.md](references/models.md). Light, metal, lacquer, foil, velvet, wood, glass, speed and pitfalls: [references/rendering.md](references/rendering.md)

## 8. Design language

- **One colour runs everything.** The finish of the object, or the colour of the ticket, sets room, buttons, sheets and widgets.
- **One headline face with character**, the system font for the rest.
- **Few words, dry and true**, in the object's world.
- **Dark for tension, light for the payoff.**
- Glass is only for controls that float over the scene.

Both dialects with colours, type, layout, words and store pictures: [references/design-language.md](references/design-language.md)

## 9. Sound and haptics

One event makes sound and touch with the same strength. Synthesise impacts, and record instruments for music. Small things are often better only felt. [references/sound-and-haptics.md](references/sound-and-haptics.md)

## 10. Onboarding, rewards and money

- Onboarding is done **with the object**. The first screen is the closed object and one button.
- Rewards come from doing the thing. Say how likely they are. Streaks forgive a missed day.
- **Never sell** random rewards, better odds, streak repair or a way round the user's own commitment.
- Sell more function or more of the collection, paid once if there is no running cost. The core stays free.

If the user asks for something "addictive", aim for a satisfying object, visible progress and curiosity. Say plainly which tricks you left out and why. [references/onboarding-rewards-pro.md](references/onboarding-rewards-pro.md)

Widgets, Live Activities, sharing, app blocking and photo access: [references/outside-the-app.md](references/outside-the-app.md)

## 11. Accessibility

Build these with each feature:

- **VoiceOver:** a custom-drawn view is empty to it. Give every part an element with a label, a live value and an action. A dial is `.adjustable`. For a toy, one element whose double tap does it for you is enough.
- **A gesture that costs effort** needs an equal alternative.
- **Reduce Motion:** no tilt, shake, camera travel, dust or bobbing. Cross-fade between places instead. The object still follows the hand.
- **Text** scales up to a set maximum. Nothing important is told by colour, sound or haptics alone.

## 12. Check it

Never say something feels or looks right without looking. Record the movement, lay out the frames with [scripts/frames.sh](scripts/frames.sh) (needs `ffmpeg`), and look at them. Debug launch switches should put any state one launch away. Then go through the release list. [references/verify-and-release.md](references/verify-and-release.md)

Tell the user plainly what only a person with a phone can judge: haptics, sound through the speaker, frame rate, and anything behind a system permission.
