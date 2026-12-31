<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Development Guide

Single entry point for working on `agtmls-lsp`: toolchain setup, local CI gate
reproduction, repository layout, and lockstep release flow.

## Toolchain

| Tool | Version | Purpose |
| :--- | :--- | :--- |
| Rust | 1.89.0+ | Builds and tests `agtmls-lsp` |
| Node.js | 20+ | Optional: builds `editors/vscode` client wrapper |

## Everyday Commands

```console
cargo fmt --all --check
cargo clippy --all-targets --all-features -- -D warnings
AGTMLS_SPEC=../agtmls-spec cargo test --all-features
RUSTDOCFLAGS='-D warnings' cargo doc --no-deps
make man-check    # installs into target/stage and checks the manual page
```

## Layout

- `src/`: LSP framing, diagnostics, completions, document symbols and safe code actions.
- `tests/`: Framing and server protocol suites.
- `editors/vscode/`: Thin VS Code launcher.

## Lockstep Release Model

`agtmls-lsp` releases in lockstep with all eight AgtMLS family repositories on the
`0.0.x` patch line (`v0.0.1` -> `v0.0.999` -> `v0.1.0`). Commits and release
tags are signed with keys in `KEYS.asc`. See
[`agtmls/docs/IMPLEMENTATION-PLAN.md`](https://github.com/sebastienrousseau/agtmls/blob/main/docs/IMPLEMENTATION-PLAN.md)
for the shared family roadmap and audit scorecard.
