// Fails the build when the initial JavaScript (gzip) is over budget.
// Usage: node scripts/check-bundle-size.mjs <distDir> <maxBytes>
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";
import { gzipSync } from "node:zlib";

const [dist = "dist", max = "358400"] = process.argv.slice(2);
const html = readFileSync(join(dist, "index.html"), "utf8");
const entries = [...html.matchAll(/<script[^>]+src="\/?([^"]+\.js)"/g)].map(
  (m) => m[1],
);
const preloads = [
  ...html.matchAll(/<link[^>]+rel="modulepreload"[^>]+href="\/?([^"]+\.js)"/g),
].map((m) => m[1]);
const files = [...new Set([...entries, ...preloads])];
let total = 0;
for (const f of files) total += gzipSync(readFileSync(join(dist, f))).length;
console.log(
  `Initial JS: ${files.length} files, ${(total / 1024).toFixed(1)} KB gzip (budget ${(max / 1024).toFixed(0)} KB)`,
);
if (readdirSync(join(dist, "assets")).length === 0)
  throw new Error("No assets built");
if (total > Number(max)) {
  console.error(
    "Over budget: lazy-load the route or move the library behind a dynamic import.",
  );
  process.exit(1);
}
