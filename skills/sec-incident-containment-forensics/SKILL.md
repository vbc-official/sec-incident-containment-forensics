---
name: sec-incident-containment-forensics
description: >-
  Use when: Responding to suspected unauthorized access, compromised cloud credentials, malware/webshell detection, or active data exfiltration. Guides engineering and security teams through rapid security incident triage, volatile-evidence preservation, blast-radius containment, eradication, and blameless post-incident review. Produces: Timestamped Incident Timeline (UTC) with containment and eradication actions. | Kích hoạt khi cần: Cô lập sự cố bảo mật, bảo toàn chứng cứ và điều tra số - Hướng dẫn đội ngũ kỹ thuật và bảo mật phân loại nhanh sự cố an ninh, bảo toàn chứng cứ khả biến, khoanh vùng ảnh hưởng, loại bỏ mối đe dọa và hậu kiểm không đổ lỗi..
---

# Security Incident Containment, Evidence Preservation, and Triage (Cô lập sự cố bảo mật, bảo toàn chứng cứ và điều tra số)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Cybersecurity & AppSec | **Repository:** `vbc-official/sec-incident-containment-forensics`
> **VI Summary:** Hướng dẫn đội ngũ kỹ thuật và bảo mật phân loại nhanh sự cố an ninh, bảo toàn chứng cứ khả biến, khoanh vùng ảnh hưởng, loại bỏ mối đe dọa và hậu kiểm không đổ lỗi.

## 1. When to Use / Khi nào kích hoạt
- Responding to suspected unauthorized access, compromised cloud credentials, malware/webshell detection, or active data exfiltration.
- Establishing an engineering Incident Response (IR) runbook for on-call responders.
- Preserving forensic artifacts before terminating or rebuilding a compromised container or VM.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Preserve forensic evidence (memory, disk snapshots, logs) BEFORE wiping or rebooting compromised hosts, while isolating network access immediately.
- Establish a single Incident Commander (IC) and a dedicated, out-of-band communication channel with a timestamped timeline.
- Do not alert a suspected external attacker prematurely until containment actions (key rotation, session revocation, network isolation) are ready to execute together.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Detection Signal** | Alert source, affected host/account/service, and initial Indicators of Compromise (IoCs). |
| **Environment Topology** | Cloud accounts, Kubernetes cluster, identity provider, and log aggregation platform. |
| **Stakeholders & Escalation** | Incident Commander, Engineering Lead, Legal/Privacy counsel, and PR contacts. |
| **Containment Authority** | Permissions to isolate instances, revoke sessions, and rotate secrets. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
### Step 1: Triage, Classify Severity, and Open Incident Channel
  - Confirm whether the alert is a true positive, assign severity (SEV1-SEV3), and designate an Incident Commander.
  - Start a chronological incident log (UTC timestamps) recording every observation, hypothesis, and action taken.

### Step 2: Preserve Volatile and Immutable Evidence
  - Snapshot affected VM volumes, capture container filesystem diffs/logs, and export CloudTrail/IdP/API logs to an isolated forensic bucket.
  - Record running processes, network connections, and environment variables before terminating compromised workloads.

### Step 3: Execute Coordinated Containment
  - Isolate compromised hosts using a restrictive security group / NetworkPolicy (deny all ingress/egress except forensic jump host) rather than immediate deletion.
  - Revoke active user/admin sessions, disable compromised accounts, and rotate exposed API keys, DB passwords, and signing keys.

### Step 4: Eradicate Root Cause and Verify Clean Recovery
  - Identify the initial entry vector (e.g., vulnerable dependency, leaked credential, misconfigured IAM) and patch it before restoring service.
  - Rebuild affected hosts/containers from known-good immutable images rather than attempting in-place cleanup.

### Step 5: Assess Notification Obligations and Conduct Post-Mortem
  - Determine if customer PII or regulated data was accessed to trigger legal/GDPR/breach-notification timelines (e.g., 72 hours under GDPR).
  - Publish a blameless Post-Incident Review with root cause, detection gaps, and assigned preventive action items.

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Forensic Order: Snapshot & Export Logs -> Isolate Network -> Revoke Credentials/Sessions -> Rebuild from Clean Image.
- Timeline Standard: All incident log entries MUST use ISO-8601 UTC timestamps (`YYYY-MM-DDTHH:MM:SSZ`).
- GDPR Breach Clock: Supervisory authority notification assessment required within 72 hours of becoming aware of a personal-data breach.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Deleting or rebooting a compromised EC2/Pod immediately, destroying in-memory payloads and forensic evidence.
- [!] Rotating only the primary password while leaving OAuth refresh tokens, SSH keys, or IAM access keys active.
- [!] Discussing a live compromise on an email or Slack workspace that the attacker may already have access to.

### Verification Checklist
- [ ] Timestamped Incident Timeline (UTC) with containment and eradication actions.
- [ ] Preserved forensic snapshots and exported audit logs with SHA256 hashes.
- [ ] Confirmation of credential rotation, session revocation, and clean image rebuild.
- [ ] Post-Incident Review document with prioritized remediation tickets.
