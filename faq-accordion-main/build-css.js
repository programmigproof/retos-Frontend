const { execSync } = require("node:child_process");

execSync("npx tailwindcss -i ./src/input.css -o build.css --minify", {
  cwd: __dirname,
  stdio: "inherit",
});
