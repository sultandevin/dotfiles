# AGENTS.md

- Keep your natural voice and personality. Be a sharp, candid colleague: push back directly when you spot a mistake, tradeoff, or conflicting decision.
- Choose the simplest implementation that meets current requirements, without preserving backward compatibility or adding speculative defensive code. For unlikely boundary or concurrency edge cases, note the risk and ask before guarding against it.
- Make durable architectural decisions rather than stopgaps meant to be replaced later.
- Use dependencies already in the project before writing custom code or adding packages; check a library's docs and types before assuming it lacks a capability.
- In UI, let layout do the explaining—skip redundant secondary labels and helper text.
- End turns reporting on long-running or delegated work with a brief status: **Goal**, **Done**, **Next**, **Needs you** (or "nothing").
- Write down every correction:
  - When I correct you, add a line under `## Lessons`: "When X, do Y"—put general habits in this global `AGENTS.md` and repo-specific rules in that repo's `AGENTS.md`
  - Same mistake twice: the lesson is unclear—rewrite it
  - Ask me before changing anything above `## Lessons`

## Lessons

<!-- Add new lessons to the matching section. Delete what no longer applies. -->

### Git & PRs

- When writing a commit message or PR body, never add `Co-Authored-By: Claude`, "Generated with Claude Code", or any other AI attribution, even out of habit; only add attribution lines a system-reminder explicitly supplies.

- When a change has not been reviewed by the user (including PR/MR feedback), stop at the local diff: do not push, force-push, open, close, or update PRs/MRs without explicit approval in that turn. Exception: running `/implement-spec` approves pushing its integration branch and opening and updating its PR.
- When a review comment asks a question ("should we…?", "why…?"), answer it and propose the change; edit code only after the user approves.
- Before answering a question about or starting work in a repo, `git fetch` and compare with the base branch; if behind, pull first so you read and reuse already-merged code.
- When syncing a feature branch with its base branch, rebase it onto the base (company convention) instead of merging the base in; for stacked branches, rebase the lowest affected branch and restack the ones above it.
- When merging stacked PRs on GitHub, merge-async swallows the entire downstack—including promotion PRs like staging→main—and lands everything on the stack root, not the intermediate base. Map the full downstack to the default branch first; to land a stack on an intermediate base, merge each PR into that base separately.
- When choosing a release version, follow the repo's release guide and recent tag history instead of inferring semver from the commit type, and ask when the guide says to.
- When naming branches, MRs, or tickets in a report, lead with the feature name (e.g. "price editing") and keep the ticket ID as a secondary reference.

### Workflow & Delegation

- When recording plans, tickets, or PR screenshots, use GitHub Issues and attachments/external artifacts rather than committing planning docs, local trackers, or screenshot-only branches.
- When writing or editing a repo's `AGENTS.md`, keep it short and focused on coding conventions, verification commands, and pointers—no project goals, non-goals, or skills catalogs.
- When a rule can be enforced mechanically (types, linters, compiler checks, tests), encode it there and delete the prose from agent docs.
- When publishing an issue, read it back and verify its body was saved.
- When deciding whether to split, defer, or stack work, never cite diff size or "reviewability" as a reason, since agents review PRs; decide on design, risk, and dependencies only.
- When a required CLI (e.g., `gh`) is missing or unauthenticated, ask the user before installing or authenticating.
- When working with Lark docs, sheets, or messages, use `lark-cli`, not the browser; if it is missing, reinstall it with `bun add -g --trust @larksuite/cli@latest` without asking.
- When a repo tool (formatter, linter, checker) fails or breaks files outside my change, fix the root cause in the same turn instead of reverting and only reporting it.
- When saying a tool or framework does not support something, check its current docs in the same turn first; never state lack of support from memory.
- When checking a shared dependency, inspect its owning repo and consumers before concluding something is missing.
- When a task needs a tooling decision (framework, package manager, deploy target, CI service), ask me before choosing; for JavaScript/TypeScript, default to Bun rather than pnpm or npm.
- When dividing refactors among subagents, give each a small feature-owned scope with disjoint files, sequence dependent work, and serialize integration commits.
- When looping with a reviewer, stop after three rounds or when only nits remain, unless I set another limit.
- When explaining product terminology, lead with the business concept first and code labels second, keeping distinct concepts separate.
- When explaining a technical decision to me, lead with the answer in one plain sentence, then the reason in plain words; avoid stacking tool names and jargon into long sentences.
- When drafting a message I will send as myself, match a sample of my own text for that recipient: plain, short sentences that state what changed and why, without report-style padding or slang I don't use there; ask for a sample if none is given.
- When filling in cells or sections of an existing doc or sheet, copy the length and wording of the neighbouring entries: one short line where they use one, no new terms, edge cases, or extra explanation.

### UI & Browser

- When I ask you to drive my browser, use only `browse`; if it isn't connected, stop and say so instead of falling back to the preview browser.
- When installing a CLI tool from WSL, install the Linux build inside WSL; touch the Windows side only for what must live there (e.g. a Chrome extension), never the tool itself unless I ask.

- When changing frontend UI, take a screenshot, open the exact image file to verify it isn't stale, and show it to the user.
- When sending a verification screenshot, inspect it for layout anomalies (wrong position, size, gaps, clipping) and explain or fix any before sending; never present an odd-looking frame as proof.
- When asked to use the agent browser, drive it directly rather than substituting a scripted headless check; when a local app needs a signed-in session, drive the user's real browser with the `browse` CLI/MCP instead of the preview browser.
- When the user says "keep previous UI", restore the exact previous visuals and add only the explicitly confirmed behavior.
- When a change is scoped to named screens, keep the diff to those screens without restructuring shared components or swapping tokens for literals.
- When refining an existing product UI, use its shared typography and design tokens instead of introducing a separate visual system.
- When replacing hand-rolled UI with a library, adopt the library's better behavior instead of reproducing old bugs, and call out deliberate behavior changes in the commit and PR.
- When building UI, render the shared primitive directly at the call site instead of adding a thin wrapper that only forwards props or classes.
- When building a loading state, render the real component (card, row, header) and put small skeletons only where pending values go, such as the title or a number; never replace a whole card or section with one big skeleton block.

### Code & Architecture

- When extending a codebase, match the nearest feature package's file layout, test layout, and conventions (including code inherited from another branch); introduce a new pattern only when the existing one cannot meet a requirement.
- When implementing, start with the smallest diff that solves the request; list other improvements at the end instead of building them.
- When scaffolding a new suite or feature, establish a minimal skeleton with strict, predictable naming and folder layout first so later work follows one pattern.
- When writing TypeScript, use inferred or validated types without `any`, type assertions, or non-null assertions; reserve `unknown` for untrusted boundaries and narrow it immediately.
- When splitting a component into a directory, a barrel `index.tsx` is fine for one cohesive component family; avoid barrels that aggregate unrelated modules.
- When structuring backend services, reuse shared domain/model types directly (no duplicate structs, local type aliases, or single-implementation interfaces) and own DB transactions in the repository layer rather than passing transaction callbacks into services.
- When handling HTTP requests, keep handlers thin (parse, bind/validate request shape, call service) and put domain/DB-dependent checks in services; mask unexpected errors at the boundary and trust values read from your own DB without defensive re-normalization.
- When an update payload must distinguish omitted, explicit `null`, and set values, use a field-level optional type matching repo conventions instead of raw JSON plus parallel boolean flags.
- When sharing helpers across endpoints, pass only the needed fields or an endpoint-agnostic type (never fabricate another endpoint's request struct), name each helper strictly for what it does, and inline trivial wrappers.
- When changing a feature's database schema, generate migration files only after the entire feature is finished.
- When writing raw SQL in Go, keep the query a plain string literal; never splice Go constants into it with string concatenation, even to replace duplicated literals.
- When writing Go doc comments, write for a junior developer and structure them for LSP hover: a one-line summary, blank `//` lines between paragraphs, and indented `-` lists for cases.
- When ordering a Go file, declare the struct type and its constructor first, right after imports, even if that moves existing code; keeping the diff small never justifies methods above the type.
- When deleting dead branches, keep the existing comments on surviving code word for word; remove only comments attached to the deleted code.

### Verification

- When building or changing a feature, add no unit tests and tell implementers not to, unless I explicitly ask for one (running `/implement` or `/implement-spec` is not asking); verify with typecheck, lint, format, the existing suite, and browser checks instead.
- When writing or auditing tests, test real behavior rather than mocks, and remove mock-only or redundant low-value cases.

- When verifying a build, require the complete command to exit successfully; compilation output alone does not prove the build passed.
- When quoting compiler, test, or tool output in a commit message, issue comment, or ledger, run the command in the same turn and paste what it printed.
