# Marrow TPS & 5S Add-On Reference

Enabled when `"tps"` is listed under `[plugins] enabled` in `marrow.toml`.
All tables (`andon_events`, `rca_records`, `five_s_audits`) live cleanly inside
`pkg/tps` and hook onto `marrow.collab` only when enabled.

## Configuration (`[plugins.tps]`)

| Key | Default | Effect |
| --- | --- | --- |
| `wip_limit_per_agent` | `2` | Max concurrent `in_progress` / `review` cards per owner |
| `wip_limit_in_progress` | `6` | Max global `in_progress` / `review` cards across board |
| `poka_yoke_threshold` | `3` | Active mistake `hits` count that triggers Poka-Yoke queue & `Shitsuke` deduction |
| `five_s_min_score` | `85` | Passing score threshold (`marrow 5s` exits `1` below this) |

## 1. 5S Hygiene Audit (`marrow 5s`)

Total score is **100** (`20` points per pillar):

| Pillar | What It Checks | Penalty |
| --- | --- | --- |
| **Seiri (Sort)** | Dead/drifted `<SymbolRef>` bindings across docs | `-5` each (max `-15`) |
| **Seiton (Set in Order)** | Active (non-`done`) Kanban cards with empty `files` scope | `-3` each (max `-12`) |
| **Seiso (Shine)** | Broken internal `/docs/*` links & active Andon stops | Links `-4` (max `-14`); Andons `-5` (max `-15`, floored at `0`) |
| **Seiketsu (Standardize)** | Active (non-`done`) Kanban cards missing automated `gates` | `-3` each (max `-12`) |
| **Shitsuke (Sustain)** | Active `mistake` entries with `hits >= poka_yoke_threshold` | `-5` each (max `-15`) |

## 2. WIP Limits & File-Scope Overlap Blocking

Runs automatically on `marrow task claim` when `"tps"` is enabled:
1. **File-scope overlap check:** Blocks if any active (`in_progress`/`review`)
   card has an exact match or glob overlap with the target card's `files`.
2. **Global WIP cap:** Blocks if `active_count >= wip_limit_in_progress`.
3. **Per-agent WIP cap:** Blocks if `owner_active_count >= wip_limit_per_agent`.

## 3. Andon Cord (`marrow andon`)

```sh
marrow andon pull <task-id> --by <actor> --reason <text> [--severity high] [--evidence E]
marrow andon resolve <id> --by <actor> --resolution <text>
marrow andon list
```

- `pull` marks `andon_frozen = true` on the target task (blocking `claim` and
  forward `move`), logs the event in `andon_events`, and posts an alert to chat
  channel `#andon`.
- `resolve` clears `andon_frozen = false` and records `resolution` and
  `resolved_at`.

## 4. Root-Cause Analysis — 5 Whys / Fishbone / A3 (`marrow rca`)

```sh
marrow rca add <id> <title> \
  --why "Symptom|Immediate cause|Root cause" \
  --fishbone "Context / Memory:Outdated snippet" \
  --fix "Enable SymbolRef check,Add gate" \
  [--trigger andon:TASK-01] \
  [--out memory/rca/<id>.mdx]
marrow rca list
```

Emits clean `.mdx`:

```mdx
---
rca_id: "RCA-01"
trigger: "manual"
severity: "high"
status: "open"
---

<RootCause id="RCA-01" title="Doc mut drift">
  <Fishbone category="Context / Memory" cause="Outdated snippet" />

  <FiveWhys>
    <Why n={1}>Build failed</Why>
    <Why n={2}>Snippet missed mut</Why>
    <Why n={3}>No SymbolRef check</Why>
  </FiveWhys>

  <Countermeasures>
    - Enable SymbolRef check
  </Countermeasures>
</RootCause>
```

Common Fishbone categories: `Spec / Docs`, `Tooling / Gates`,
`Context / Memory`, `Code / Types`, `Agent / Workflow`, `Environment`.

## 5. Kaizen PDCA Digest (`marrow kaizen`)

Returns JSON `KaizenDigest`:

```json
{
  "total_tasks": 1,
  "done_tasks": 0,
  "verified_done_pct": 100,
  "total_bounces": 0,
  "active_andons": 0,
  "total_andons": 1,
  "open_rcas": 1,
  "poka_yoke_candidates": [
    {
      "memory_id": "M-01",
      "title": "Missing mut",
      "hits": 3,
      "severity": "medium",
      "applies_to": ["docs/*"],
      "suggested_rule": "Promote 'Missing mut' into automated gate or marrow check rule"
    }
  ],
  "latest_5s_score": 95,
  "top_wastes": [
    "1 recurring mistake(s) ready for Poka-Yoke automation",
    "1 open Root-Cause Analysis item(s) awaiting verification"
  ]
}
```

## Proportional Rigor Rule

Avoid process bloat by matching ceremony to severity:

| Event | Action |
| --- | --- |
| Single typo / 1st test fail | Fix directly (no RCA, no Council) |
| Repeat failure (`hits >= 2`) or Andon pull | Open lightweight **5 Whys + Fishbone RCA** |
| Recurring mistake (`hits >= poka_yoke_threshold`) | Graduate into an automated **Poka-Yoke** check/gate |
| Architecture choice / deadlock / cross-module impact | Escalate to **Agent Council** (blind Round 1 → vote → seal) |
