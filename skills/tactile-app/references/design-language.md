# Design language

Contents: [Shared](#what-both-apps-share) · [Lockbox](#dialect-a-the-object-in-a-room) · [Reel](#dialect-b-toys-and-print) · [Colour](#colour) · [Type](#type) · [Layout](#layout) · [Glass](#liquid-glass) · [Words](#words) · [Store pictures](#store-pictures-and-icon)

## What both apps share

- A real thing, lit by a real-looking room, takes up most of the screen.
- One hue at a time, used deeply: background, light, text and buttons all lean to it.
- Big calm headline, one small line, a lot of empty space.
- Detail is in the material, not in the interface. No badges, borders, gradients for decoration or icons in coloured squares.
- Drama comes from light going down and coming back.
- Slightly funny, never cute.

Pick one dialect and stay in it.

## Dialect A: the object in a room

Lockbox. Calm, warm, expensive, like a product photograph.

- Seamless paper backdrop in the finish's colour, a pool of light behind the object, faint window bars across the wall by day.
- One object in the middle and lower half, on a floor with a soft shadow. Long lens.
- Saturated lacquer against raw metal, with a contrasting lining: a bottle-green safe is burnt orange inside.
- Day for choosing, near-dark for committed, warm light from inside for the payoff.
- Characterful serif headline in the wall's darkest shade, small system text under it.
- One row of glass capsules and round buttons at the bottom.

## Dialect B: toys and print

Reel. Loud, printed, collectable, like concert merchandise.

- On cards the picture or material fills the screen edge to edge. No frame, no margin.
- Expanded heavy sans, white, at the bottom over the picture: a huge fact and a small line. "18:00" / "631 photos".
- The ticket is flat saturated ink, a paler stub of another hue, a big foil disc, engraved hairlines, perforation, barcode.
- Things on cards may speak in their own type (a till in monospace, a museum label in Baskerville). The app itself keeps one voice.
- Dark interface. The gallery is a painted wall with lamps; the ticket's room is its own ink, very dark.
- Print details used as interface: perforated lines, notches, stamps, punches.

## Colour

**A finish is the theme.** Changing the object's colour changes room, buttons, sheets, widgets and system screens. One choice gives the whole app a look, and people feel they own it. Keep four colours for each finish and work out the rest:

| Name | Use |
|---|---|
| `wall` | Middle of the backdrop, in linear light. The shader derives the room from it |
| `strong` | Tint of prominent buttons with white text, chart bars |
| `dark` | Text by day |
| `glow` | Accents on dark |

Example, bottle green: wall (0.42, 0.60, 0.44), strong (0.05, 0.34, 0.27), dark (0.03, 0.13, 0.10), glow (0.48, 0.86, 0.66).

**Ink pairs for print.** A deep saturated panel with a pale partner that is *not* a tint of it. Petrol `14606F` with `DDF3F2` is quiet; moss `47631F` with pink `FADCE4` or cobalt `1F45C4` with apricot `FFE9C9` is better. The text on the pale part is the deep hue, darkened to a brightness of at most 0.48.

From the deep ink derive the surroundings in HSV: the room is the same hue at brightness 0.16 to 0.28, the table for a shared picture is 0.42 of the saturation at brightness 0.86.

**From the user's content.** In Reel wall paint, stitches and ink come from the photos. Clamp saturation and brightness into a range that looks good, and fall back to a fixed colour when the content is grey.

- Set the theme in one place, before any control is drawn, in code shared with the extensions.
- A new finish runs down the object like wet paint in 0.75 s, and the wall changes with it.
- Look at **every** colour on every screen. Dark finishes can disappear into the night room. Check contrast of white on `strong` and `dark` on the wall.

## Type

- **A:** a display serif with character for headlines, numbers and sheet titles. Lockbox uses Young Serif (SIL Open Font License: ship the licence file). Turn on lining figures if it has old-style ones, or a 1 can look like an I.
- **B:** the system font, `.heavy` or `.black` with `width: .expanded`. No file needed, and it covers many scripts.
- Everything else is the system font at normal width.
- A: headline 35 pt, line 17 pt medium, small line above 13 pt semibold. They scale with Dynamic Type up to 46, 26 and 19.
- B: size headlines by **fitting the width** (about 0.9 of the screen), with a maximum height. Don't refit a rolling number: set the size from its widest value and give digits fixed columns.
- Numbers that are part of the object use the object's own print, not a label.
- Titles pop in with a small overshoot, starting at 70 % of their size. The line follows 0.35 s later.

## Layout

- A: text at the top, object in the middle and lower half, controls in the bottom row, so the hand never covers the words. B: words at the bottom, over a soft shade, once the gesture is done.
- Bottom row: 20 pt from the sides, 10 pt between, at least 50 pt high, one baseline. When a mode opens, its back button and options are in that same row.
- The main button never moves between steps. Keep the space of a hidden secondary button.
- While the user is committed, hide every control.
- Hide the status bar and home indicator and defer the system gestures. Drags start at the edges.
- Show the least first. Reel's home has only Play until the first ticket is pulled; then the ticket hangs beside it.

## Liquid Glass

- Only for controls that float over the scene: capsules, round buttons, one container for a row of finishes.
- Buttons with words: prominent glass tinted `strong`, white text and symbols, by day and by night. Clear glass picks its own colour for symbols but not for words, so the two can disagree.
- One main button at a time. A way to put things off is plain text.
- Sheets are paper in the theme colour with cards of 42 % white and 22 pt corners. Don't put glass on glass.
- Sheets use a soft scroll edge, × when leaving saves nothing and ✓ when it's done.

## Words

- Short, dry and in the object's world: "Put them away", "Swing the door shut", "It's winding back".
- Say the consequence before the action: "Blocks 5 apps. Hold the middle to lock."
- A fact needs only the fact: "11 March" / "Your biggest day, with 125 photos".
- Jokes are about the data, never about the person, and only when true.
- Don't claim to know what you can't.
- For other languages give the whole sentence and its number to the string catalog. Never build one from pieces. Write jokes again for each language.
- In onboarding old words leave in 0.16 s and new ones rise 14 pt with a soft spring. In use, words change at once.

## Store pictures and icon

- One picture, one sentence with a verb, no more than six words: "Lock your apps in a safe", "Scratch off your best photo".
- Each picture has its own colour from the app's palette, and the headline is a dark or pale shade of that same hue.
- The design language carries on outside the phone: Reel's pictures are tickets, with a pale headline stub above a perforation.
- Show the object doing something. First picture: the whole idea. Last: variety ("Paint it your color").
- The icon is one part of the object, large, in two materials.
