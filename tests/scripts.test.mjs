import assert from "node:assert/strict"
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs"
import os from "node:os"
import path from "node:path"
import { afterEach, beforeEach, describe, it } from "node:test"
import { bundleApp } from "../scripts/apps.mjs"
import { bundle } from "../scripts/bundle.mjs"
import { buildUpload } from "../scripts/upload.mjs"

let root

const write = (file, source) => {
  mkdirSync(path.dirname(path.join(root, file)), { recursive: true })
  writeFileSync(path.join(root, file), source)
}

beforeEach(() => {
  root = mkdtempSync(path.join(os.tmpdir(), "bundle-test-"))
})

afterEach(() => rmSync(root, { recursive: true }))

describe("bundle", () => {
  it("inlines each shared file once, before its users", () => {
    write("app.star", 'load("//lib/a.star", "a")\nload("//lib/b.star", "b")\ndef main():\n    return a + b\n')
    write("lib/a.star", 'load("//lib/b.star", "b")\na = b\n')
    write("lib/b.star", "b = 1\n")

    const result = bundle(root, "app.star")

    assert.equal(result.match(/^b = 1$/gm).length, 1)
    assert.ok(result.indexOf("b = 1") < result.indexOf("a = b"))
    assert.doesNotMatch(result, /\/\/lib\/.*",/)
  })

  it("merges standard loads", () => {
    write("app.star", 'load("time.star", "time")\nload("//lib/a.star", "a")\n')
    write("lib/a.star", 'load("time.star", "time")\na = 1\n')

    const result = bundle(root, "app.star")

    assert.equal(result.match(/load\("time.star", "time"\)/g).length, 1)
  })

  const failures = [
    ["duplicate names", "a = 2\n", "a = 1\n", /defined in both/],
    ["missing symbols", "", "other = 1\n", /"a" is not defined/],
    ["circular loads", "", 'load("//app.star", "x")\na = 1\n', /Circular load/],
  ]
  for (const [name, appBody, libSource, expected] of failures) {
    it(`rejects ${name}`, () => {
      write("app.star", `load("//lib/a.star", "a")\n${appBody}`)
      write("lib/a.star", libSource)

      assert.throws(() => bundle(root, "app.star"), expected)
    })
  }

  it("rejects missing files", () => {
    write("app.star", 'load("//lib/gone.star", "a")\n')

    assert.throws(() => bundle(root, "app.star"), /Missing file/)
  })
})

describe("upload", () => {
  it("builds the request body from the bundled app", () => {
    const script = bundleApp("five_day_forecast")

    const result = buildUpload({ version: "1.0.0" }, script)

    assert.deepEqual(result, { version: "1.0.0", scriptContent: script, scriptLanguage: "STARLARK" })
  })

  it("rejects invalid versions", () => {
    assert.throws(() => buildUpload({ version: "1.0 beta" }, ""), /Invalid version/)
  })
})
