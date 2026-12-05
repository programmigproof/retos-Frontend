const fs = require("node:fs");
const path = require("node:path");
const { execSync } = require("node:child_process");

const root = __dirname;
const inputCss = path.join(root, "src", "input.css");
const outputCss = path.join(root, "src", "output.css");
const existingBuildCss = path.join(root, "build.css");

if (fs.existsSync(inputCss)) {
  execSync("tailwindcss -i ./src/input.css -o ./src/output.css", {
    cwd: root,
    stdio: "inherit",
  });
} else if (fs.existsSync(outputCss)) {
  console.log("Using existing src/output.css; src/input.css is missing.");
} else if (fs.existsSync(existingBuildCss)) {
  fs.mkdirSync(path.dirname(outputCss), { recursive: true });
  fs.copyFileSync(existingBuildCss, outputCss);
  console.log("Copied build.css to src/output.css.");
} else {
  throw new Error(
    "Cannot build CSS: src/input.css, src/output.css, and build.css are all missing.",
  );
}
