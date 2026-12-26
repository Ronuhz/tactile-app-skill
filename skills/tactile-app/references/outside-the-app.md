# Outside the app

## One shared status

The app writes a small `Codable` status (end date, streak, when the streak lapses, finish, counts). Widgets and extensions only read it.

- Extensions can't see the app's UserDefaults without an app group. Lockbox keeps the status in a **shared keychain group** instead. It is listed first in every target's entitlements, so it works with any signing profile.
- Save it with `AfterFirstUnlockThisDeviceOnly`: extensions run while the phone is locked.
- Keychain items outlive the app. Say so in the privacy text.
- Write only when something has changed, then reload the timelines once.
- Decode with defaults. The extension and the app may be different versions for a moment.

## Widgets

- Use the app's own render as the picture, one for each finish and state. A debug switch (`-poster 1 -coat 3`) shows the object cleanly framed, without words and with an empty window where the live time goes.
- Take the pictures again whenever the object or the themes change, and note that in the README.
- Put `Text(timerInterval:countsDown:)` over the object's own window, so the dial seems to run.
- Make entries only for the moments when something changes: now, when it opens, when the streak lapses. Policy `.never`, and the app reloads it.
- Accented and clear Home Screens recolour widgets. Mark pictures `.fullColor` and check them.
- Lock Screen: circular, rectangular and inline, each with one fact.

## Live Activity

- iOS doesn't redraw it at zero, so the words must be true before and after: "Opens at 14:30". Set `staleDate` to the end and use `isStale` for the finished look.
- It ends by itself after eight hours, though the timer goes on. The app must not depend on it.
- With the app closed, an extension that wakes at the end (such as a device activity monitor) can end it. That process may be gone as soon as its callback returns, so wait for the `end` call, with a time limit.
- Start one only for a minute or more, and end the old one before starting a new one.
- Limit the width of the compact countdown (46 pt, or 62 with hours), or it takes over the Dynamic Island.

## Sharing

- Share the **object**, not a screenshot: rendered again at 1080 × 1920, on a table in its own colour, with a real shadow and the app's full name small underneath.
- Also offer a short film. Make the render a pure function of time and light, draw each frame straight into the video's pixel buffers, and end where it starts, so it loops. Reel's is six seconds: the ticket turns over and back while the light wanders once round.
- Leave out anything private by default (names, places, faces the user didn't choose).
- Phone to phone (Network and Nearby Interaction): both people let go before anything is sent, both screens show the same mark so they know it is each other, what arrives is checked before use, and a dropped connection leaves both with what they had. Say exactly what is sent.

## If it reads photos

- Everything can stay on the phone. Say so, and mean it.
- Leave out screenshots, documents, saved images and near-duplicates. Metadata helps, but sending a photo strips it, so have a fallback when too few pass.
- Work with limited access, a tiny library, originals that are only in iCloud, and photos deleted while the app is open.
- Don't show a place or a claim you can't know from the data. Compute colours, streaks and gaps once, and let every card read the same facts.
- Never write to the library unasked. Keep derived files out of backups.

## If it blocks apps (Family Controls)

- The capability needs Apple's approval for distribution, for the app **and** every extension that uses it. Ask early.
- Tokens are private: the app can show an icon and a name through Apple's views, but can't read them. Don't design anything that needs to know which app it is.
- Use separate `ManagedSettingsStore`s for by hand and by plan, so letting go of one never lets go of the other.
- `DeviceActivity` won't watch less than 15 minutes. For a shorter lock put the start in the past (end minus 16 minutes). Plans have to be at least 15 minutes.
- The monitor extension opens it with the app closed. Check that the lock that ended is still the current one, because a newer one may have replaced it.
- `requireAutomaticDateAndTime`, or it can be opened by changing the clock.
- Put the system in step with the saved state on every launch.
- The screen in front of a blocked app gets the theme, the object's picture, when it opens, and a calm button: "Leave it".
- Apple's permission sheet can't be tapped by automation in the simulator. Keep a debug switch that only shows the screens behind it, and have a person test real blocking on a phone.
