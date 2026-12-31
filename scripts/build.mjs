import { buildApp, requireAppName, runCli } from "./apps.mjs"

runCli(([name]) => console.log(`Built ${buildApp(requireAppName(name))}`))
