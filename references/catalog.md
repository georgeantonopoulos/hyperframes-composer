# Registry catalog

The HyperFrames registry (default: `https://raw.githubusercontent.com/heygen-com/hyperframes/main/registry`) splits into **examples** (full templates) and **blocks** (components).

Use `init --example <name>` for examples, `add <name>` for blocks. The CLI will redirect if the wrong form is used.

## Examples (scaffold with `init --example <name>`)

Each produces a complete project with its own `index.html`, sub-compositions, and assets.

### Design systems / typography

| Name | Character |
|---|---|
| `kinetic-type` | Multi-sub-composition typographic showcase driving motion with GSAP. Good starting point for text-heavy narrative videos. |
| `swiss-grid` | Editorial grid with A-roll video + overlays (intro/graphics/captions sub-comps). Structured modular layout. |
| `vignelli` | Clean grid layout inspired by Massimo Vignelli. |
| `warm-grain` | Warm-toned typography with analog grain and texture. |

### Explainer / data

| Name | Character |
|---|---|
| `product-promo` | 3-scene canvas-driven promo (logo intro, 3 product scenes, logo outro). |
| `nyt-graph` | NYT-style data visualization aesthetic. |
| `data-chart` | Animated chart template. |
| `decision-tree` | Branching decision-tree diagram. |
| `flowchart` | Classic flowchart with animated node reveals. |
| `logo-outro` | Standalone logo outro sequence. |

### Platform mockups

| Name | Character |
|---|---|
| `instagram-follow` | Instagram "follow" prompt UI. |
| `tiktok-follow` | TikTok follow UI. |
| `spotify-card` | Spotify "now playing" card. |
| `x-post` | X/Twitter post mock-up. |
| `reddit-post` | Reddit thread mock-up. |
| `yt-lower-third` | YouTube-style lower third. |
| `macos-notification` | macOS notification toast. |
| `app-showcase` | Mobile app showcase layout. |
| `ui-3d-reveal` | 3D UI reveal animation. |
| `play-mode` | "Now playing" overlay pattern. |

## Blocks (drop in with `add <name>`)

Each writes to `compositions/<name>.html` (or `compositions/components/<name>.html` for components) and copies an include snippet to the clipboard.

### Shader transitions (WebGL fragment-shader based)

| Name | Effect |
|---|---|
| `domain-warp-dissolve` | Organic domain-warp dissolve. |
| `ridged-burn` | Edge-burn through ridged noise. |
| `whip-pan` | High-velocity pan transition. |
| `sdf-iris` | Signed-distance-field iris wipe. |
| `ripple-waves` | Concentric wave ripples. |
| `gravitational-lens` | Lensing distortion. |
| `cinematic-zoom` | Per-channel radial zoom blur (chromatic). |
| `chromatic-radial-split` | Radial RGB channel split. |
| `glitch` | Digital glitch slice. |
| `swirl-vortex` | Rotational swirl. |
| `thermal-distortion` | Heat-haze wobble. |
| `flash-through-white` | Pure-white flash cut. |
| `cross-warp-morph` | Cross-warp mesh morph. |

Transition family bundles:

`transitions-3d`, `transitions-blur`, `transitions-cover`, `transitions-destruction`, `transitions-dissolve`, `transitions-distortion`, `transitions-grid`, `transitions-light`, `transitions-mechanical`, `transitions-other`, `transitions-push`, `transitions-radial`, `transitions-scale` — each bundles 3–8 related transitions.

### Overlay textures (components — paste into host composition)

| Name | Effect |
|---|---|
| `grain-overlay` | Deterministic SVG-noise grain. |
| `shimmer-sweep` | Diagonal light-sweep across a surface. |
| `grid-pixelate-wipe` | Grid pixelation wipe transition. |
| `light-leak` | Analog light leak. |

## Selection heuristics

- **Starting a branded teaser** → `kinetic-type` or `warm-grain` example, then layer `grain-overlay` + `shimmer-sweep` components.
- **Explainer with a talking-head cut** → `swiss-grid` example (has A-roll framing built in).
- **Social-platform recreation** → the platform-specific example (`tiktok-follow`, `instagram-follow`, etc.) — each is tuned for that platform's aesthetic.
- **Scene-to-scene cut needing punch** → `chromatic-radial-split` or `glitch` blocks.
- **Atmospheric texture without effort** → `grain-overlay` + `light-leak` components, both deterministic and cheap.

## How to find current availability

The CLI surfaces the live registry whenever an unknown name is requested:

```bash
npx hyperframes add nonexistent
# prints the full "Available: …" list
```

Run this if an item listed above has moved between categories in a later release.
