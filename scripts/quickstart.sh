#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="169"
SKILL_SLUG="sec-incident-containment-forensics"
REPO_URL="https://github.com/vbc-official/sec-incident-containment-forensics.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Detection Signal" "Alert source, affected host/account/service, and initial Indicators of Compromise (IoCs)."
  printf '  - %s: %s\n' "Environment Topology" "Cloud accounts, Kubernetes cluster, identity provider, and log aggregation platform."
  printf '  - %s: %s\n' "Stakeholders & Escalation" "Incident Commander, Engineering Lead, Legal/Privacy counsel, and PR contacts."
  printf '  - %s: %s\n' "Containment Authority" "Permissions to isolate instances, revoke sessions, and rotate secrets."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Timestamped Incident Timeline (UTC) with containment and eradication actions."
  printf '%s\n' "2. [ ] Preserved forensic snapshots and exported audit logs with SHA256 hashes."
  printf '%s\n' "3. [ ] Confirmation of credential rotation, session revocation, and clean image rebuild."
  printf '%s\n' "4. [ ] Post-Incident Review document with prioritized remediation tickets."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Triage, Classify Severity, and Open Incident Channel"
  printf '   - %s\n' "Confirm whether the alert is a true positive, assign severity (SEV1-SEV3), and designate an Incident Commander."
  printf '   - %s\n' "Start a chronological incident log (UTC timestamps) recording every observation, hypothesis, and action taken."
  printf '%s\n' "2. Preserve Volatile and Immutable Evidence"
  printf '   - %s\n' "Snapshot affected VM volumes, capture container filesystem diffs/logs, and export CloudTrail/IdP/API logs to an isolated forensic bucket."
  printf '   - %s\n' "Record running processes, network connections, and environment variables before terminating compromised workloads."
  printf '%s\n' "3. Execute Coordinated Containment"
  printf '   - %s\n' "Isolate compromised hosts using a restrictive security group / NetworkPolicy (deny all ingress/egress except forensic jump host) rather than immediate deletion."
  printf '   - %s\n' "Revoke active user/admin sessions, disable compromised accounts, and rotate exposed API keys, DB passwords, and signing keys."
  printf '%s\n' "4. Eradicate Root Cause and Verify Clean Recovery"
  printf '   - %s\n' "Identify the initial entry vector (e.g., vulnerable dependency, leaked credential, misconfigured IAM) and patch it before restoring service."
  printf '   - %s\n' "Rebuild affected hosts/containers from known-good immutable images rather than attempting in-place cleanup."
  printf '%s\n' "5. Assess Notification Obligations and Conduct Post-Mortem"
  printf '   - %s\n' "Determine if customer PII or regulated data was accessed to trigger legal/GDPR/breach-notification timelines (e.g., 72 hours under GDPR)."
  printf '   - %s\n' "Publish a blameless Post-Incident Review with root cause, detection gaps, and assigned preventive action items."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Forensic Order: Snapshot & Export Logs -> Isolate Network -> Revoke Credentials/Sessions -> Rebuild from Clean Image."
  printf '  * %s\n' "Timeline Standard: All incident log entries MUST use ISO-8601 UTC timestamps (`YYYY-MM-DDTHH:MM:SSZ`)."
  printf '  * %s\n' "GDPR Breach Clock: Supervisory authority notification assessment required within 72 hours of becoming aware of a personal-data breach."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
