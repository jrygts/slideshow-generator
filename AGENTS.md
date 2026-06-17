# SlideSmith — Agent Guidelines

## Workspace Model

Grok Build is **workspace-scoped**. This Rails repo (`~/code/slidesmith`) is the workspace. File access is restricted to this directory tree — external context must be brought in via symlinks.

A symlinked second brain lives at:

```
context/second-brain/   →  ~/Documents/Obsidian Vault/
```

The product spec is also linked at the project root:

```
SlideSmith.md   →  context/second-brain/01 Projects/SlideSmith.md
```

If symlinks are missing, recreate them:

```bash
cd ~/code/slidesmith
mkdir -p context
ln -sfn "$HOME/Documents/Obsidian Vault" context/second-brain
ln -sfn "context/second-brain/01 Projects/SlideSmith.md" SlideSmith.md
```

---

## How to Use the Second Brain

**Before making product, scope, or architecture decisions**, consult the second brain. It is the source of truth for planning, specs, and accumulated context — not the codebase alone.

### Key paths

| What | Path |
|------|------|
| **Product spec (read first)** | `SlideSmith.md` or `context/second-brain/01 Projects/SlideSmith.md` |
| All active projects | `context/second-brain/01 Projects/` |
| Ongoing areas (web dev, infra, etc.) | `context/second-brain/02 Areas/` |
| Reference material | `context/second-brain/03 Resources/` |
| Archived ideas | `context/second-brain/04 Archive/` |
| Unprocessed notes | `context/second-brain/00 Inbox/` |

### Referencing in prompts

Use `@` syntax to pull files into context:

```
@SlideSmith.md
@context/second-brain/01 Projects/SlideSmith.md
@context/second-brain/02 Areas/Web Dev/Behavior log.md
```

### When to consult the second brain

- Starting a new feature or changing scope → read `SlideSmith.md`
- Unclear on product philosophy or MVP boundaries → read `SlideSmith.md` sections 4–5
- Updating the spec after a product decision → edit via `SlideSmith.md` (writes through to Obsidian)
- Need broader personal context (finances, infra, other projects) → search `context/second-brain/`

### When to stay in the codebase

- Implementing already-spec'd features
- Bug fixes, tests, UI polish
- Refactors that don't change product scope

---

## Project Overview

SlideSmith is a Rails SaaS for mass-producing TikTok slideshows. **Shipping a useful product beats writing perfect code.** Ruthlessly cut to MVP.

**Philosophy (from spec):**
- MVP first: bulk text generation → curation → Postbridge send
- Defer slide rendering and image sourcing to Phase 2
- BYOK for OpenAI (user supplies API key)
- Validate with real users fast

---

## Tech Stack

- Ruby on Rails 8.1
- Hotwire (Turbo + Stimulus)
- Tailwind CSS (Liquid Glass + TikTok palette)
- SQLite (dev/test)
- Devise, Solid Queue, ruby-openai, Kamal

## Codebase Layout

```
app/
├── controllers/          # slideshows, settings, home
├── models/               # User, Slideshow
├── jobs/                 # GenerateSlideshowJob
├── services/slidesmith/  # business logic + prompts
├── views/                # Hotwire + Tailwind ERB
└── javascript/controllers/
```

Put business logic in `app/services/slidesmith/`, not controllers.

## Development Commands

```bash
bin/setup          # Initial setup
bin/dev            # Rails + Tailwind watcher
bin/rails test     # Test suite
bin/rubocop        # Lint
bin/brakeman       # Security scan
```

## MVP Gaps (not yet built)

- Bulk generation (batches of 10–50 variants)
- Keep/Discard curation flow
- Postbridge integration
- Encrypted API key storage
- Switch from OpenRouter to OpenAI

Do not expand beyond Phase 1 MVP unless explicitly asked. Check `SlideSmith.md` for phase boundaries before building.
