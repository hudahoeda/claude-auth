# claude-auth

Switch between multiple Claude Code subscription logins **in place**, without juggling separate config directories. One `~/.claude` folder, swap the active account in a second.

Think [`codex-auth`](https://github.com/Loongphy/codex-auth), but for Claude Code.

## Why

Claude Code stores its login in a single file: `~/.claude/.credentials.json` (Linux). If you have two subscription accounts (say a team seat and a personal one), logging into one overwrites the other. Provider switchers that only rewrite `settings.json` never touch this file, so they all ride the same login.

`claude-auth` stashes a copy of each account's credentials and swaps the live file when you switch. Everything else (plugins, skills, history, settings) stays shared.

## Install

```bash
git clone https://github.com/hudahoeda/claude-auth.git
cd claude-auth
./install.sh           # symlinks bin/claude-auth into ~/.local/bin
```

Requires `bash`, `python3` (stdlib only), and `~/.local/bin` on your `PATH`.

## Usage

```
claude-auth save <name>      capture the current login under <name>
claude-auth switch <name>    make <name> the active login
claude-auth list [--live]    list accounts (* = active); --live shows usage %
claude-auth current          print the active account name
claude-auth remove <name>    delete a saved account
```

### First-time setup

```bash
claude                       # in the TUI: /login as account A
claude-auth save marketing

claude                       # /login as account B (overwrites live creds)
claude-auth save personal

claude-auth switch marketing # swap anytime; restart claude to take effect
```

### Listing

```
$ claude-auth list
   ACCOUNT    PLAN  TIER       TOKEN
   marketing  team  raven      ok
*  personal   pro   claude_ai  ok

$ claude-auth list --live
   ACCOUNT    PLAN  TIER       TOKEN  5H (used)    7D (used)
   marketing  team  raven      ok     73% (12:50)  49% (07:00)
*  personal   pro   claude_ai  ok     8% (15:10)   17% (23:00)
```

- **PLAN / TIER / TOKEN** are read straight from the stored token. Offline, instant.
- **`--live`** calls Anthropic's OAuth usage endpoint per account and shows the percentage of each window **used** (not remaining), with the local reset time in parentheses. `5H` is the rolling 5-hour session limit; `7D` is the weekly limit.

## How it works

```
~/.claude/
  .credentials.json            <- the live login Claude Code reads
  auth-accounts/
    .active                    <- name of the current account
    marketing.json             <- saved copy of each account's credentials
    personal.json
    .last-live.json            <- safety backup written before each switch
```

`switch` copies `auth-accounts/<name>.json` over `.credentials.json` (after backing up whatever was live). `save` captures the live file under a name. No `CLAUDE_CONFIG_DIR`, no duplicated config trees.

Restart any running `claude` session after a switch for the new account to take effect (same restart requirement as codex-auth).

## Notes & caveats

- **Linux uses a plain file** for credentials, which is what this tool swaps. macOS stores them in the Keychain, so this script does not work there as-is.
- Only the **active** account's token is auto-refreshed by Claude Code. Stashed tokens go stale over time; `--live` will show `stale` (HTTP 401) for an expired one until you `switch` into it and let Claude refresh it.
- The usage endpoint (`/api/oauth/usage`) is undocumented. If Anthropic changes it, the live columns degrade to `n/a` and everything else keeps working.
- Credential files contain real OAuth tokens. They live only under `~/.claude/` (mode `600`) and are **never** committed by this repo.

## License

MIT
