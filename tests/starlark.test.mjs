import { readFileSync, readdirSync } from "node:fs"
import http from "node:http"
import path from "node:path"
import { after, before, describe, it } from "node:test"
import { ROOT } from "../scripts/apps.mjs"
import { runStarlarkTests } from "./starlark.mjs"

const TESTS = path.join(ROOT, "tests")
const CHARLOTTE = readFileSync(path.join(TESTS, "fixtures", "charlotte.json"), "utf8")
const STARLARK_FILES = readdirSync(TESTS).filter((file) => file.endsWith("_test.star"))

const json = (body, status = 200) => ({ status, body: JSON.stringify(body) })

/** A stand-in for NWS: 51.50 is not covered, 50.00 and 50.01 fail at each step. */
const nwsResponse = (url, base) => {
  if (url.startsWith("/points/51.50")) return json({}, 404)
  if (url.startsWith("/points/50.00")) return json({}, 500)
  if (url.startsWith("/points/50.01")) return json({ properties: { forecast: `${base}/broken` } })
  if (url.startsWith("/points/")) return json({ properties: { forecast: `${base}/forecast` } })
  if (url === "/forecast") return json({ properties: { periods: JSON.parse(CHARLOTTE) } })
  return json({}, 500)
}

let server
let base

before(async () => {
  server = http.createServer((request, response) => {
    const { status, body } = nwsResponse(request.url, base)
    response.writeHead(status, { "Content-Type": "application/json" }).end(body)
  })
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve))
  base = `http://127.0.0.1:${server.address().port}`
})

after(() => server.close())

describe("Starlark", { concurrency: 4 }, () => {
  for (const file of STARLARK_FILES) {
    it(file, () => runStarlarkTests(`tests/${file}`, [`charlotte=${CHARLOTTE}`, `base=${base}`]))
  }
})
