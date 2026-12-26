# tactile-app

An agent skill for making iOS apps out of physical 3D things you handle: heavy, noisy, a pleasure to hold, and worth filming.

It is distilled from two apps, both drawn entirely in code with Metal, without model files or a game engine:

- **Lockbox**, a 3D safe that locks distracting apps away. One object is the whole app.
- **Reel**, a year of photos turned into toys (a zip, a bubble, a snow globe, a black hole) that ends in a foil ticket only your photos can make.

The skill teaches the method, the design language and the tuned numbers, with short snippets. It doesn't contain the source of either app.

## Install

```bash
npx skills add Ronuhz/tactile-app-skill
```

It works with Claude Code, Codex, Cursor and the other agents that [skills](https://github.com/vercel-labs/skills) supports. It asks which to install for.

| | |
|---|---|
| For every project | `npx skills add Ronuhz/tactile-app-skill -g` |
| For one agent | `npx skills add Ronuhz/tactile-app-skill -a claude-code` |
| Update later | `npx skills update` |
| By hand | Copy `skills/tactile-app` into your agent's skills folder, such as `~/.claude/skills/` |

## Use

Ask for something like:

> Make a tactile app: a wind-up kitchen timer for studying.

> Turn a year of running data into a run of toys that ends in a medal.

> Build a brass music box in Metal, without model files.

> The lid on my jar feels weightless. Fix it.

## What's inside

| File | About |
|---|---|
| [SKILL.md](skills/tactile-app/SKILL.md) | Choosing the form and the object, the loop, the build order, the rules |
| [models.md](skills/tactile-app/references/models.md) | 3D models in code: profiles, tickets, glass, cloth, part lists |
| [rendering.md](skills/tactile-app/references/rendering.md) | Light, metal, lacquer, foil, velvet, speed, pitfalls |
| [motion.md](skills/tactile-app/references/motion.md) | Doors, dials, cranks, zips, tears, throws, shakes, with numbers |
| [design-language.md](skills/tactile-app/references/design-language.md) | The two looks: colour, type, layout, words, store pictures |
| [toys-and-keepsake.md](skills/tactile-app/references/toys-and-keepsake.md) | A run of cards, transitions, dealing, a seeded keepsake |
| [sound-and-haptics.md](skills/tactile-app/references/sound-and-haptics.md) | Impacts, loops, music that follows the hand, haptic beats |
| [onboarding-rewards-pro.md](skills/tactile-app/references/onboarding-rewards-pro.md) | Teaching with the object, honest rewards, what to sell |
| [outside-the-app.md](skills/tactile-app/references/outside-the-app.md) | Widgets, Live Activities, sharing, app blocking, photos |
| [verify-and-release.md](skills/tactile-app/references/verify-and-release.md) | Looking at motion frame by frame, tests, release traps |

Written for SwiftUI, UIKit and Metal on recent iOS. The ideas carry over to other platforms.

## License

[MIT](LICENSE). It covers this skill and its snippets, not the Lockbox and Reel apps.
