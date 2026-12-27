# stinkpot-rs

`stinkpot-rs` is a sqlite-backed shell-history searcher. It is a much tinier [Atuin](https://atuin.sh). Its goal is to be minimal: no AI, no sync, just SQLite-backed history search.

> [!note]
>
> This is a fork of [`tangled.org/oppi.li/stinkpot`](https://tangled.org/oppi.li/stinkpot).
>
>The original author had been using [Atuin], but without actually employing "most of its features: the sync server, Atuin AI, dotfiles manager, script manager or the KV store. \[The\] only use case for atuin was the session agnostic history management, and the searcher TUI. stinkpot provides these while being a small Go binary."
>
> stinkpot is a tiny turtle species apparently, hence the
name.

## Usage

Source the script in your shell's setup:

```bash
# shellcheck source=/dev/null
source <(stinkpot init bash)
```

Start by importing your existing bash history into stinkpot:

```bash
stinkpot import
```

Hit `ctrl+r` in your shell to trigger a search. Hit tab or enter to accept the selection. The history database is stored in `${XDG_DATA_HOME}/stinkpot`, or in `~/.local/share/stinkpot` if `XDG_DATA_HOME` is not set.

### Environment Variables

|Variable|Default|Purpose|
|:-|:-|:-|
|`STINKPOT_DB_FILE`|`history.sqlite` in the directory above|Path of the history database|
|`STINKPOT_SEARCH_MAX_ROWS`|`12`|Maximum number of commands the search shows at once|

## Development

To build `stinkpot-rs`, run `cargo build` for debug mode or `cargo build --release` for release mode. The binary is called `stinkpot`.

[//]: # (Links)

[Atuin]: https://atuin.sh
