# Roblox game

Luau source lives in `src/` and is synced into Roblox Studio by Rojo; Studio runs
under Vinegar (Wine) on NixOS. Edit files here, never inside Studio: Studio-side
edits to synced scripts are overwritten on the next sync.

## Layout

- `src/server` → `ServerScriptService.Server` (`init.server.luau` is the entry)
- `src/client` → `StarterPlayer.StarterPlayerScripts.Client` (`init.client.luau`)
- `src/shared` → `ReplicatedStorage.Shared` (ModuleScripts used by both)
- `Packages/` → `ReplicatedStorage.Packages`, installed by `wally install`

File suffixes decide the script type: `*.server.luau` Script, `*.client.luau`
LocalScript, plain `*.luau` ModuleScript. `init.*.luau` makes the folder itself the
script.

## Commands (inside `nix develop` / direnv)

- `rojo serve` — live sync; connect from the Rojo plugin in Studio
- `rojo build -o game.rbxl` — build a place file
- `rojo sourcemap -o sourcemap.json` — needed by luau-lsp for `require` types
- `selene src` — lint (Roblox std)
- `stylua src` — format; `stylua --check src` in CI
- `wally install` — fetch dependencies from `wally.toml`

Run `stylua src && selene src` before calling a change done.

## Luau conventions

- `--!strict` at the top of every file; type function signatures and module APIs.
- Get services with `game:GetService("Name")`, never `game.Name`.
- Server owns game state; never trust values sent by the client through
  RemoteEvents/RemoteFunctions — validate type, range and ownership on the server.
- Prefer `task.wait`/`task.spawn`/`task.defer` over the deprecated `wait`/`spawn`.
- Disconnect connections and clean up instances you create when players leave.
