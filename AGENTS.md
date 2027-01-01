# AGENTS.md

Starlark apps for the SolidPixels Tetra, a 64×32 LED display, plus Node scripts that bundle,
preview, and upload them. See [README.md](README.md) for setup, layout, and release steps.

## Commands

```sh
npm test                                        # all tests; needs the `tetra` CLI, no network
npm run render -- <app> [key=value ...]         # preview with live data: dist/<app>/app.webp
npm run gallery                                 # sample screens: dist/gallery/<app>/*.webp
npm run build -- <app>                          # bundled script: dist/<app>/app.star
npm run upload -- <app> --dry-run               # check an upload without sending it
```

- Run `npm test` after every change.
- After changing anything drawn on screen, also run `npm run gallery` and look at the images.
  Tests don't catch most visual problems.

## Do not

- Run `npm run upload` without `--dry-run` unless explicitly asked. It submits a version for
  review, and approval publishes it immediately.
- Print or commit `.env`. It holds the API key.
- Edit `dist/`. It is generated.
- Add npm dependencies without asking. The scripts use only Node built-ins.

## Bundler rules

SolidPixels accepts one file per app, so `scripts/bundle.mjs` inlines every `//` load.

- Load shared code from the repo root: `load("//lib/units.star", "to_celsius")`.
- Top-level names, including constants and helpers, must be unique across all files an app uses.
- Load aliases (`load("...", x = "y")`) are not supported.

## Code

- Keep `app.star` to settings and main steps, and `view.star` to drawing. Put code that other
  apps could use in `lib/`, and check there before writing a helper.
- Keep functions small and single-purpose. Name conditions after what they mean (`is_fresh`).
- Pass the current time in as `now_unix`. Only `main` calls `time.now()`, so logic stays testable.
- Draw text with `lib/pixel_font.star`, not Tetra's built-in fonts. It covers uppercase letters,
  digits, `%`, `-`, `+`, `.`, `:`, and space; anything else draws as a solid block.
- Icons are rows of text where each symbol is a palette key and `.` is transparent.
- Scripts are ES modules with no semicolons and double quotes.

## Data and failures

- Tetra caches failed HTTP responses for the full `ttl_seconds`. Keep that short and store good
  results with `cache.star`.
- When a request fails, show the last good data if there is any, otherwise a short message.
  An app should never crash on a bad response.
- Round coordinates with `parse_location` before using them, so exact addresses are never sent.

## Tests

- `tests/*_test.star` run in Tetra itself and are found automatically. Name functions
  `test_*(config)` and use `assert_equal(actual, expected)` from `//tests/assert.star`.
- `tests/*.test.mjs` cover the scripts. Add new files to the `test` script in `package.json`.
- Structure tests as arrange, act, assert, separated by blank lines.
- Never call the real weather services. `tests/starlark.test.mjs` runs a local stand-in, passed to
  tests as `config["base"]`, with a sample forecast in `config["charlotte"]`.
