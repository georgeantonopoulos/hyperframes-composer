# Workflow reference

The full scaffold → lint → render loop plus CLI flags and error-recovery tips.

## Day-one setup

```bash
# One-time global checks
node --version     # ≥ 22
ffmpeg -version    # any recent build
```

Optional but recommended:

- `docker --version` — only needed for `render --docker` (deterministic cross-machine output).
- GPU encoder availability — `ffmpeg -encoders | grep -E 'nvenc|videotoolbox|vaapi'`.

## Scaffolding a new project

```bash
npx hyperframes@latest init my-project               # blank 1920×1080
npx hyperframes@latest init my-project --example kinetic-type
cd my-project
```

After init, files present:

- `index.html` — root composition
- `hyperframes.json` — registry pointer + path conventions
- `meta.json` — project id/name/createdAt
- `AGENTS.md`, `CLAUDE.md` — agent guidance
- `compositions/` — sub-composition files (may be absent in blank init)
- `assets/` — media (may be absent in blank init)

## Edit → lint → render loop

```bash
# 1. Edit index.html (or compositions/*.html)

# 2. Lint — zero errors required; warnings informational
npx hyperframes lint                # errors + warnings
npx hyperframes lint --verbose      # include info-level findings
npx hyperframes lint --json         # CI-friendly

# 3. Draft render — fast feedback
npx hyperframes render --quality draft --fps 30

# 4. Verify visuals (see scripts/verify.sh)
ffmpeg -ss 3.5 -i renders/*.mp4 -frames:v 1 /tmp/frame.jpg

# 5. Final render when satisfied
npx hyperframes render --quality high --fps 60
```

## `render` flag matrix

| Flag | Values | Notes |
|---|---|---|
| `-f, --fps` | `24`, `30`, `60` | Default `30`. 60 doubles frame count and render time. |
| `-q, --quality` | `draft`, `standard`, `high` | Affects encode bitrate + anti-aliasing settings. |
| `-w, --workers` | `1`–`8` | Default auto. `4` is the documented sweet spot. |
| `--gpu` | (boolean) | Uses NVENC (Linux/Win), VideoToolbox (macOS), or VAAPI. |
| `--docker` | (boolean) | Launches a pinned Chromium + fonts container. Requires Docker daemon running. Slower first invocation. |
| `-o, --output` | path | Must point at a writable *existing* directory or a filename whose parent exists. Pointing at a not-yet-existing file under a nonexistent directory errors with `Not a directory`. |

## Output location

Default: `renders/<project-name>_<YYYY-MM-DD_HH-MM-SS>.mp4`.

The `renders/` directory is created on first render. It is intended to be gitignored — the project's scaffold typically does not add it automatically, so add `renders/` to `.gitignore` manually.

## Benchmarking

```bash
npx hyperframes benchmark          # finds the optimal worker count for this machine
```

Runs a short composition at each worker count 1–8 and reports throughput. Use the result to set `--workers` for long renders.

## Docker mode specifics

```bash
npx hyperframes render --docker --quality high --fps 60
```

- First run pulls the container (~500 MB).
- Chromium version and Noto font set are pinned — output is byte-identical across Linux/macOS/Windows.
- CI workflows should prefer `--docker` for reproducible artifacts.
- Trades ~20–40% throughput vs. local Chromium for that determinism guarantee.

## Local docs

`npx hyperframes docs <topic>` prints reference text without network access. Available topics:

- `data-attributes` — full attribute list (covered in `references/conventions.md`).
- `gsap` — timeline registration and supported properties.
- `compositions` — composition/sub-composition structure.
- `rendering` — this page, condensed.
- `examples` — registry of examples scaffoldable via `init --example <name>`.
- `troubleshooting` — error recovery.

## Common error paths

| Symptom | Likely cause | Fix |
|---|---|---|
| `Directory already exists and is not empty: .` | `init` on a dir with files | Scaffold into a new empty subdirectory. |
| `Not a directory: <path>` | `-o` points at a path whose parent doesn't exist | Create the parent dir first or drop the flag. |
| `Item "<name>" not found in registry. Available: …` on `add` | Tried to `add` an example | Use `init --example <name>` instead. |
| `"<name>" is an example — use init --example` | Same as above, with friendlier message | Use `init --example <name>`. |
| Element visible across entire video | Missing `class="clip"` | Add the class. |
| MP4 duration is 0s or throws on encode | Root `data-duration` missing, or zero | Set root `data-duration` to the intended length. |
| Animation snaps to final state instantly | GSAP timeline not `{ paused: true }` | Construct with `paused: true`. |
| Animations play but run independently per sub-comp | Each sub-comp needs its own `window.__timelines[id]` entry | Register each timeline under its own id. |

## CI integration pattern

```yaml
# GitHub Actions example
- run: npm --version && node --version
- run: sudo apt-get install -y ffmpeg
- run: npx hyperframes@latest lint --json > lint-report.json
- run: npx hyperframes@latest render --docker --quality high --fps 30
- uses: actions/upload-artifact@v4
  with:
    name: rendered-video
    path: renders/*.mp4
```

Pin the `hyperframes` version in CI (`npx hyperframes@0.4.2`) rather than `@latest` to keep builds reproducible.
