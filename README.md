<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

<p align="center">
  <img src="https://cloudcdn.pro/agtmls/v1/logos/agtmls.svg" alt="AgtMLS logo" width="128" />
</p>

<h1 align="center">agtmls-lsp</h1>

<p align="center">
  Live security diagnostics, frontmatter completion and safe-direction code actions for agent skills in your editor.
</p>

<p align="center">
  <a href="https://github.com/sebastienrousseau/agtmls-lsp/actions"><img src="https://img.shields.io/github/actions/workflow/status/sebastienrousseau/agtmls-lsp/ci.yml?style=for-the-badge&logo=github" alt="Build" height="28" /></a>
  <a href="https://crates.io/crates/agtmls-lsp"><img src="https://img.shields.io/crates/v/agtmls-lsp.svg?style=for-the-badge&color=fc8d62&logo=rust" alt="crates.io" height="28" /></a>
  <a href="https://sebastienrousseau.com/agtmls/"><img src="https://img.shields.io/badge/docs-reference-blue.svg?style=for-the-badge&labelColor=555555&logo=markdown" alt="Docs" height="28" /></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/sebastienrousseau/agtmls-lsp"><img src="https://img.shields.io/ossf-scorecard/github.com/sebastienrousseau/agtmls-lsp?style=for-the-badge&label=OpenSSF%20Scorecard&logo=openssf" alt="OpenSSF Scorecard" height="28" /></a>
  <a href="LICENSE-APACHE"><img src="https://img.shields.io/badge/license-Apache--2.0%20OR%20MIT-blue.svg?style=for-the-badge" alt="License: Apache-2.0 OR MIT" height="28" /></a>
  <a href="docs/POLICIES.md"><img src="https://img.shields.io/badge/rust-1.89.0%2B-93450a.svg?style=for-the-badge&logo=rust" alt="Rust 1.89.0+" height="28" /></a>
</p>

<p align="center">
  <img src="https://cloudcdn.pro/agtmls/v1/images/ecosystem-architecture-v1.svg" alt="AgtMLS Eight-Repository Lockstep Ecosystem Architecture" width="100%" />
</p>

---

## Contents

**Getting started**

- [Install](#install): `cargo install agtmls-lsp`, VS Code extension, Neovim `lspconfig`
- [Requirements](#requirements): toolchain floor, platforms
- [Quick Start](#quick-start): connect your editor and set `AGTMLS_SPEC` for live diagnostics

**The agtmls-lsp ecosystem**

- [The agtmls-lsp ecosystem](#the-agtmls-lsp-ecosystem): all eight lockstep AgtMLS repositories

**Library reference**

- [Capabilities at a glance](#capabilities-at-a-glance): the current surface by theme
- [Ecosystem comparison](#ecosystem-comparison): short matrix; full table at [`docs/COMPARISON.md`](docs/COMPARISON.md)
- [Benchmarks](#benchmarks): performance budgets and measurement policy
- [Features](#features): core design, contracts and guarantees
- [Configuration](#configuration): options, inputs and environment variables
- [Examples](#examples): runnable examples and fixtures

**Operational**

- [When not to use agtmls-lsp](#when-not-to-use-agtmls-lsp): explicit boundaries and non-goals
- [Development](#development): local commands, tests and CI gates
- [Security](#security): vulnerability reporting, boundaries and supply-chain controls
- [Documentation](#documentation): reference docs and shared implementation plan
- [Stability guarantees](#stability-guarantees): SemVer axis, output stability and toolchain floor
- [License](#license)

---

## Install

### CLI / Language Server

```bash
cargo install agtmls-lsp
```

Cargo cannot install the manual page. In a clone, `make install` puts the
server and `man agtmls-lsp` under `/usr/local`, or under `PREFIX`.

### VS Code

The thin extension in [`editors/vscode`](editors/vscode) spawns `agtmls-lsp`
without reimplementing any rules or severity logic.

### Neovim

```lua
require('lspconfig.configs').agtmls = {
  default_config = {
    cmd = { 'agtmls-lsp' },
    filetypes = { 'markdown' },
    root_dir = require('lspconfig.util').root_pattern('SKILL.md', '.git'),
  },
}
require('lspconfig').agtmls.setup {}
```

---

## Requirements

- **Rust 1.89.0+** to install from crates.io or build from source.
- **`AGTMLS_SPEC`** pointing to an `agtmls-spec` checkout for live rule diagnostics.

---

## Quick Start

```bash
export AGTMLS_SPEC=/path/to/agtmls-spec
agtmls-lsp   # communicates via Content-Length framed JSON-RPC over stdio
```

Without `AGTMLS_SPEC`, completion and code actions still work, and the server
publishes an explicit warning rather than an empty diagnostic list (unchecked
is never reported as clean).

---

## The agtmls-lsp ecosystem

`agtmls-lsp` embeds `agtmls-core` (`=0.0.36`) so every diagnostic in your editor matches `agtmls audit` and `agtmls-action` in CI.

| Component | Purpose | Use case |
| :--- | :--- | :--- |
| [`agtmls`](https://github.com/sebastienrousseau/agtmls) | The registry, CLI and reference implementation (Python) | Install, verify and audit skills |
| [`agtmls-spec`](https://github.com/sebastienrousseau/agtmls-spec) | Normative documents, rules as data, schemas, conformance corpus | Implement a conforming tool |
| [`agtmls-core`](https://github.com/sebastienrousseau/agtmls-core) | Rust engine: digest, rules, analyzers, lockfile | Embed verification in a Rust tool |
| [`agtmls-wasm`](https://github.com/sebastienrousseau/agtmls-wasm) | `@sebastienrousseau/agtmls-wasm`, the engine compiled to WebAssembly | Run the analyzer in Node or a browser |
| [`agtmls-action`](https://github.com/sebastienrousseau/agtmls-action) | GitHub Action emitting SARIF to code scanning | Audit skills in pull requests |
| [`agtmls-mcp`](https://github.com/sebastienrousseau/agtmls-mcp) | Model Context Protocol server over stdio | Give an agent registry tools and resources |
| [`agtmls-lsp`](https://github.com/sebastienrousseau/agtmls-lsp) | Language server: diagnostics, frontmatter completion, code actions | Author skills in an editor |
| [`agtmls-scorecard`](https://github.com/sebastienrousseau/agtmls-scorecard) | Automated rubric scorer against `agtmls/docs/SCORECARD.md` | Gate repository quality in CI |

---

## Capabilities at a glance

| Area | Capability | Status |
| :--- | :--- | :--- |
| Live diagnostics | All 57 `agtmls-spec` rules with rule IDs and documentation links | Shipped |
| Completion | Frontmatter keys and `allowed-tools` values annotated with capability cost | Shipped |
| Safe code actions | Strip invisible Unicode, narrow `allowed-tools`, scaffold review-gated `metadata.json` | Shipped |
| Document symbols | Heading outline for `SKILL.md` navigation | Shipped |

---

## Ecosystem comparison

`agtmls-lsp` brings exact CI parity directly into the editor and refuses to offer quick-fixes that silently weaken `safety_policy`.

| Capability | `agtmls-lsp` | Generic Markdown LSPs |
| :--- | :---: | :---: |
| Skill frontmatter & capability completion | Yes | No |
| Invisible Unicode & injection diagnostics | Yes (57 rules) | No |
| Safe-direction-only quick fixes | Yes | No |

See [`docs/COMPARISON.md`](docs/COMPARISON.md) for the complete family matrix.

---

## Benchmarks

Full document sync over small skill files completes in under 5 ms locally; framing enforces strict body-length caps to prevent unbounded allocations.

---

## Features

### Safe-direction-only code actions

- **Remove invisible characters:** one keystroke on `AGT-STEG-001`.
- **Narrow `allowed-tools`:** removes frontmatter grants that exceed `safety_policy` (`AGT-CAP-001`).
- **Create `metadata.json`:** scaffolds a review-gated policy template.

There is deliberately **no action that widens a safety policy** to match a
frontmatter grant.

### Design

`Content-Length`-framed JSON-RPC over stdio. All handler logic lives in the
library crate so `cargo test` covers both armed and unarmed server states.

---

## Configuration

| Variable | Effect |
| :--- | :--- |
| `AGTMLS_SPEC` | Path to an `agtmls-spec` checkout providing the 57 TOML security rules |

---

## Examples

- [`tests/framing.rs`](tests/framing.rs): header, UTF-8, and length-cap framing tests
- [`tests/server.rs`](tests/server.rs): live diagnostics, completion, and safe-direction code action tests

---

## When not to use agtmls-lsp

- **CI gating.** Use `agtmls-action` or `agtmls audit --all --strict` for repository-wide CI enforcement.
- **Agent runtime tool serving.** Use `agtmls-mcp` or `agtmls serve-mcp` for MCP clients.

---

## Development

```bash
cargo fmt --all --check
cargo clippy --all-targets --all-features -- -D warnings
AGTMLS_SPEC=../agtmls-spec cargo test --all-features
```

---

## Security

Offline stdio transport with `#![forbid(unsafe_code)]`, strict JSON-RPC frame length caps, and safe-direction-only code actions. Releases emit CycloneDX SBOMs and Sigstore build attestations under `harden-runner` `egress-policy: block`.

Report vulnerabilities according to [`SECURITY.md`](SECURITY.md).

---

## Documentation

| Document | Purpose |
| :--- | :--- |
| [`editors/vscode/`](editors/vscode/) | VS Code extension wrapper |
| [`tests/`](tests/) | Framing and server protocol tests |
| [`DEVELOPMENT.md`](DEVELOPMENT.md) | Toolchain setup and local CI reproduction |
| [`docs/POLICIES.md`](docs/POLICIES.md) | Toolchain floor, dependency and support policies |
| [`docs/COMPARISON.md`](docs/COMPARISON.md) | Ecosystem comparison context |
| [`AGENTS.md`](AGENTS.md) | Invariants for AI-assisted contributors |
| [`SECURITY.md`](SECURITY.md) | Private disclosure policy and trust boundaries |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Pull request and commit signing guidelines |
| [`CHANGELOG.md`](CHANGELOG.md) | Per-release history |
| [`agtmls/docs/IMPLEMENTATION-PLAN.md`](https://github.com/sebastienrousseau/agtmls/blob/main/docs/IMPLEMENTATION-PLAN.md) | Shared family roadmap and scored audit |

---

## Stability guarantees

- **SemVer axis:** strict `0.0.x` lockstep with `agtmls-core` (`=0.0.36`) and the VS Code extension.
- **MSRV policy:** Rust `1.89.0` floor proven in CI.

---

## License

Dual-licensed under the **Apache License, Version 2.0** and the **MIT License**,
at your option:

- [Apache License, Version 2.0](LICENSE-APACHE)
- [MIT License](LICENSE-MIT)

<p align="right"><a href="#contents">Back to Top</a></p>
