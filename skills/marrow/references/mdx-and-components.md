# Marrow MDX, Directives, Components & Configuration Reference

## `marrow.toml` Configuration

```toml
[site]
title = "Marrow Docs"
version = "0.1.0"
url = "http://127.0.0.1:3000"
docs_dir = "docs"
out_dir = "dist"
db_path = ".marrow/marrow.db"

[plugins]
# Omit "collab" or "tps" (or both) for a pure docs-only site.
enabled = ["collab", "tps"]

[plugins.tps]
wip_limit_per_agent = 2
wip_limit_in_progress = 6
poka_yoke_threshold = 3
five_s_min_score = 85
```

Default behavior when `marrow.toml` is missing: `title = "Marrow Docs"`,
`docs_dir = "docs"`, `out_dir = "dist"`, `db_path = ".marrow/marrow.db"`,
`plugins = ["collab", "tps"]`.

## Frontmatter, Imports, Exports & Context Interpolation

- **YAML-subset frontmatter (`--- ... ---`):** scalars, quoted strings,
  inline lists (`tags: ["ui", "glass"]`), and block lists (`- item`).
  Special keys read by Marrow: `title`, `description`, `sidebar_position`.
- **Imports & exports:**
  - `import PartialName from "./_partial.mdx"` (parsed into `doc.imports`).
  - `export const key = value` (parsed into `doc.exports`).
- **Context interpolation** (skipped inside fenced and inline code):
  - `{frontMatter.<key>}`
  - `{site.title}` / `{siteConfig.title}`
  - `{site.version}` / `{siteConfig.version}`
- **JSX comments:** `{/* ... */}` stripped cleanly before Markdown compilation.
- **Custom partials:** `PartialDef { name, body }` expands `{props.<name>}` and
  `{children}`.

## Fenced Code Blocks & Directives

### Code Fence Info String

```markdown
```blood title="src/main.blood" {2,4-6} showLineNumbers check
pub fn main() -> u8 {
    return 0
}
```
```

| Token | Effect |
| --- | --- |
| `<lang>` | Build-time syntax highlighting (`blood`, `rust`, `js`, `ts`, `jsx`, `tsx`, `sh`, `bash`, `zsh`, `toml`, `yaml`, etc.) |
| `title="..."` | Renders filename/label header bar |
| `{2,4-6}` | Highlights single lines and ranges (max span 200) |
| `showLineNumbers` | Renders line-number gutter |
| `check` | Renders `checked` badge in header |
| `mermaid` | Emits styled `.mw-mermaid` diagram block (`data-mermaid`) |

### Container Directives (`:::`)

- `:::note`, `:::tip[Title]`, `:::info`, `:::warning`, `:::caution`, `:::danger`
- `:::details[Click to expand]` — renders native `<details>` disclosure
- Directives support nested directives and full Markdown/MDX inside.

## Built-In JSX Component Registry

### Core (Always Enabled)

| Tag | Key Props | Notes |
| --- | --- | --- |
| `<Tabs>` / `<TabItem>` | `groupId` / `value`, `label`, `default` | Interactive client-side tab bar |
| `<Details>` | `summary`, `open` | Collapsible `<details>` section |
| `<Steps>` / `<Step>` | `title` | Numbered vertical step list |
| `<CardGrid>` / `<FeatureCard>` | `cols` / `title`, `href`, `badge` | Responsive card grid (`cols="3"`) |
| `<Badge>` | `text`, `tone` (`neutral`, `ok`, `warn`, `danger`, `brass`, `accent`) | Inline badge |
| `<Callout>` / `<Alert>` | `type`, `title` | Admonition alias |
| `<CodeGroup>` | — | Groups related code blocks |
| `<Kbd>` | — | Keyboard shortcut badge |
| `<SymbolRef>` | `file` *(req)*, `symbol` *(req)*, `params` *(opt int)* | Verified against real source file by `marrow check` |

### `collab` Add-On (`plugins.enabled` contains `"collab"`)

| Tag | Key Props |
| --- | --- |
| `<KanbanBoard>` | `id`, `gateMode` |
| `<Column>` | `id`, `title` |
| `<Card>` | `id`, `title`, `priority`, `owner`, `worktree`, `files={[...]}`, `gates={[...]}`, `dependsOn={[...]}` |
| `<ChatThread>` | `id`, `quorum` |
| `<Message>` | `id`, `agent`, `role`, `at` |
| `<Proposal>` | `id`, `by` |
| `<Vote>` | `agent`, `stance`, `proposal` |
| `<Consensus>` | `status` |
| `<CouncilRuling>` | `id`, `topic` |
| `<Decision>` | — |
| `<Tally>` | `approve`, `amend`, `reject`, `abstain` |
| `<Dissent>` | `seat` |
| `<ActionItems>` | — |
| `<Learning>` | `id`, `confidence`, `tags={[...]}`, `appliesTo={[...]}`, `verifiedBy`, `status` |
| `<Mistake>` | `id`, `severity`, `hits`, `agent`, `tags={[...]}`, `appliesTo={[...]}`, `symbol`, `status` |

### `tps` Add-On (`plugins.enabled` contains `"tps"`)

| Tag | Key Props |
| --- | --- |
| `<RootCause>` | `id`, `title` |
| `<FiveWhys>` / `<Why>` | `n` |
| `<Fishbone>` | `category`, `cause` |
| `<Countermeasures>` | — |
| `<KaizenReport>` | `period` |
| `<AndonBanner>` | `target` |
| `<FiveSBadge>` | `score` |

## Static Build Output (`marrow build`)

Writes into `<out_dir>/` (default `dist/`):
- `<slug>.html` for each `.md` / `.mdx` page (sidebar, article, right-hand TOC)
- `assets/marrow.css` and `assets/marrow.js` (theme toggle, tabs, copy button)
- `search-index.json` (`[{ slug, title, excerpt }]`)
- `sitemap.xml`
- `llms.txt`

## Diagnostic Codes (`marrow check`)

| Code | Severity | Meaning |
| --- | --- | --- |
| `UNCLOSED_TAG` | error | JSX opening tag has no matching `</Tag>` |
| `MAX_NESTING` | error | MDX nesting depth exceeded `6` |
| `SYMBOL_REF_PROPS` | error | `<SymbolRef>` missing `file` or `symbol` prop |
| `SYMBOL_FILE_MISSING` | error | Referenced source file does not exist |
| `SYMBOL_NOT_FOUND` | error | Symbol declaration not found in source file |
| `SYMBOL_DRIFT` | error | Declared fn parameter count differs from `params={N}` |
| `BROKEN_LINK` | error | Internal `/docs/<slug>` link does not match any page |
| `PLUGIN_DISABLED` | warning | Component belongs to a plugin disabled in `marrow.toml` |
| `UNKNOWN_COMPONENT` | warning | Tag is not registered in Core, `collab`, `tps`, or partials |

> Note: JSX-like tags written inside inline backticks (e.g. `` `<SymbolRef>` ``)
> or fenced code blocks are ignored by the JSX parser and produce no warnings.
