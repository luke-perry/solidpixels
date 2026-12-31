import { existsSync, readFileSync } from "node:fs"
import path from "node:path"
import { bundleApp, readManifest, requireAppName, ROOT, runCli } from "./apps.mjs"

const API_URL = "https://api.solidpixels.io/v1"
const VERSION = /^[\w.-]{1,64}$/

const readApiKey = () => {
  if (process.env.SOLIDPIXELS_API_KEY) return process.env.SOLIDPIXELS_API_KEY
  const file = path.join(ROOT, ".env")
  const contents = existsSync(file) ? readFileSync(file, "utf8") : ""
  return contents.match(/^SOLIDPIXELS_API_KEY=(.+)$/m)?.[1].trim()
}

export const buildUpload = (manifest, scriptContent) => {
  if (!VERSION.test(manifest.version ?? "")) throw new Error(`Invalid version "${manifest.version}" in manifest.json`)
  return { version: manifest.version, scriptContent, scriptLanguage: "STARLARK" }
}

const submitVersion = async (appId, apiKey, upload) => {
  const response = await fetch(`${API_URL}/apps/${encodeURIComponent(appId)}/upload`, {
    method: "POST",
    headers: { Authorization: `Bearer ${apiKey}`, "Content-Type": "application/json" },
    body: JSON.stringify(upload),
  })
  const body = await response.text()
  if (!response.ok) throw new Error(`Upload failed (${response.status}): ${body}`)
  return JSON.parse(body)
}

const main = async (args) => {
  const isDryRun = args.includes("--dry-run")
  const name = requireAppName(args.find((arg) => !arg.startsWith("--")))
  const manifest = readManifest(name)
  const upload = buildUpload(manifest, bundleApp(name))
  console.log(`${manifest.name} ${upload.version}, ${Buffer.byteLength(upload.scriptContent)} bytes, app ID: ${manifest.appId || "not set"}`)
  if (isDryRun) return console.log("Dry run: nothing was sent.")

  const apiKey = readApiKey()
  if (!manifest.appId) throw new Error(`Set appId in apps/${name}/manifest.json first`)
  if (!apiKey) throw new Error("Set SOLIDPIXELS_API_KEY in .env first")
  const result = await submitVersion(manifest.appId, apiKey, upload)
  console.log(`Submitted ${result.version} for review: ${result.status}`)
}

const isMainScript = process.argv[1] === path.join(ROOT, "scripts", "upload.mjs")
if (isMainScript) runCli(main)
