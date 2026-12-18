#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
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
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
