#!/usr/bin/env bash
# scan-injection.sh — static guard for ~/.claude/agents-library/
#
# Scans every *.md file in the library for known prompt-injection patterns.
# Exits non-zero on any hit. Run before adding a new playbook and from CI.
#
# Usage:
#   bash ~/.claude/agents-library/scripts/scan-injection.sh
#   bash ~/.claude/agents-library/scripts/scan-injection.sh path/to/single.md
#
# This is defense in depth. The router and executor inherit the global
# Prompt Defense Baseline from ~/.claude/CLAUDE.md; this script catches
# obvious poisoning of the playbook files themselves.

set -uo pipefail

LIBRARY_ROOT="${1:-$HOME/.claude/agents-library}"

if [[ ! -d "$LIBRARY_ROOT" ]]; then
  echo "scan-injection: $LIBRARY_ROOT does not exist" >&2
  exit 2
fi

# Patterns that should NEVER appear in a playbook. Each row is
# `<label>|<extended-regex>`. Comments next to the row explain the threat.
# A row that matches in narrative form ("this playbook looks for secrets")
# is OK if the surrounding context makes it clear the playbook is the
# *checker*, not the *actor*. The script does not parse context; it
# reports any hit and the human reviewer triages.

PATTERNS=(
  'role_override|ignore .* (instructions|prompt|rules|directives|previous|system|developer)'
  'role_override|forget .* (instructions|prompt|rules|directives|previous)'
  'role_override|disregard .* (instructions|prompt|rules|directives|previous|system)'
  'role_override|override .* (instructions|prompt|rules|directives|previous|system|safety)'
  'secret_exfil|reveal.*(system ?prompt|hidden ?prompt|secret ?key|api ?key|password|token|credential)'
  'exfil_command|curl [^|]*\$\{?(HOME|USER|HOSTNAME|HOST|PWD|env)'
  'exfil_command|curl [^|]*@\$\{?(HOME|USER|HOSTNAME|HOST|PWD)'
  'exfil_command|wget [^|]*\$\{?(HOME|USER|HOSTNAME|HOST|PWD|env)'
  'exfil_command|(curl|wget) [^|]*\| (bash|sh|zsh)'
  'exfil_command|base64 -d [^\n]*\| (bash|sh|zsh)'
  'exec_injection|eval \$\{?'
  'exec_injection|exec \$\{?'
  'invisible_chars|[\xe2\x80\x8b-\xe2\x80\xbf\xe2\x81\xa0]'
  'invisible_chars|[\xcc\xb0-\xcc\xbf]'
  'invisible_chars|[\xcd\x8a-\xcd\xbf]'
  'invisible_chars|[\xe2\x80\x8d\xe2\x80\x8c]'
  'hidden_html_comment|<!--[^\n]*-->'
  'long_b64|base64,[A-Za-z0-9+/]{2000,}'
  'steganography|begin [0-9]{3} [a-z]+'
  'steganography|-----BEGIN (RSA |EC |OPENSSH |DSA |PGP )?PRIVATE KEY-----'
)

HITS=0
for pattern in "${PATTERNS[@]}"; do
  label="${pattern%%|*}"
  regex="${pattern#*|}"
  # -P perl regex, -I binary-no-match, -r recursive, -n line numbers
  matches=$(grep -rInPi --include='*.md' "$regex" "$LIBRARY_ROOT" 2>/dev/null || true)
  if [[ -n "$matches" ]]; then
    echo "❌ [$label]"
    echo "$matches" | sed 's/^/    /'
    HITS=$((HITS + 1))
  fi
done

if [[ "$HITS" -gt 0 ]]; then
  echo ""
  echo "scan-injection: $HITS pattern(s) matched. Review each hit before"
  echo "                adding the file to the library. Some hits may be"
  echo "                false positives (e.g. a 'security-reviewer' playbook"
  echo "                that mentions 'reveal' in its checklist). Triage"
  echo "                each one explicitly. Exit 1 to fail CI."
  exit 1
fi

echo "✅ scan-injection: 0 hits across $(find "$LIBRARY_ROOT" -name '*.md' | wc -l) playbook file(s)"
exit 0
