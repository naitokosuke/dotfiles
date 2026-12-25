// Adds a background image to VS Code without an extension: appends a rule to
// the workbench CSS inside the app bundle, updates the CSS checksum in
// product.json so VS Code does not report the install as corrupt, then ad-hoc
// re-signs the bundle: the edit breaks the Microsoft signature, and Gatekeeper
// offers to trash an app whose signature is broken (#661).
//
// usage: bun vscode-background.ts [apply|remove]
// VSCODE_APP overrides the app bundle path.

import { createHash } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";

// Ocean Ripple by Matt Hardy (Unsplash)
const imageUrl =
  "https://images.unsplash.com/photo-1518837695005-2083093ee35b?fm=jpg&q=60&w=3000&auto=format&fit=crop";
const opacity = 0.08;

const bundle = process.env.VSCODE_APP ?? "/Applications/Visual Studio Code.app";
const app = `${bundle}/Contents/Resources/app`;
const cssKey = "vs/workbench/workbench.desktop.main.css";
const cssPath = `${app}/out/${cssKey}`;
const productPath = `${app}/product.json`;

const block = /\n?\/\* vscode-background:begin \*\/[\s\S]*?\/\* vscode-background:end \*\/\n?/g;

const mode = process.argv[2] ?? "apply";
if (mode !== "apply" && mode !== "remove") {
  console.error("usage: vscode-background.ts [apply|remove]");
  process.exit(1);
}

const originalCss = readFileSync(cssPath, "utf8");
const originalProduct = readFileSync(productPath, "utf8");

let css = originalCss.replace(block, "");
if (mode === "apply") {
  css += `
/* vscode-background:begin */
body::after{content:"";position:fixed;inset:0;z-index:10000;pointer-events:none;background:url("${imageUrl}") center/cover no-repeat;opacity:${opacity}}
/* vscode-background:end */
`;
}
// VS Code stores the SHA-256 as unpadded base64.
const product = JSON.parse(originalProduct);
const checksum = createHash("sha256").update(css).digest("base64").replace(/=+$/, "");

// Every switch runs this, so an unchanged bundle is left alone rather than
// re-signed (#806).
if (css === originalCss && product.checksums[cssKey] === checksum) {
  console.log("unchanged: VS Code background is already up to date");
  process.exit(0);
}

writeFileSync(cssPath, css);
product.checksums[cssKey] = checksum;
// Write in place: product.json keeps its inode, as the bundle is signed.
writeFileSync(productPath, `${JSON.stringify(product, null, "\t")}\n`);

// Gatekeeper rejects an ad-hoc signature only on a quarantined app, so drop
// the quarantine first. Updates then come from brew, not VS Code itself.
// Absolute paths: the home-manager activation PATH has no /usr/bin (#663).
// If either step fails, put the original files back: a patched bundle with a
// broken signature is what Gatekeeper trashes (#665).
for (const cmd of [
  ["/usr/bin/xattr", "-dr", "com.apple.quarantine", bundle],
  ["/usr/bin/codesign", "--force", "--deep", "--sign", "-", bundle],
]) {
  let ok = false;
  try {
    ok = Bun.spawnSync(cmd, { stdout: "inherit", stderr: "inherit" }).success;
  } catch (error) {
    console.error(error);
  }
  if (!ok) {
    writeFileSync(cssPath, originalCss);
    writeFileSync(productPath, originalProduct);
    console.error(`failed: ${cmd.join(" ")}; reverted the patch`);
    process.exit(1);
  }
}

console.log("done: run 'Developer: Reload Window'");
