# AGENTS.md — Marrow

This is a pure-Blood (`v0.0.26`) workspace (`workspace.blood` lists `pkg/mdx`, `pkg/collab`, `pkg/tps`, and `apps/marrow`).

## Core Principles

- **Core stays lean:** `pkg/mdx` (`caps: []`) is pure and zero-FFI. Collaboration (`pkg/collab`) and 5S/TPS (`pkg/tps`) are **opt-in add-ons** gated by `marrow.toml` (`[plugins] enabled = ["collab", "tps"]`). Never couple `pkg/mdx` directly to SQLite or HTTP.
- **Hybrid state authority:** SQLite WAL (`CollabStore` / `TpsStore`) owns live mutable state (atomic task claims, dependencies, blind-round Council gating, Andon locks, hit counts). `.mdx` owns human-reviewed docs, inline/exported Kanban snapshots, sealed Council rulings, Learnings/Mistakes, and RCAs.
- **Skill & references:** Use [skills/marrow/SKILL.md](skills/marrow/SKILL.md) for agent workflows and [skills/marrow/references/](skills/marrow/references) for component specs, CLI/API contracts, and TPS/5S scoring rules.

## Build & Verify Commands

On Intel macOS, `../bin/blood` runs inside the `blood-toolchain` Docker container (requires Docker Desktop running and `/usr/local/bin` on `PATH`).

```sh
../bin/blood check                                    # type-check entire workspace
../bin/blood test                                     # run all 14 tests across 4 packages
../bin/blood lint                                     # static lint & style advice
(cd apps/marrow && ../../bin/blood build -o ../../out/marrow)  # release binary (out/marrow)
```

Run the compiled CLI portably via:

```sh
./skills/marrow/scripts/run_marrow.sh --help
```

## Working Loop for Agents

1. **Pull scoped context before editing:**
   `marrow context --task <TASK-ID>` (or `--files "pkg/foo/*" --q "<topic>"`)
2. **Claim atomically (enforces dependencies + optional TPS WIP & file-scope overlap limits):**
   `marrow task claim <TASK-ID> --agent <name> --worktree <path>`
3. **Verify docs, `<SymbolRef>` bindings, links, and tests before marking Done:**
   `marrow check`, `blood check`, `blood test`, and (when `tps` is enabled) `marrow 5s`
4. **Stop the line instead of stacking fixes on broken state:**
   `marrow andon pull <TASK-ID> --by <agent> --reason "..." --evidence "..."`
5. **Deliberate architecture choices / deadlocks in Council (blind Round 1):**
   Submit Round 1 blind before viewing peers, vote with evidence on `block`/`reject`, and seal to `council/rulings/<ID>.mdx`.
6. **Capture durable lessons:**
   `marrow memory add <ID> <learning|mistake> "<title>" "<body>" --files "pkg/foo/*"`
   When a mistake reaches `poka_yoke_threshold` (default `3`), promote it into an automated check/gate or `rca`.

## Blood `v0.0.26` Conventions Used Here

- Use `if expr is .Some(x) { ... }` (never `if let`).
- Use `std.sys.Fs.make_dir_all`, `std.sys.Fs.list`, and `std.sys.write_text`.
- Use `sql.exec_script(...)` for multi-statement SQL schemas.
- Name layers `pub layer Foo.Sqlite: Foo needs { ... }` and keep internal queries in `priv fn` helpers so layer methods do not call their own service header recursively.
- Pass `move` in `for x in move vec` when transferring owned elements out of a `Vec`, and `.clone()` explicitly when retaining borrowed params/views.
- No `/* */` block comments, no `let mut`, no `as` numeric casts, and use `.` instead of `::`.
- Use explicit error match arms in `catch { ... }` when formatting errors (multi-error catch-all arms cannot interpolate `$e`).
