#!/bin/bash
#
# Quick Reference Commands for Multi-Branch Demo
# Run these individually to demonstrate specific functionality
#

# Load configuration
SCRIPT_DIR="$(dirname "$0")"
source "${SCRIPT_DIR}/config.sh"

echo "============================================"
echo "Transifex CLI Multi-Branch Quick Commands"
echo "============================================"
echo ""
echo "Resource: $RESOURCE_SLUG"
echo ""

# Navigate to project root
cd "$(dirname "$0")/.."

case "$1" in
    # ==========================================
    # PUSH COMMANDS
    # ==========================================
    "push-main")
        echo "📤 Pushing to MAIN resource..."
        tx push -s
        ;;

    "push-v1")
        echo "📤 Creating/Updating stable-v1 branch..."
        cp locale/en_stable_v1.json locale/en.json
        tx push -s --branch 'stable-v1' --base ''
        git checkout locale/en.json 2>/dev/null
        ;;

    "push-v2")
        echo "📤 Creating/Updating stable-v2 branch..."
        cp locale/en_stable_v2.json locale/en.json
        tx push -s --branch 'stable-v2' --base ''
        git checkout locale/en.json 2>/dev/null
        ;;

    "push-git")
        echo "📤 Pushing with git branch auto-detection..."
        BRANCH=$(git rev-parse --abbrev-ref HEAD)
        echo "   Detected branch: $BRANCH"
        tx push -s --branch '' --base ''
        ;;

    # ==========================================
    # PULL COMMANDS
    # ==========================================
    "pull-main")
        echo "📥 Pulling translations from MAIN..."
        tx pull -a
        ;;

    "pull-v1")
        echo "📥 Pulling translations from stable-v1..."
        tx pull -a --branch 'stable-v1'
        ;;

    "pull-v2")
        echo "📥 Pulling translations from stable-v2..."
        tx pull -a --branch 'stable-v2'
        ;;

    "pull-git")
        echo "📥 Pulling with git branch auto-detection..."
        BRANCH=$(git rev-parse --abbrev-ref HEAD)
        echo "   Detected branch: $BRANCH"
        tx pull -a --branch ''
        ;;

    "pull-reviewed")
        echo "📥 Pulling only reviewed translations..."
        tx pull -a --mode reviewed
        ;;

    # ==========================================
    # MERGE COMMANDS
    # ==========================================
    "merge-v1")
        echo "🔀 Merging stable-v1 translations to main..."
        tx merge --branch 'stable-v1' --conflict-resolution USE_HEAD $RESOURCE_SLUG
        ;;

    "merge-v2")
        echo "🔀 Merging stable-v2 translations to main..."
        tx merge --branch 'stable-v2' --conflict-resolution USE_HEAD $RESOURCE_SLUG
        ;;

    # ==========================================
    # STATUS/INFO COMMANDS
    # ==========================================
    "status")
        echo "📊 Checking resource status..."
        tx status
        ;;

    "status-v1")
        echo "📊 Checking stable-v1 branch status..."
        tx status --branch 'stable-v1'
        ;;

    # ==========================================
    # HELP
    # ==========================================
    *)
        echo "Available commands:"
        echo ""
        echo "  PUSH:"
        echo "    push-main    - Push source to main resource"
        echo "    push-v1      - Create/update stable-v1 branch"
        echo "    push-v2      - Create/update stable-v2 branch"
        echo "    push-git     - Push with git branch auto-detection"
        echo ""
        echo "  PULL:"
        echo "    pull-main    - Pull translations from main"
        echo "    pull-v1      - Pull from stable-v1 branch"
        echo "    pull-v2      - Pull from stable-v2 branch"
        echo "    pull-git     - Pull with git branch auto-detection"
        echo "    pull-reviewed - Pull only reviewed translations"
        echo ""
        echo "  MERGE:"
        echo "    merge-v1     - Merge stable-v1 to main"
        echo "    merge-v2     - Merge stable-v2 to main"
        echo ""
        echo "  STATUS:"
        echo "    status       - Show resource status"
        echo "    status-v1    - Show stable-v1 branch status"
        echo ""
        echo "Usage: ./quick_commands.sh <command>"
        ;;
esac
