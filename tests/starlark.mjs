import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs"
import os from "node:os"
import path from "node:path"
import { ROOT } from "../scripts/apps.mjs"
import { bundle } from "../scripts/bundle.mjs"
import { renderScript } from "../scripts/tetra.mjs"

const testNames = (script) => [...script.matchAll(/^def (test_\w+)\(/gm)].map((match) => match[1])

const testMain = (names) => `
load("render.star", "render")

def main(config):
${names.map((name) => `    print("RUN ${name}")\n    ${name}(config)`).join("\n")}
    return render.Root(child = render.Box())
`

/** Render a script in its own temporary folder and return Tetra's output. */
export const renderTemporarily = async (script, args = []) => {
  const folder = mkdtempSync(path.join(os.tmpdir(), "tetra-test-"))
  try {
    mkdirSync(path.join(folder, "app"))
    const file = path.join(folder, "app", "app.star")
    writeFileSync(file, script)
    return await renderScript(file, path.join(folder, "out.webp"), args)
  } finally {
    rmSync(folder, { recursive: true })
  }
}

/** Run every test_* function in a Starlark test file with the real interpreter. */
export const runStarlarkTests = async (file, args = []) => {
  const script = bundle(ROOT, file)
  const names = testNames(script)
  if (names.length === 0) throw new Error(`${file} has no tests`)
  const hasRenderLoad = /^load\("render\.star"/m.test(script)
  const main = testMain(names)
  return renderTemporarily(script + (hasRenderLoad ? main.replace(/^load.*$/m, "") : main), args)
}
