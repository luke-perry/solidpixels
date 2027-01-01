import path from "node:path"
import { ROOT, runCli, writeBundle } from "./apps.mjs"
import { bundle } from "./bundle.mjs"
import { renderScript } from "./tetra.mjs"

// Each app has its own tests/<app>_gallery.star, since views reuse names such as TEXT_COLOR.
const GALLERIES = {
  five_day_forecast: ["mixed_1", "mixed_2", "extreme_1", "extreme_2", "outside", "unavailable"],
  rainfall: [
    "full_year", "mid_year", "early_january", "wet", "wet_mm", "desert",
    "dry_no_normals", "no_normals", "outside", "unavailable",
  ],
  sunrise_sunset: [
    "morning", "midday", "evening", "night", "long_day", "short_day", "shrinking_day",
    "no_change", "first_day_back", "24_hour", "always_up", "always_down",
  ],
}

const renderGallery = async (app, scenes) => {
  const script = writeBundle(`gallery/${app}`, bundle(ROOT, `tests/${app}_gallery.star`))
  const folder = path.dirname(script)
  await Promise.all(
    scenes.map((scene) => renderScript(script, path.join(folder, `${scene}.webp`), [`scene=${scene}`, "--magnify", "8"])),
  )
  console.log(`Rendered ${scenes.length} screens to ${folder}`)
}

runCli(async () => {
  for (const [app, scenes] of Object.entries(GALLERIES)) await renderGallery(app, scenes)
})
