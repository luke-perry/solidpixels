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

const DAY_MS = 24 * 60 * 60 * 1000

/** Half an inch each day, with the last day missing as it is not measured yet. */
const dailyRain = ({ sdate, edate }) => {
  const start = Date.parse(sdate)
  const count = (Date.parse(edate) - start) / DAY_MS + 1
  return Array.from({ length: count }, (_, i) => [
    new Date(start + i * DAY_MS).toISOString().slice(0, 10),
    i === count - 1 ? -999 : 0.5,
  ])
}

/** 1 inch a month before 2006 and 3 after, so each month averages 2 over 1991-2020. */
const monthlyRain = ({ sdate, edate }) => {
  const firstYear = Number(sdate.slice(0, 4))
  const count = (Number(edate.slice(0, 4)) - firstYear + 1) * 12
  return Array.from({ length: count }, (_, i) => {
    const year = firstYear + Math.floor(i / 12)
    return [`${year}-${String((i % 12) + 1).padStart(2, "0")}`, year < 2006 ? 1 : 3]
  })
}

/**
 * A stand-in for ACIS: 51.50 is not covered, 50.00 fails, 50.01 fails for normals only,
 * 50.02 is over water, and 50.03 is not JSON.
 */
const acisResponse = (url) => {
  const query = JSON.parse(new URL(url, "http://localhost").searchParams.get("params"))
  const lat = query.loc.split(",")[1]
  const isMonthly = query.elems[0].interval === "mly"
  if (lat === "51.50") return { status: 200, body: "" }
  if (lat === "50.00" || (lat === "50.01" && isMonthly)) return json({}, 500)
  if (lat === "50.02") return json({ data: [[query.sdate, -999], [query.edate, -999]] })
  if (lat === "50.03") return { status: 200, body: "<html>" }
  return json({ data: isMonthly ? monthlyRain(query) : dailyRain(query) })
}

const stubResponse = (url, base) => (url.startsWith("/GridData") ? acisResponse(url) : nwsResponse(url, base))

let server
let base

before(async () => {
  server = http.createServer((request, response) => {
    const { status, body } = stubResponse(request.url, base)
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
