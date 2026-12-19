#!/usr/bin/env bash
# ------------------------------------------------------------
# Check how many people collaborate on a GitHub repository
#
# Usage: ./repo_collaborators.sh <org-name> <repo-name>
#
# Requirements:
#   - GitHub CLI (gh) installed and logged in: gh auth login
#   - Admin or push access to the repo to see all collaborators
# ------------------------------------------------------------
set -euo pipefail

ORG="${1:-}"
REPO="${2:-}"

if [[ -z "$ORG" || -z "$REPO" ]]; then
  echo "Usage: $0 <org-name> <repo-name>"
  exit 1
fi

command -v gh >/dev/null || { echo "gh CLI not found. Install from https://cli.github.com"; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "Not logged in. Run: gh auth login"; exit 1; }

echo "Repository: $ORG/$REPO"
echo "=========================================="

# 1. Collaborators (people who have access)
echo
echo "COLLABORATORS (people with access)"
echo "------------------------------------------"
COLLABS=$(gh api --paginate "/repos/${ORG}/${REPO}/collaborators?affiliation=all&per_page=100" \
  --jq '.[] | "\(.login) - \(.role_name)"' 2>/dev/null) || COLLABS=""

if [[ -z "$COLLABS" ]]; then
  echo "Could not list collaborators (you may need admin/push access)."
else
  echo "$COLLABS"
  echo
  echo "Total collaborators: $(echo "$COLLABS" | wc -l | tr -d ' ')"
fi

# 2. Contributors (people who committed code)
echo
echo "CONTRIBUTORS (people who committed code)"
echo "------------------------------------------"
CONTRIBS=$(gh api --paginate "/repos/${ORG}/${REPO}/contributors?per_page=100" \
  --jq '.[] | "\(.login) - \(.contributions) commits"' 2>/dev/null) || CONTRIBS=""

if [[ -z "$CONTRIBS" ]]; then
  echo "No contributors found."
else
  echo "$CONTRIBS"
  echo
  echo "Total contributors: $(echo "$CONTRIBS" | wc -l | tr -d ' ')"
fi
