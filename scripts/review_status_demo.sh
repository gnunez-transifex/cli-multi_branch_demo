#!/bin/bash
#
# Transifex CLI Demo: Review Status Inheritance
# ==============================================
# This demo showcases how review status is automatically
# shared from Parent (main) to Child (branch) resources.
#

set -e

# Load configuration
SCRIPT_DIR="$(dirname "$0")"
source "${SCRIPT_DIR}/config.sh"

# Colors
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
NC='\033[0m'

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

print_action() {
    echo -e "${MAGENTA}  ⚡ $1${NC}"
}

print_info() {
    echo -e "${BLUE}  ℹ $1${NC}"
}

wait_for_user() {
    echo ""
    echo -e "${YELLOW}  Press Enter to continue...${NC}"
    read -r
}

open_url() {
    URL="$1"
    echo -e "${BLUE}  🔗 $URL${NC}"
    if command -v open &> /dev/null; then
        open "$URL" 2>/dev/null || true
    elif command -v xdg-open &> /dev/null; then
        xdg-open "$URL" 2>/dev/null || true
    fi
}

cd "$(dirname "$0")/.."

print_header "REVIEW STATUS INHERITANCE DEMO"

echo "This demo shows how Transifex automatically shares review status"
echo "from Parent (main) resources to Child (branch) resources."
echo ""
echo "Key Concept:"
echo "  • Review status flows: Parent → Child (one direction)"
echo "  • When branches are IN SYNC, status is copied automatically"
echo "  • When branches DIVERGE, status is NOT copied"
echo ""

wait_for_user

# ============================================
# STEP 1: Setup - Push to Main
# ============================================
print_header "STEP 1: PUSH SOURCE TO MAIN (Parent Resource)"

print_step "Push source strings to the main resource"
print_info "This establishes our Parent resource baseline"
echo ""

print_action "Executing: tx push -s"
tx push -s

echo ""
print_info "Main resource URL:"
open_url "${TX_URL}/${ORG}/${PROJECT}/content/"

wait_for_user

# ============================================
# STEP 2: Review strings in Transifex UI
# ============================================
print_header "STEP 2: REVIEW STRINGS IN TRANSIFEX (Manual Step)"

echo "Now we need to review some strings in the Transifex Editor."
echo ""
print_step "Action Required in Transifex UI:"
echo ""
echo "  1. Open the main resource in the Editor"
echo "  2. Select a language (e.g., Spanish)"
echo "  3. Translate a few strings"
echo "  4. Mark them as REVIEWED (click the checkmark icon)"
echo ""
print_info "Strings to review (suggested):"
echo "     • app.title"
echo "     • app.welcome"
echo "     • nav.home"
echo ""
print_info "Opening Editor..."
open_url "${TX_URL}/${ORG}/${PROJECT}/translate/#/es/${RESOURCE}/"

echo ""
echo -e "${YELLOW}  ⚠️  Complete the reviews in Transifex, then press Enter${NC}"
read -r

# ============================================
# STEP 3: Create Branch
# ============================================
print_header "STEP 3: CREATE BRANCH (Child Resource)"

print_step "Create stable-v1 branch linked to main"
echo ""
print_info "The --base '' flag links this branch to the Parent (main)"
print_info "This enables automatic propagation of:"
echo "     • Translations"
echo "     • Review status ← This is what we're demonstrating!"
echo ""

print_action "Executing: tx push -s --branch 'stable-v1' --base ''"
cp locale/en_stable_v1.json locale/en.json
tx push -s --branch 'stable-v1' --base ''
git checkout locale/en.json 2>/dev/null || true

echo ""
print_info "Branch resource created: stable-v1--${RESOURCE}"

wait_for_user

# ============================================
# STEP 4: Verify Review Status Inheritance
# ============================================
print_header "STEP 4: VERIFY REVIEW STATUS INHERITANCE"

echo "Now let's verify that the review status was copied to the branch!"
echo ""
print_step "What to check in Transifex UI:"
echo ""
echo "  1. Open the BRANCH resource (stable-v1--${RESOURCE})"
echo "  2. Go to the same language you reviewed"
echo "  3. Check the strings you marked as reviewed"
echo ""
print_info "Expected Result:"
echo "     ✓ Translations are present (copied from Parent)"
echo "     ✓ Review status is PRESERVED (copied from Parent)"
echo "     ✓ History shows 'Origin: Branch Propagation'"
echo "     ✓ Translator shows 'transifex-bot'"
echo ""

print_info "Opening Branch resource..."
open_url "${TX_URL}/${ORG}/${PROJECT}/translate/#/es/stable-v1--${RESOURCE}/"

echo ""
echo -e "${YELLOW}  ⚠️  Verify the review status in Transifex, then press Enter${NC}"
read -r

# ============================================
# STEP 5: Demonstrate Divergence
# ============================================
print_header "STEP 5: DEMONSTRATE DIVERGENCE (Optional)"

echo "What happens when the Child (branch) diverges from Parent?"
echo ""
print_step "Scenario: Modify a string in the branch"
echo ""
echo "  If you change a translation in the BRANCH that differs from MAIN:"
echo "  • That string enters 'conflict' or 'ahead' state"
echo "  • Future Parent updates will NOT overwrite the Child"
echo "  • Review status stops propagating for that string"
echo ""
print_info "This protects your release-specific translations!"
echo ""

print_step "To test this:"
echo "  1. In the branch resource, modify a reviewed string"
echo "  2. Then modify the SAME string in the main resource"
echo "  3. The branch will keep its version (not overwritten)"
echo ""

wait_for_user

# ============================================
# SUMMARY
# ============================================
print_header "DEMO SUMMARY"

echo "Review Status Inheritance - Key Takeaways:"
echo ""
echo "  ┌─────────────────────────────────────────────────────────┐"
echo "  │  PARENT (main)              CHILD (branch)              │"
echo "  │  ─────────────              ──────────────              │"
echo "  │                                                         │"
echo "  │  String: 'Hello'    ───────►  String: 'Hello'          │"
echo "  │  Translation: 'Hola'───────►  Translation: 'Hola'      │"
echo "  │  Status: REVIEWED  ───────►  Status: REVIEWED ✓        │"
echo "  │                                                         │"
echo "  │  (Propagation happens automatically when in sync)       │"
echo "  └─────────────────────────────────────────────────────────┘"
echo ""

echo "When to use this:"
echo "  ✅ Creating release branches - translations are ready instantly"
echo "  ✅ No need to re-review strings for each release"
echo "  ✅ Reviewers only need to review NEW or CHANGED strings"
echo ""

echo "Important Notes:"
echo "  • Propagation is ONE-WAY: Parent → Child only"
echo "  • Once Child diverges, propagation stops for that string"
echo "  • Use 'tx merge' to bring Child translations back to Parent"
echo ""

echo "Resources created in this demo:"
echo "  • Main: ${TX_URL}/${ORG}/${PROJECT}/${RESOURCE}/"
echo "  • Branch: ${TX_URL}/${ORG}/${PROJECT}/stable-v1--${RESOURCE}/"
echo ""

print_header "DEMO COMPLETE"
