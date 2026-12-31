import path from "node:path"
import { buildApp, requireAppName, runCli } from "./apps.mjs"
import { renderScript } from "./tetra.mjs"

runCli(async ([name, ...args]) => {
  const script = buildApp(requireAppName(name))
  const output = path.join(path.dirname(script), "app.webp")
  process.stdout.write(await renderScript(script, output, args))
  console.log(`Rendered ${output}`)
})
