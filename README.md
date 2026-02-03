# Transifex CLI Multi-Branch Workflow

This repository demonstrates how to use the Transifex CLI to manage translations across multiple release branches without freezing development.

## The Problem

Traditional localization workflows often require freezing development while translations complete:

```
main → translations → release v1.0 → FREEZE → wait for translations
```

This creates delays and blocks continuous delivery.

## The Solution

Transifex CLI branch support enables parallel translation workflows:

```
main ─────────────────────────────────────────→ (continuous development)
  │
  ├── stable-v1 → release v1.0 (independent translations)
  │
  └── stable-v2 → release v2.0 (independent translations)
```

Each release branch has its own translation context. Development never stops.

## Key Features Demonstrated

- **Branch creation with inheritance**: New branches inherit all existing translations
- **Review status propagation**: Reviewed strings stay reviewed in branches
- **Git integration**: Auto-detect branch names from your git workflow
- **Merge support**: Bring branch translations back to main when ready

## Quick Start

### Prerequisites

1. Install the [Transifex CLI](https://developers.transifex.com/docs/cli)
2. Set your API token: `export TX_TOKEN=your_token`

### Configuration

Before running the demo, update the configuration files with your Transifex details:

1. **Edit `scripts/config.sh`**:
   ```bash
   ORG="your-organization"      # Your Transifex organization slug
   PROJECT="your-project"       # Your Transifex project slug
   RESOURCE="your-resource"     # Your Transifex resource slug
   ```

2. **Edit `.tx/config`**:
   ```ini
   [o:your-organization:p:your-project:r:your-resource]
   ```

You can find these values in your Transifex project URL:
`https://www.transifex.com/YOUR-ORG/YOUR-PROJECT/YOUR-RESOURCE/`

### Run the Demo

```bash
# Interactive walkthrough
./scripts/multi_branch_demo.sh

# Or run specific commands
./scripts/quick_commands.sh push-main    # Push to main resource
./scripts/quick_commands.sh push-v1      # Create stable-v1 branch
./scripts/quick_commands.sh pull-v1      # Pull translations from v1
./scripts/quick_commands.sh merge-v1     # Merge v1 back to main
```

### Review Status Demo

To specifically see how review status is inherited:

```bash
./scripts/review_status_demo.sh
```

## Core Commands

| Action | Command |
|--------|---------|
| Push to main | `tx push -s` |
| Create branch (with inheritance) | `tx push -s --branch 'stable-v1' --base ''` |
| Pull from branch | `tx pull -a --branch 'stable-v1'` |
| Merge to main | `tx merge --branch 'stable-v1' project.resource` |
| Git auto-detect | `tx push -s --branch '' --base ''` |

## The `--base ''` Flag

When you use `--base ''`, the new branch inherits from the main resource:

- All existing translations are copied
- Review status is preserved
- String metadata is maintained

This means translators only need to work on new or changed strings.

## Documentation

- [Transifex CLI Documentation](https://developers.transifex.com/docs/cli)
- [Working with Branches](https://help.transifex.com/en/articles/6748185-working-with-branches)

## Repository Structure

```
.
├── .tx/config                           # Transifex configuration
├── .github/workflows/transifex-sync.yml # CI/CD pipeline example
├── locale/
│   ├── en.json                          # Main source file
│   ├── en_stable_v1.json                # v1 release source
│   └── en_stable_v2.json                # v2 release source
├── scripts/
│   ├── config.sh                        # Configuration (UPDATE THIS)
│   ├── multi_branch_demo.sh             # Full interactive demo
│   ├── review_status_demo.sh            # Review inheritance demo
│   └── quick_commands.sh                # Quick command runner
├── MULTI_BRANCH_GUIDE.md                # Detailed reference guide
└── README.md                            # This file
```

## License

This demo is provided for educational purposes.
