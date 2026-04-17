# Conventions reference

Complete semantics for the `data-*` attributes, visibility system, and composition layering.

## Timing attributes

Every timed element needs all three:

| Attribute | Meaning | Example |
|---|---|---|
| `data-start` | Start time in seconds (composition-local) | `data-start="2.5"` |
| `data-duration` | How long the element participates in the timeline, in seconds | `data-duration="1.8"` |
| `data-track-index` | Integer controlling z-order. Higher = on top. | `data-track-index="3"` |

Additional timing-adjacent attributes:

| Attribute | Meaning | Example |
|---|---|---|
| `data-media-start` | Playback offset into a video/audio source (trim from head) | `data-media-start="4"` |
| `data-volume` | Audio/video volume, 0.0 – 1.0 | `data-volume="0.5"` |
| `data-has-audio` | Hint that a `<video>` has an audio track | `data-has-audio="true"` |

## Composition-root attributes

Every composition (root and each sub-composition) must declare its own root with:

| Attribute | Meaning | Typical value |
|---|---|---|
| `data-composition-id` | Unique identifier within the project (required) | `"main"`, `"intro"`, `"captions"` |
| `data-width` | Canvas width in pixels | `"1920"` |
| `data-height` | Canvas height in pixels | `"1080"` |
| `data-start` | Start on parent timeline (0 for root) | `"0"` |
| `data-duration` | Total length in seconds | `"12"` |

Example root:

```html
<div id="root"
     data-composition-id="main"
     data-start="0" data-duration="12"
     data-width="1920" data-height="1080">
  ...
</div>
```

## The `class="clip"` visibility system

The runtime toggles visibility of elements carrying both `data-start` **and** `class="clip"`. Without `class="clip"`, the element is considered permanent and stays visible across the full composition — a silent bug source.

Lint rule: `timed_element_missing_clip_class` flags the violation.

Non-visual elements (audio, drivers, metadata divs) may omit `clip` intentionally. The lint warning is benign in those cases but should be resolved by either adding the class or removing the timing attributes.

## Nested compositions

Reference another HTML file as a sub-composition:

```html
<div data-composition-src="compositions/intro.html"
     data-composition-id="intro"
     data-start="0" data-duration="3"
     data-track-index="2"
     data-width="1920" data-height="1080"></div>
```

Rules:

- Path is relative to the host HTML file.
- The sub-composition file is a complete HTML document (not a fragment).
- Its own root element declares its own `data-composition-id`, and its script registers its own entry on `window.__timelines`.
- Sub-compositions receive a clipped viewport of `data-width × data-height` at the parent's placement.

Pattern: use sub-compositions for independent "overlay layers" — captions, graphics, lower-thirds — each maintaining its own timeline.

## Timeline registration

Every composition root requires a paused GSAP timeline registered under its composition id:

```html
<script src="https://cdn.jsdelivr.net/npm/gsap@3.14.2/dist/gsap.min.js"></script>
<script>
  window.__timelines = window.__timelines || {};
  const tl = gsap.timeline({ paused: true });
  // tweens here
  window.__timelines["main"] = tl;
</script>
```

Rules:

- `{ paused: true }` is required. The runtime steps the timeline frame-by-frame using `tl.seek(t)` during capture.
- Use the position parameter (third argument to `.to`/`.from`) to lock absolute timeline offsets: `tl.to("#x", { opacity: 1, duration: 0.5 }, 2.4)` — the `2.4` means "at 2.4 seconds absolute." Avoid `">"` / `"<"` relative placement unless the cumulative offset is deterministic.
- Supported methods: `set`, `to`, `from`, `fromTo`.
- Tween properties that round-trip cleanly through Puppeteer capture: `opacity`, `x`, `y`, `scale`, `scaleX`, `scaleY`, `rotation`, `width`, `height`, `visibility`. Avoid animating anything that triggers expensive layout recalculation per frame (e.g., `boxShadow` blur radius).

## Z-ordering

`data-track-index` is the primary sort key, evaluated numerically (not lexically). Two elements with the same track index fall back to DOM order. Typical convention in the examples:

- `0` — background / drivers
- `1–4` — scene layers
- `5` — transitions between scenes
- `60–70` — UI chrome (HUD, brackets, ticker)
- `80` — grain/texture overlays
- `90` — vignette

## Determinism requirements

Any source of non-determinism breaks the framework's "same input, same output" guarantee. Forbidden at runtime:

- `Math.random()` — use a seeded PRNG if randomness is needed, or precompute values.
- `Date.now()`, `new Date()` without a fixed argument, `performance.now()` for content decisions.
- `fetch`, `XMLHttpRequest`, `WebSocket` — all assets must be local or declared up-front in the HTML.
- `setTimeout` / `setInterval` for animation — use GSAP timelines; the runtime does not wait on real-time timers.

Allowed techniques for "organic-looking randomness":

- SVG `<feTurbulence seed="N">` — deterministic noise texture.
- CSS animations with fixed durations. Lottie, Three.js scenes driven by the timeline's current time.
- Pre-generated arrays of "random" offsets compiled into the HTML.

## Video & audio elements

Video elements should be muted and paired with a separate audio element:

```html
<video id="clip-1" class="clip"
       src="assets/intro.mp4" muted
       data-start="0" data-duration="5" data-track-index="0"
       data-has-audio="true"></video>

<audio id="clip-1-audio" class="clip"
       src="assets/intro.mp4"
       data-start="0" data-duration="5" data-track-index="0"
       data-media-start="0" data-volume="0.8"></audio>
```

Lint will otherwise warn that the video's audio track is unreachable by the audio mix pipeline.

## Common lint errors

| Error | Fix |
|---|---|
| `timed_element_missing_clip_class` | Add `class="clip"` to the offending element, or remove timing attributes if it's not a timed element. |
| `video_nested_in_timed_element` | Hoist the `<video>` to a parent that isn't itself timed, or flatten the nesting. |
| `missing_composition_id` | Every composition root needs `data-composition-id`. |
| `timeline_not_registered` | Register the GSAP timeline on `window.__timelines[compositionId]` before the script tag closes. |
| `timeline_not_paused` | Construct with `{ paused: true }`. |
| `duplicate_composition_id` | Two roots share the same id — rename one. |

Always run `npx hyperframes lint` before declaring a change complete.
