# CouchGoblin for Roku

A standalone Roku app for CouchGoblin, the power-user Plex client. It talks straight to each user's Plex server
(no CouchGoblin backend), written in BrighterScript (compiles to BrightScript) on Roku SceneGraph.

## Status

Early core client, not yet tried on a real Roku. Implemented:

- Plex sign-in by PIN (plex.tv/link), token kept in the Roku registry
- Server discovery from plex.tv, connection probing (local, then remote, then relay)
- Home: the server's hubs (Continue Watching, On Deck, Recently Added, ...) as poster rows with resume bars
- Details for movies, shows, seasons and episodes; Resume / Play from the beginning
- Playback through the server's universal transcoder (HLS), resume, progress reporting every 10 s
- Up Next: after an episode, the next On Deck episode with a 10 s countdown
- Search; Plex Home profiles (PIN pad for protected ones)
- The `*` menu on Home: search, libraries (paged poster grids), switch profile, change server, sign out

## Develop

```sh
npm install
npm test          # compile + pure-logic unit tests in the brs-engine simulator
npm run sim       # run the app in the simulator on synthetic fixtures (no device or Plex account needed)
ROKU_HOST=<ip> ROKU_DEV_PASSWORD=<password> npm run deploy   # sideload a DEBUG build to a Roku in developer mode
```

Build configs: `bsconfig.json` (release), `bsconfig.dev.json` (DEBUG prints, for sideloading), `bsconfig.sim.json`
(DEBUG + FIXTURES: `Http` answers from `src/fixtures/`, which only the sim build packages). The fixtures are synthetic;
`npm test` refuses any that contain a real path or a token-shaped value.

On a device, `ROKU_HOST=<ip> scripts/console.sh` shows the DEBUG log (port 8085), including the transcoder's
decision for each playback. In the simulator, `scripts/sim-walk.sh Right Select …` presses keys over ECP and prints the
log, or drive it by hand with ECP: `curl -d '' localhost:8060/keypress/Select` (start it with `-e`).

Developer mode on the Roku: press Home 3×, Up 2×, Right, Left, Right, Left, Right, then set a password.

## Layout

- `src/source/plex/Plex.bs`: pure Plex helpers (headers, URLs, parsing); unit-tested in `tests/`
- `src/source/util/`: `Http` (Task threads only), `Store` (registry), `DeviceInfo`
- `src/components/screens/`: one Group per screen; each sets its `done` field to move on
- `src/components/tasks/`: Task nodes for all network work

## Licence

GPL-3.0, like CouchGoblin.
