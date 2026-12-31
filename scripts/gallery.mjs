import path from "node:path"
import { ROOT, runCli, writeBundle } from "./apps.mjs"
import { bundle } from "./bundle.mjs"
import { renderScript } from "./tetra.mjs"

const SCENES = ["mixed_1", "mixed_2", "extreme_1", "extreme_2", "outside", "unavailable"]

runCli(async () => {
  const script = writeBundle("gallery", bundle(ROOT, "tests/gallery.star"))
  const folder = path.dirname(script)
  await Promise.all(
    SCENES.map((scene) => renderScript(script, path.join(folder, `${scene}.webp`), [`scene=${scene}`, "--magnify", "8"])),
  )
  console.log(`Rendered ${SCENES.length} screens to ${folder}`)
})
