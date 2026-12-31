import { existsSync, readFileSync } from "node:fs"
import path from "node:path"

// SolidPixels accepts one script per app, so shared files are inlined here.
const LOAD = /^load\(\s*"([^"]+)"\s*,([^)]*)\)[ \t]*$/gm
const DEFINITION = /^(?:def\s+([A-Za-z_]\w*)\s*\(|([A-Za-z_]\w*)\s*=(?!=))/gm

const isLocalModule = (module) => module.startsWith("//")

const parseSymbols = (list, file) =>
  list
    .split(",")
    .map((item) => item.trim())
    .filter(Boolean)
    .map((item) => {
      const match = item.match(/^"([A-Za-z_]\w*)"$/)
      if (!match) throw new Error(`${file}: unsupported load argument ${item} (aliases are not supported)`)
      return match[1]
    })

const parseLoads = (source, file) =>
  [...source.matchAll(LOAD)].map(([, module, list]) => ({ module, symbols: parseSymbols(list, file) }))

const parseDefinitions = (source) => [...source.matchAll(DEFINITION)].map((match) => match[1] ?? match[2])

const stripLoads = (source) => source.replace(LOAD, "").trim()

const readModule = (root, file) => {
  const fullPath = path.join(root, file)
  if (!existsSync(fullPath)) throw new Error(`Missing file: ${file}`)
  const source = readFileSync(fullPath, "utf8")
  return { file, source, loads: parseLoads(source, file), definitions: parseDefinitions(source) }
}

/** Return the entry file and everything it loads, dependencies first. */
const collectModules = (root, entry) => {
  const ordered = []
  const state = new Map()

  const visit = (file) => {
    if (state.get(file) === "done") return
    if (state.get(file) === "visiting") throw new Error(`Circular load: ${file}`)
    state.set(file, "visiting")
    const module = readModule(root, file)
    module.loads.filter(({ module }) => isLocalModule(module)).forEach(({ module }) => visit(module.slice(2)))
    state.set(file, "done")
    ordered.push(module)
  }

  visit(entry)
  return ordered
}

const assertUniqueDefinitions = (modules) => {
  const owners = new Map()
  for (const { file, definitions } of modules) {
    for (const name of new Set(definitions)) {
      if (owners.has(name)) throw new Error(`"${name}" is defined in both ${owners.get(name)} and ${file}`)
      owners.set(name, file)
    }
  }
}

const assertLoadedSymbolsExist = (modules) => {
  const byFile = new Map(modules.map((module) => [module.file, module]))
  for (const { file, loads } of modules) {
    for (const { module, symbols } of loads.filter(({ module }) => isLocalModule(module))) {
      const { definitions } = byFile.get(module.slice(2))
      const missing = symbols.find((symbol) => !definitions.includes(symbol))
      if (missing) throw new Error(`${file}: "${missing}" is not defined in ${module}`)
    }
  }
}

const mergeStandardLoads = (modules) => {
  const merged = new Map()
  for (const { module, symbols } of modules.flatMap(({ loads }) => loads)) {
    if (isLocalModule(module)) continue
    merged.set(module, new Set([...(merged.get(module) ?? []), ...symbols]))
  }
  return [...merged]
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([module, symbols]) => `load("${module}", ${[...symbols].map((symbol) => `"${symbol}"`).join(", ")})`)
    .join("\n")
}

/** Bundle a Starlark entry file (path relative to root) into one script. */
export const bundle = (root, entry) => {
  const modules = collectModules(root, entry)
  assertUniqueDefinitions(modules)
  assertLoadedSymbolsExist(modules)
  const sections = modules.map(({ file, source }) => `# --- ${file} ---\n\n${stripLoads(source)}`)
  return [mergeStandardLoads(modules), ...sections].filter(Boolean).join("\n\n") + "\n"
}
