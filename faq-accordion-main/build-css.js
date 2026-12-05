const { execSync } = require("node:child_process");

execSync("npx tailwindcss -o build.css --minify", {
  cwd: __dirname,
  stdio: "inherit",
});
