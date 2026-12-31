import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs"
import path from "node:path"
import { fileURLToPath } from "node:url"
import { bundle } from "./bundle.mjs"

export const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..")

export const requireAppName = (name) => {
  const isKnownApp = /^\w+$/.test(name ?? "") && existsSync(path.join(ROOT, "apps", name, "app.star"))
  if (!isKnownApp) throw new Error(`Unknown app "${name ?? ""}". Pass a folder name from apps/.`)
  return name
}

export const readManifest = (name) =>
  JSON.parse(readFileSync(path.join(ROOT, "apps", name, "manifest.json"), "utf8"))

export const bundleApp = (name) => bundle(ROOT, `apps/${name}/app.star`)

/** Write a script to dist/<name>/app.star. Tetra fails when .star files share a folder. */
export const writeBundle = (name, script) => {
  const folder = path.join(ROOT, "dist", name)
  mkdirSync(folder, { recursive: true })
  const file = path.join(folder, "app.star")
  writeFileSync(file, script)
  return file
}

export const buildApp = (name) => writeBundle(name, bundleApp(name))

/** Run a command-line script, printing errors without a stack trace. */
export const runCli = async (action) => {
  try {
    await action(process.argv.slice(2))
  } catch (error) {
    console.error(`Error: ${error.message}`)
    process.exitCode = 1
  }
}
