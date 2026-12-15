#!/bin/sh
# Sideloads the app onto a Roku in developer mode. ROKU_HOST is its IP; ROKU_DEV_PASSWORD is the password set when
# developer mode was enabled (user "rokudev"). Neither is stored in the repo.
set -e
cd "$(dirname "$0")/.."
: "${ROKU_HOST:?set ROKU_HOST to the Roku's IP}"
: "${ROKU_DEV_PASSWORD:?set ROKU_DEV_PASSWORD}"
npx bsc --project bsconfig.dev.json >/dev/null
node -e '
const rd = require("roku-deploy");
rd.publish({ host: process.env.ROKU_HOST, password: process.env.ROKU_DEV_PASSWORD,
  outDir: "out", outFile: "couchgoblin-dev", retainDeploymentArchive: true })
  .then(() => console.log("sideloaded to " + process.env.ROKU_HOST))
  .catch(e => { console.error(e.message || e); process.exit(1); });'
