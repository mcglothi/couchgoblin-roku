# CouchGoblin for Roku

A standalone Roku app for CouchGoblin, the power-user Plex client. It talks straight to each user's Plex server
(no CouchGoblin backend), written in BrighterScript (compiles to BrightScript) on Roku SceneGraph.

## Status

Scaffolding. Implemented so far:

- Plex sign-in by PIN (plex.tv/link), token kept in the Roku registry
- Server discovery from plex.tv, connection probing (local, then remote, then relay)
- Server picker and a placeholder libraries screen (Back: change server, `*`: sign out)

## Develop

```sh
npm install
npm test          # compile + pure-logic unit tests in the brs-engine simulator
npm run sim       # run the whole app in the simulator (no device needed)
ROKU_HOST=<ip> ROKU_DEV_PASSWORD=<password> npm run deploy   # sideload to a Roku in developer mode
```

Developer mode on the Roku: press Home 3×, Up 2×, Right, Left, Right, Left, Right, then set a password.

## Layout

- `src/source/plex/Plex.bs`: pure Plex helpers (headers, URLs, parsing); unit-tested in `tests/`
- `src/source/util/`: `Http` (Task threads only), `Store` (registry), `DeviceInfo`
- `src/components/screens/`: one Group per screen; each sets its `done` field to move on
- `src/components/tasks/`: Task nodes for all network work

## Licence

GPL-3.0, like CouchGoblin.
