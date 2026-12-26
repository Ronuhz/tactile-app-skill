# Verify and release

## Debug launch switches

Any state should be one launch away. Read them from `UserDefaults` (launch arguments end up there) and keep every one inside `#if DEBUG`:

| Switch | Does |
|---|---|
| `-reset YES` | Starts over |
| `-pro YES` | Pretends Pro is owned |
| `-tin 21` | A particular reward is waiting |
| `-some YES`, `-all YES` | Part or all of the collection |
| `-figures YES` | Fills the statistics |
| `-allowed YES -apps YES` | Shows screens behind a permission, with stand-ins |
| `-poster 1 -coat 3` | A clean picture for widgets |
| `-fps YES` | Frame rate and GPU time |
| `-fixture <folder>` | Runs on a folder of made-up content |
| `-deal zip,globe,sling`, `-plays 3` | Sets the cards, or acts as a later play |
| `-rare YES` | The one in a hundred |
| `-hands YES -stills <folder>` | Plays everything by itself and saves pictures |

Have a very short setting for testing the real thing (15 seconds on the dial) and make sure it earns nothing.

## Look at the motion

1. Record the screen while doing the movement **slowly**. Fast movements hide faults.
2. `scripts/frames.sh run.mp4 sheet.png 0 2 12` lays the frames out as one picture.
3. Look for: a flash or a dark frame, light that jumps, parts cutting through each other, shadows that come loose, text changing at the wrong moment.
4. When fixing a fault, reproduce it first with the exact case, then record the same case again.

Also look at:

- Every finish × every screen, at full resolution. For a seeded keepsake, a sheet of a hundred at once.
- Between two cards: the last frame of one against the first of the next.
- Smallest and largest phone, and the largest text size.
- Reduce Motion on, VoiceOver through one whole loop.
- Closing the app mid-gesture, mid-wait and just before the end, then opening it again.

An odd pixel may belong to the simulator. Check the Home Screen before hunting for it in the app.

## Tests worth having

- Odds add up to 1 for every length and streak, and none is negative.
- Streak rules: same day, next day, one missed with a spare, two missed.
- An old save and old settings still decode.
- A fixed seed still gives the same keepsake as in the last release.
- A thousand deals: every card comes up about as often as meant, and no play breaks a rule.
- The same movement at 60 and at 120 steps a second ends in the same place.
- Every sound is finite, not silent and not clipped.
- Buy, relaunch, refund.

**StoreKit test session on a fresh simulator:** right after the app is installed, StoreKit can still answer from Apple's real sandbox although the test has an `SKTestSession`. The product loads, `purchase()` opens a sign-in window, and the test hangs. Before buying, check that the product isn't the real one (its App Store ID is in `jsonRepresentation`), retry for a few seconds with a new shop object, and otherwise skip with a message. The second run passes.

## Release checklist

Each of these was a real trap or a real rejection risk.

- [ ] **No test switch works in Release.** A leftover launch argument that unlocks Pro is easy to miss. Search for every `UserDefaults` key and `ProcessInfo` argument.
- [ ] **Privacy file** (`PrivacyInfo.xcprivacy`) in the app and in each extension that needs it, with the reason for UserDefaults (`CA92.1`). Check it is inside the built package.
- [ ] **Encryption answer** in Info.plist: `ITSAppUsesNonExemptEncryption`, false if the app has no encryption of its own.
- [ ] **Purchase listener starts first.** Listen to `Transaction.updates` in its own task. If it waits for the price to load, a slow or offline store means approvals and refunds are missed.
- [ ] **Loading the price is tried again** when the purchase screen opens. "Can't reach the store" is worded for customers, not for developers.
- [ ] **Version and build number** the same in the app and every extension.
- [ ] **Signing of the exported package:** distribution certificate, `get-task-allow` false, needed entitlements on the app and each extension.
- [ ] **120 fps key** in Info.plist, and measured on a phone.
- [ ] **Font licence** included.
- [ ] **Licences** for recorded sounds noted, even CC0.
- [ ] **Store text is true:** it matches what is free, what the odds do and what is stored. Read the code against each claim.
- [ ] **Screenshots** come from the app, with captions that hold for every user.
- [ ] **On a real phone, by a person:** the actual function, haptics, speaker sound, widgets on a Home Screen, a sandbox purchase.

Report what was checked, how, and what wasn't. "Builds" and "works" are different claims.
