#!/bin/bash
#
# Transifex CLI Multi-Branch Demo Configuration
# ==============================================
# UPDATE THESE VALUES to match your Transifex setup
#

# Your Transifex organization slug
ORG="your-organization"

# Your Transifex project slug
PROJECT="your-project"

# Your Transifex resource slug
RESOURCE="your-resource"

# Derived values (no need to change)
RESOURCE_ID="o:${ORG}:p:${PROJECT}:r:${RESOURCE}"
RESOURCE_SLUG="${PROJECT}.${RESOURCE}"

# Transifex base URL
TX_URL="https://www.transifex.com"
