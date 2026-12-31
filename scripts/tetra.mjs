import { execFile } from "node:child_process"
import { promisify } from "node:util"

const run = promisify(execFile)

/** Render a script with Tetra. Rejects with Tetra's own error output. */
export const renderScript = async (script, output, args = []) => {
  try {
    const { stdout, stderr } = await run("tetra", ["render", script, ...args, "-o", output], { timeout: 60_000 })
    return stdout + stderr
  } catch (error) {
    throw new Error(`${error.stdout ?? ""}${error.stderr ?? ""}`.trim() || error.message)
  }
}
