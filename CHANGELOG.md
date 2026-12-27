# Changelog

All notable changes to this project will be documented in this file. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased](https://github.com/georglauterbach/stinkpot-rs/compare/v0.3.1...HEAD)

> [!NOTE]
>
> Changes listed in this section have not been published yet!

- **Updated**
  - updated project template

## [0.3.1](https://github.com/georglauterbach/stinkpot-rs/releases/tag/v0.3.1)

- **Fixed**
  - the Bash hook records a repeated command again if `HISTCONTROL` contains `ignoredups` or `ignoreboth`

## [0.3.0](https://github.com/georglauterbach/stinkpot-rs/releases/tag/v0.3.0)

- **Added**
  - `stinkpot init` sets `STINKPOT_SESSION`, so recorded commands carry a session ID
  - documentation of the environment variables
- **Updated**
  - `cargo build` names the binary `stinkpot` instead of `stinkpot-rs`
  - the history database is always readable and writable by its owner only
  - updated project template and Rust to 1.100.1
- **Fixed**
  - the Bash hook no longer records the previous command again on an empty line or in a new shell
  - `stinkpot list` sorts by last use
  - `stinkpot import` keeps multi-line commands together and accepts invalid UTF-8
  - the terminal is restored when the search fails to start
  - the search cursor is placed correctly after wide characters

## [0.2.0](https://github.com/georglauterbach/stinkpot-rs/releases/tag/v0.2.0)

- **Updated**
  - replaced archived `fuzzy-matcher` with `nucleo-matcher`
  - updated dependencies
  - updated project template

## [0.1.4](https://github.com/georglauterbach/stinkpot-rs/releases/tag/v0.1.4)

- **Fixed**
  - resolved Clippy lints
  - updated `mv` command in release pipeline

## [0.1.3](https://github.com/georglauterbach/stinkpot-rs/releases/tag/v0.1.3)

- **Updated**
  - updated dependencies
  - updated project template
  - updated ci definition and GitHub Actions

## [0.1.2](https://github.com/georglauterbach/stinkpot-rs/releases/tag/v0.1.2)

- **Updated**
  - updated dependencies

## [0.1.1](https://github.com/georglauterbach/stinkpot-rs/releases/tag/v0.1.1)

- **Fixed**
  - user command return value is now preserved after the stinkpot hook ran

## [0.1.0](https://github.com/georglauterbach/stinkpot-rs/releases/tag/v0.1.0)

Initial release.
