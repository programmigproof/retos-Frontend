const fs = require("node:fs");
const { execSync } = require("node:child_process");
const path = require("node:path");

const root = __dirname;
const inputCss = path.join(root, "src", "input.css");
const outputCss = path.join(root, "build.css");
const legacyOutputCss = path.join(root, "src", "output.css");

if (fs.existsSync(inputCss)) {
  execSync("npx tailwindcss -i ./src/input.css -o build.css --minify", {
    cwd: root,
    stdio: "inherit",
  });
} else if (fs.existsSync(outputCss)) {
  console.log("Using existing build.css; src/input.css is missing.");
} else if (fs.existsSync(legacyOutputCss)) {
  fs.copyFileSync(legacyOutputCss, outputCss);
  console.log("Copied src/output.css to build.css.");
} else {
  throw new Error(
    "Cannot build CSS: src/input.css, build.css, and src/output.css are all missing.",
  );
}
