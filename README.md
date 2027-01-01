# SolidPixels apps

Apps for the SolidPixels Tetra, a 64×32 LED display. Written in Starlark.

| App | Folder | Data |
| --- | --- | --- |
| 5 Day Forecast | `apps/five_day_forecast` | [National Weather Service](https://www.weather.gov/documentation/services-web-api), US only, no key |
| Rainfall Tracker | `apps/rainfall` | [PRISM](https://prism.oregonstate.edu) through [ACIS](https://www.rcc-acis.org), lower 48 states and Hawaii, no key |
| Sunrise & Sunset | `apps/sunrise_sunset` | Calculated by Tetra, worldwide, no network |

## Setup

Requires Node 20 or later and the Tetra command-line tool:

```sh
brew install solidpixels-inc/solidpixels/tetra
```

## Commands

```sh
npm test                               # all tests
npm run render -- five_day_forecast    # preview: dist/five_day_forecast/app.webp
npm run gallery                        # sample screens: dist/gallery/<app>/
npm run build -- five_day_forecast     # single script: dist/five_day_forecast/app.star
npm run upload -- five_day_forecast --dry-run
```

Pass settings to a preview as `key=value`:

```sh
npm run render -- five_day_forecast unit=celsius 'location={"lat":"35.23","lng":"-80.84"}'
npm run render -- rainfall unit=millimeters
npm run render -- sunrise_sunset time_format=24 'location={"lat":"51.51","lng":"-0.13","timezone":"Europe/London"}'
```

## Layout

- `apps/<name>/`: `app.star` (settings and main steps), `view.star` (drawing), `manifest.json` (listing, app ID, version)
- `lib/`: code shared by apps
- `scripts/`: build, preview, and upload tools
- `tests/`: `*_test.star` files run in Tetra itself; `*.test.mjs` files cover the scripts

SolidPixels accepts one script per app, so the build copies in everything loaded with
`load("//lib/file.star", "name")`. Top-level names must be unique across the files an app
uses, and load aliases are not supported. The build reports both.

## Add an app

1. Create `apps/<name>/` with `app.star` and `manifest.json`.
2. Reuse `lib/` where possible.

## Release

1. First time only: create the app under **Development Resources → My apps** (language: Starlark) and put its ID in `manifest.json`.
2. First time only: create a key under **Development Resources → API keys**, copy `.env.example` to `.env`, and add the key.
3. Paste `dist/<name>/app.star` into the cloud editor, then use **Run preview** and **Test on device**.
4. Set a new `version` in `manifest.json`.
5. Run `npm run upload -- <name>`. This submits the version for review, and approval publishes it immediately.

## Good to know

- Tetra caches failed HTTP responses for the full `ttl_seconds`. Keep that short and use `cache.star` to keep good results longer.
- Tetra fails when separate scripts share a folder, so each build gets its own.
- A day's low is for the night that follows it, as on weather.gov. Its chance of precipitation is the higher of day and night.
- Rainfall is total precipitation, so it includes melted snow. It runs about a day behind, so on January 1 the app still shows December and the full previous year.
- Percent of normal compares the year so far with the 1991-2020 average for the same dates.
- Rainfall data is from the PRISM Group, Oregon State University. Keep that credit in the app's listing.
- Sunrise and sunset round to the nearest minute, as in published tables. The daily change compares exact day lengths before rounding, so it can differ by a minute from comparing the lengths shown.
- Sunrise and sunset use the location's `timezone`. A location without one shows New York time.
