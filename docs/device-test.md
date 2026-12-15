# First run on a real Roku

What the simulator can't check, in the order to try it. Note what you see next to each step.

## Setup (once)

1. Developer mode on the Roku: Home 3×, Up 2×, Right, Left, Right, Left, Right. Set a password; note the IP it shows.
2. `ROKU_HOST=<ip> ROKU_DEV_PASSWORD=<password> npm run deploy` (a DEBUG build).
3. In a second terminal: `ROKU_HOST=<ip> scripts/console.sh` (the app's log, port 8085).

## Checks

| # | Do | Expect | Log line |
|---|----|--------|----------|
| 1 | Open the app | CouchGoblin splash, then a 4-character code | `[link] showing a 4-character code` |
| 2 | Enter the code at plex.tv/link | "Who's watching?" if the account has a Plex Home, else the server list | `[nav] push UsersScreen` |
| 3 | Pick a profile (try a PIN one) | Server list; a wrong PIN says so | `[users] switched profile` |
| 4 | Pick the server | Home rows with posters and resume bars | `[home] N rows` |
| 5 | Open a movie, Resume | Video starts at the resume point | `[play] decision …`, `[player] state playing` |
| 6 | Wait 20 s, Back | Back on details; Plex web shows the new resume point | `[timeline] stopped at …s -> 200` |
| 7 | Play an episode with an intro | "Skip intro" appears; OK jumps past it | `[player] intro marker` |
| 8 | Let an episode's credits start, Skip credits | Up Next with a countdown | `[player] up next …` |
| 9 | `*` → Search, type a title | Result rows | `[search] N result rows` |
| 10 | `*` → a library | Poster grid; scrolling loads more | `[library] 60 of N` |
| 11 | Details → Audio / Subtitles | Choice saved, shown ✓ next time | `[details] set audio stream …` |
| 12 | `*` → Settings → Quality 4 Mbps, play | Plex dashboard shows a 720p transcode | `[play] decision` |

## If something fails

- **Code never appears:** plex.tv unreachable from the Roku, or a crash. Check the console for `BRIGHTSCRIPT: ERROR`.
- **Every server "unreachable":** plex.direct HTTPS addresses may be blocked by DNS rebinding protection on the
  router/AdGuard (they resolve to LAN IPs). Allow `plex.direct` there.
- **Video doesn't start:** the `[play] decision` line says what the transcoder decided; `[player] state error` comes
  with Roku's error message on screen.
- **Old Roku (e.g. Roku 3 on an old OS):** a node the OS doesn't have shows as a crash naming it.
