#!/bin/bash
#
# Transifex CLI Multi-Branch Demo
# ================================
# This script demonstrates how to manage multiple stable releases
# with divergent translations without freezing development.
#

set -e

# Load configuration
SCRIPT_DIR="$(dirname "$0")"
source "${SCRIPT_DIR}/config.sh"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Derived values
RESOURCE_SHORT="${RESOURCE_SLUG}"

print_header() {
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}  $1${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
}

print_step() {
    echo -e "${GREEN}▶ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

wait_for_user() {
    echo ""
    echo -e "${YELLOW}Press Enter to continue...${NC}"
    read -r
}

# Check if tx CLI is installed
check_tx_cli() {
    print_header "CHECKING PREREQUISITES"

    if ! command -v tx &> /dev/null; then
        echo -e "${RED}Error: Transifex CLI (tx) is not installed.${NC}"
        echo "Install it with: pip install transifex-client"
        echo "Or: brew install transifex-client"
        exit 1
    fi

    TX_VERSION=$(tx --version 2>&1 || echo "unknown")
    print_info "Transifex CLI version: $TX_VERSION"
    print_info "Resource ID: $RESOURCE_ID"
}

# Demo 1: Push to main (no branch - default behavior)
demo_push_main() {
    print_header "DEMO 1: PUSH TO MAIN (Development Branch)"

    print_info "This represents your main development branch."
    print_info "New strings are continuously added here."
    echo ""

    print_step "Command: tx push -s"
    echo ""
    echo "  This pushes the source file (locale/en.json) to the main resource."
    echo "  Translators can start working on these strings immediately."
    echo ""

    wait_for_user

    cd "$(dirname "$0")/.."
    print_step "Executing: tx push -s"
    tx push -s || print_warning "Push may have failed - check your TX_TOKEN"
}

# Demo 2: Create stable-v1 branch
demo_create_stable_v1() {
    print_header "DEMO 2: CREATE STABLE-V1 BRANCH"

    print_info "Scenario: You're releasing version 1.0 of your software."
    print_info "You want to freeze source strings for this release while"
    print_info "continuing development on main."
    echo ""

    print_step "Command: tx push -s --branch 'stable-v1' --base ''"
    echo ""
    echo "  --branch 'stable-v1'  : Creates a new branch named 'stable-v1'"
    echo "  --base ''             : Links it to the main resource (inherits translations)"
    echo ""
    echo "  This creates a NEW resource: stable-v1--cli_test"
    echo "  It inherits ALL existing translations from the main resource!"
    echo ""

    wait_for_user

    # Use the v1 source file
    cp locale/en_stable_v1.json locale/en.json

    print_step "Executing: tx push -s --branch 'stable-v1' --base ''"
    tx push -s --branch 'stable-v1' --base '' || print_warning "Push may have failed"

    # Restore main source
    git checkout locale/en.json 2>/dev/null || true
}

# Demo 3: Continue development on main
demo_continue_main_development() {
    print_header "DEMO 3: CONTINUE MAIN DEVELOPMENT"

    print_info "While stable-v1 is being translated, development continues."
    print_info "New strings are added to main without affecting stable-v1."
    echo ""

    print_step "Adding new strings to main..."
    echo ""

    # Show the difference
    echo "New strings in main (not in stable-v1):"
    echo "  - button.submit: 'Submit'"
    echo "  - course.enrolled: 'You are enrolled in this course'"
    echo ""

    print_step "Command: tx push -s"
    echo ""
    echo "  Pushes updated source to main. stable-v1 is NOT affected."
    echo ""

    wait_for_user

    print_step "Executing: tx push -s"
    tx push -s || print_warning "Push may have failed"
}

# Demo 4: Create stable-v2 branch
demo_create_stable_v2() {
    print_header "DEMO 4: CREATE STABLE-V2 BRANCH"

    print_info "Time for version 2.0 release!"
    print_info "This version has different strings than v1 AND main."
    echo ""

    print_step "Changes in stable-v2:"
    echo "  - Modified: app.welcome (different text)"
    echo "  - Modified: error.generic (improved message)"
    echo "  - Added: nav.profile"
    echo ""

    print_step "Command: tx push -s --branch 'stable-v2' --base ''"

    wait_for_user

    # Use the v2 source file
    cp locale/en_stable_v2.json locale/en.json

    print_step "Executing: tx push -s --branch 'stable-v2' --base ''"
    tx push -s --branch 'stable-v2' --base '' || print_warning "Push may have failed"

    # Restore main source
    git checkout locale/en.json 2>/dev/null || true
}

# Demo 5: Pull translations from branches
demo_pull_translations() {
    print_header "DEMO 5: PULL TRANSLATIONS FROM BRANCHES"

    print_info "Each branch can have different translation progress."
    print_info "Pull translations specific to each release."
    echo ""

    print_step "Pull from main:"
    echo "  tx pull -a"
    echo ""

    print_step "Pull from stable-v1:"
    echo "  tx pull -a --branch 'stable-v1'"
    echo ""

    print_step "Pull from stable-v2:"
    echo "  tx pull -a --branch 'stable-v2'"
    echo ""

    print_info "Use --minimum-perc to only pull if translation is above threshold:"
    echo "  tx pull -a --branch 'stable-v1' --minimum-perc 80"
    echo ""

    wait_for_user

    print_step "Executing: tx pull -a --branch 'stable-v1'"
    tx pull -a --branch 'stable-v1' || print_warning "Pull may have failed"
}

# Demo 6: Merge translations back
demo_merge_translations() {
    print_header "DEMO 6: MERGE TRANSLATIONS BACK"

    print_info "After a stable release is complete, merge translations back to main."
    print_info "This brings any branch-specific translations into the main resource."
    echo ""

    print_step "Command: tx merge --branch 'stable-v1' $RESOURCE_SHORT"
    echo ""
    echo "  Options for conflict resolution:"
    echo "  --conflict-resolution USE_HEAD  : Prefer branch translations"
    echo "  --conflict-resolution USE_BASE  : Prefer main translations"
    echo ""

    print_info "Example with conflict resolution:"
    echo "  tx merge --branch 'stable-v1' --conflict-resolution USE_HEAD $RESOURCE_SHORT"
    echo ""

    wait_for_user
}

# Demo 7: Git integration
demo_git_integration() {
    print_header "DEMO 7: GIT INTEGRATION (Auto Branch Detection)"

    print_info "The CLI can automatically detect your git branch!"
    print_info "Use --branch '' (empty string) for auto-detection."
    echo ""

    print_step "Workflow:"
    echo ""
    echo "  # Create and checkout a release branch in git"
    echo "  git checkout -b release/v3.0"
    echo ""
    echo "  # Push to Transifex - automatically uses 'release/v3.0' as branch name"
    echo "  tx push -s --branch '' --base ''"
    echo ""
    echo "  # Pull translations for current git branch"
    echo "  tx pull -a --branch ''"
    echo ""

    print_info "This enables seamless CI/CD integration!"
    echo ""

    wait_for_user
}

# Show summary
show_summary() {
    print_header "SUMMARY: MULTI-BRANCH WORKFLOW"

    echo "Resource Structure Created:"
    echo ""
    echo "  📁 Main Resource (development)"
    echo "  │   └── cli_test"
    echo "  │"
    echo "  ├── 📁 Branch: stable-v1"
    echo "  │   └── stable-v1--cli_test"
    echo "  │"
    echo "  └── 📁 Branch: stable-v2"
    echo "      └── stable-v2--cli_test"
    echo ""

    echo "Key Benefits:"
    echo "  ✅ No translation freeze during releases"
    echo "  ✅ Each stable version has independent translations"
    echo "  ✅ Main development continues uninterrupted"
    echo "  ✅ Translations can be merged back when ready"
    echo "  ✅ Git integration for automated workflows"
    echo ""

    echo "Quick Reference Commands:"
    echo ""
    echo "  # Push to branch (with base inheritance)"
    echo "  tx push -s --branch 'release-name' --base ''"
    echo ""
    echo "  # Pull from branch"
    echo "  tx pull -a --branch 'release-name'"
    echo ""
    echo "  # Merge branch back to main"
    echo "  tx merge --branch 'release-name' project.resource"
    echo ""
    echo "  # Auto-detect git branch"
    echo "  tx push -s --branch '' --base ''"
    echo ""
}

# Main execution
main() {
    print_header "TRANSIFEX CLI MULTI-BRANCH DEMO"

    echo "This demo shows how to manage multiple stable releases"
    echo "with divergent translations without freezing development."
    echo ""
    echo "Scenarios covered:"
    echo "  1. Push to main (development)"
    echo "  2. Create stable-v1 branch"
    echo "  3. Continue main development"
    echo "  4. Create stable-v2 branch"
    echo "  5. Pull translations from branches"
    echo "  6. Merge translations back"
    echo "  7. Git integration"
    echo ""

    check_tx_cli
    wait_for_user

    demo_push_main
    demo_create_stable_v1
    demo_continue_main_development
    demo_create_stable_v2
    demo_pull_translations
    demo_merge_translations
    demo_git_integration
    show_summary

    print_header "DEMO COMPLETE!"
    echo "Visit Transifex to see the created branches:"
    echo "${TX_URL}/${ORG}/${PROJECT}/content/"
}

# Run with specific demo or all
case "${1:-all}" in
    "main")
        check_tx_cli
        demo_push_main
        ;;
    "stable-v1")
        check_tx_cli
        demo_create_stable_v1
        ;;
    "stable-v2")
        check_tx_cli
        demo_create_stable_v2
        ;;
    "pull")
        check_tx_cli
        demo_pull_translations
        ;;
    "merge")
        check_tx_cli
        demo_merge_translations
        ;;
    "git")
        demo_git_integration
        ;;
    "summary")
        show_summary
        ;;
    "all"|*)
        main
        ;;
esac
