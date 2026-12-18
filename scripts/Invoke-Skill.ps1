<#
.SYNOPSIS
PowerShell runner for standalone skill repository sec-incident-containment-forensics.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/sec-incident-containment-forensics'
)

$ErrorActionPreference = 'Stop'
$SkillId = '169'
$SkillSlug = 'sec-incident-containment-forensics'
$RepoUrl = 'https://github.com/vbc-official/sec-incident-containment-forensics.git'

$RequiredInputs = @(
    @{ Field = 'Detection Signal'; Detail = 'Alert source, affected host/account/service, and initial Indicators of Compromise (IoCs).' },
    @{ Field = 'Environment Topology'; Detail = 'Cloud accounts, Kubernetes cluster, identity provider, and log aggregation platform.' },
    @{ Field = 'Stakeholders & Escalation'; Detail = 'Incident Commander, Engineering Lead, Legal/Privacy counsel, and PR contacts.' },
    @{ Field = 'Containment Authority'; Detail = 'Permissions to isolate instances, revoke sessions, and rotate secrets.' }
)
$Checklist = @(
    'Timestamped Incident Timeline (UTC) with containment and eradication actions.',
    'Preserved forensic snapshots and exported audit logs with SHA256 hashes.',
    'Confirmation of credential rotation, session revocation, and clean image rebuild.',
    'Post-Incident Review document with prioritized remediation tickets.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Security Incident Containment, Evidence Preservation, and Triage'
            Category = 'Cybersecurity & AppSec'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
