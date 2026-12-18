#!/usr/bin/env python3
"""Python runner and input validator for sec-incident-containment-forensics."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "169",
  "slug": "sec-incident-containment-forensics",
  "title": "Security Incident Containment, Evidence Preservation, and Triage",
  "description": "Guides engineering and security teams through rapid security incident triage, volatile-evidence preservation, blast-radius containment, eradication, and blameless post-incident review.",
  "category": "Cybersecurity & AppSec",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Detection Signal",
      "detail": "Alert source, affected host/account/service, and initial Indicators of Compromise (IoCs)."
    },
    {
      "field": "Environment Topology",
      "detail": "Cloud accounts, Kubernetes cluster, identity provider, and log aggregation platform."
    },
    {
      "field": "Stakeholders & Escalation",
      "detail": "Incident Commander, Engineering Lead, Legal/Privacy counsel, and PR contacts."
    },
    {
      "field": "Containment Authority",
      "detail": "Permissions to isolate instances, revoke sessions, and rotate secrets."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Triage, Classify Severity, and Open Incident Channel",
      "actions": [
        "Confirm whether the alert is a true positive, assign severity (SEV1-SEV3), and designate an Incident Commander.",
        "Start a chronological incident log (UTC timestamps) recording every observation, hypothesis, and action taken."
      ]
    },
    {
      "stepTitle": "Preserve Volatile and Immutable Evidence",
      "actions": [
        "Snapshot affected VM volumes, capture container filesystem diffs/logs, and export CloudTrail/IdP/API logs to an isolated forensic bucket.",
        "Record running processes, network connections, and environment variables before terminating compromised workloads."
      ]
    },
    {
      "stepTitle": "Execute Coordinated Containment",
      "actions": [
        "Isolate compromised hosts using a restrictive security group / NetworkPolicy (deny all ingress/egress except forensic jump host) rather than immediate deletion.",
        "Revoke active user/admin sessions, disable compromised accounts, and rotate exposed API keys, DB passwords, and signing keys."
      ]
    },
    {
      "stepTitle": "Eradicate Root Cause and Verify Clean Recovery",
      "actions": [
        "Identify the initial entry vector (e.g., vulnerable dependency, leaked credential, misconfigured IAM) and patch it before restoring service.",
        "Rebuild affected hosts/containers from known-good immutable images rather than attempting in-place cleanup."
      ]
    },
    {
      "stepTitle": "Assess Notification Obligations and Conduct Post-Mortem",
      "actions": [
        "Determine if customer PII or regulated data was accessed to trigger legal/GDPR/breach-notification timelines (e.g., 72 hours under GDPR).",
        "Publish a blameless Post-Incident Review with root cause, detection gaps, and assigned preventive action items."
      ]
    }
  ],
  "rules": [
    "Forensic Order: Snapshot & Export Logs -> Isolate Network -> Revoke Credentials/Sessions -> Rebuild from Clean Image.",
    "Timeline Standard: All incident log entries MUST use ISO-8601 UTC timestamps (`YYYY-MM-DDTHH:MM:SSZ`).",
    "GDPR Breach Clock: Supervisory authority notification assessment required within 72 hours of becoming aware of a personal-data breach."
  ],
  "pitfalls": [
    "Deleting or rebooting a compromised EC2/Pod immediately, destroying in-memory payloads and forensic evidence.",
    "Rotating only the primary password while leaving OAuth refresh tokens, SSH keys, or IAM access keys active.",
    "Discussing a live compromise on an email or Slack workspace that the attacker may already have access to."
  ],
  "checklist": [
    "Timestamped Incident Timeline (UTC) with containment and eradication actions.",
    "Preserved forensic snapshots and exported audit logs with SHA256 hashes.",
    "Confirmation of credential rotation, session revocation, and clean image rebuild.",
    "Post-Incident Review document with prioritized remediation tickets."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
