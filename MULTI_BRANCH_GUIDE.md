# Transifex CLI Multi-Branch Demo

## Recommended Demo Flow (For Presentations)

For the best demo experience, follow this sequence:

### Pre-Demo Setup (Do Before the Demo)
```bash
cd cli_multi_branch_demo

# 1. Update scripts/config.sh with your Transifex org, project, and resource
# 2. Update .tx/config with your resource ID

# 3. Push source to main
tx push -s

# 4. In Transifex UI: Add translations for 3-4 strings in Spanish
#    AND mark them as REVIEWED (click checkmark icon)
```

### Live Demo Script

| Step | Action | What to Show |
|------|--------|--------------|
| 1 | Show Transifex main resource | Point out reviewed strings (checkmark icons) |
| 2 | Run `tx push -s --branch 'stable-v1' --base ''` | Explain `--base ''` links to parent |
| 3 | Open branch in Transifex | **Key moment**: Show review status was inherited! |
| 4 | Check string history | Show "Origin: Branch Propagation" |
| 5 | Modify a string in branch | Demonstrate divergence protection |
| 6 | Run `tx pull -a --branch 'stable-v1'` | Show how to get translations locally |

### Interactive Demo Script
```bash
# Run the guided review status demo
./scripts/review_status_demo.sh
```

This script walks through each step with explanations and opens the relevant Transifex URLs automatically.

---

## Quick Start

```bash
# Navigate to demo directory
cd cli_multi_branch_demo

# Run interactive demo
./scripts/multi_branch_demo.sh

# Or run specific sections:
./scripts/multi_branch_demo.sh main      # Push to main
./scripts/multi_branch_demo.sh stable-v1 # Create stable-v1 branch
./scripts/multi_branch_demo.sh stable-v2 # Create stable-v2 branch
./scripts/multi_branch_demo.sh pull      # Pull translations
./scripts/multi_branch_demo.sh summary   # Show summary
```

## The Problem: Translation Freeze

Traditional workflow:
```
main branch → translations → release v1.0 → FREEZE TRANSLATIONS
                                           ↓
                           Wait for translations before v1.1 changes
```

**Issue**: Development must pause while waiting for translations to complete.

## The Solution: Branch-Based Localization

```
main branch ────────────────────────────────────────────→ (continuous development)
     │
     ├── stable-v1 branch → release v1.0 (independent translations)
     │
     └── stable-v2 branch → release v2.0 (independent translations)
```

**Benefit**: Each release has its own translation context, development never stops.

---

## Core Commands

### 1. Push to Main (Development)

```bash
tx push -s
```

Pushes source strings to the main Transifex resource. This is your active development baseline.

### 2. Create a Stable Branch

```bash
tx push -s --branch 'stable-v1' --base ''
```

| Flag | Purpose |
|------|---------|
| `--branch 'stable-v1'` | Creates branch named `stable-v1` |
| `--base ''` | Links to main resource (inherits translations!) |

**Result**: Creates `stable-v1--cli_test` resource that inherits all existing translations.

### 3. Pull Translations from Branch

```bash
# Pull from main
tx pull -a

# Pull from specific branch
tx pull -a --branch 'stable-v1'

# Only pull if 80%+ translated
tx pull -a --branch 'stable-v1' --minimum-perc 80
```

### 4. Merge Branch Back to Main

```bash
tx merge --branch 'stable-v1' your-project.your-resource
```

**Conflict Resolution Options**:
- `--conflict-resolution USE_HEAD` — Prefer branch translations
- `--conflict-resolution USE_BASE` — Prefer main translations

### 5. Git Auto-Detection

```bash
# Automatically detect current git branch
git checkout release/v3.0
tx push -s --branch '' --base ''  # Uses "release/v3.0" automatically

tx pull -a --branch ''  # Pulls for current git branch
```

---

## Resource Structure After Demo

```
Transifex Organization
└── your-project (Project)
    ├── your-resource (Main Resource)
    │   └── All languages
    │
    ├── stable-v1--your-resource (Branch Resource)
    │   └── v1.0 specific translations
    │
    └── stable-v2--your-resource (Branch Resource)
        └── v2.0 specific translations
```

---

## CI/CD Integration

See `.github/workflows/transifex-sync.yml` for a complete GitHub Actions example that:

1. **On push to main**: Pushes source strings to main resource
2. **On push to release/***: Creates/updates branch-specific resources
3. **On schedule (daily)**: Pulls latest translations for all branches
4. **On release publish**: Merges branch translations back to main

### Required Secrets

- `TX_TOKEN`: Your Transifex API token

---

## Real-World Workflow Example

### Release Cycle

```bash
# 1. Development continues on main
git checkout main
# ... make changes to source strings ...
tx push -s  # Push to main Transifex resource

# 2. Time to release v2.0 - create stable branch
git checkout -b stable-v2
tx push -s --branch 'stable-v2' --base ''

# 3. Translations can now happen in parallel:
#    - Translators work on stable-v2 for release
#    - Developers continue adding strings to main

# 4. When v2.0 translations are done, ship the release
tx pull -a --branch 'stable-v2' --minimum-perc 100
# ... build and release v2.0 ...

# 5. Merge v2.0 translations back to main
tx merge --branch 'stable-v2' --conflict-resolution USE_HEAD project.resource

# 6. Continue development...
git checkout main
# ... cycle repeats for v3.0 ...
```

### Hotfix Workflow

```bash
# Hotfix on stable-v1 (already released)
git checkout stable-v1
# ... fix critical bug, update one string ...
tx push -s --branch 'stable-v1'

# Pull just the strings that need translation
tx pull -a --branch 'stable-v1'
```

---

## Review Status Inheritance (Key Feature!)

When you create a branch with `--base ''`, Transifex automatically copies:
- ✅ All translations
- ✅ **Review status** (reviewed strings stay reviewed!)
- ✅ String metadata

### How It Works

```
┌─────────────────────────────────────────────────────────────────┐
│  PARENT (main)                    CHILD (branch)                │
│  ─────────────                    ──────────────                │
│                                                                 │
│  String: "Welcome"      ────────►  String: "Welcome"           │
│  Translation: "Bienvenu"────────►  Translation: "Bienvenu"     │
│  Status: REVIEWED      ────────►  Status: REVIEWED ✓           │
│                                                                 │
│  (Automatic propagation when Parent and Child are in sync)      │
└─────────────────────────────────────────────────────────────────┘
```

### Propagation Rules

| Condition | Translation Copied? | Review Status Copied? |
|-----------|--------------------|-----------------------|
| Parent & Child in sync | ✅ Yes | ✅ Yes |
| Child ahead of Parent | ❌ No | ❌ No |
| Child in conflict | ❌ No | ❌ No |

### Why This Matters

- **No re-review needed**: When you create a release branch, all reviewed translations are already reviewed
- **Faster releases**: Translators only review NEW or CHANGED strings
- **Quality preserved**: Review work from main carries forward automatically

### Verification in Transifex UI

After creating a branch, check the History tab of any string:
- **Origin**: "Branch Propagation"
- **Translator**: "transifex-bot"

---

## Benefits Summary

| Traditional Approach | Multi-Branch Approach |
|---------------------|----------------------|
| ❌ Translation freeze during releases | ✅ No freeze - parallel translation |
| ❌ Delays in development | ✅ Continuous development |
| ❌ Single source of truth | ✅ Version-specific translations |
| ❌ Complex manual management | ✅ Automated with `--branch` flag |
| ❌ Risk of translation overwrite | ✅ Isolated branch resources |

---

## Useful Flags Reference

| Flag | Description |
|------|-------------|
| `--branch NAME` | Target specific branch resource |
| `--branch ''` | Auto-detect from git |
| `--base ''` | Link to main resource (inherit translations) |
| `--workers N` | Parallel operations (max 30) |
| `--minimum-perc N` | Only pull if N% translated |
| `--use-git-timestamps` | Compare by git commit time |
| `--force` | Overwrite even if remote is newer |
| `--conflict-resolution` | USE_HEAD or USE_BASE for merge |
