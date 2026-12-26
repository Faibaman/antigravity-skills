$repoPath = "$HOME\.gemini\config\skills"
Set-Location $repoPath

$seenHashes = @{}
$removed = 0
$all = Get-ChildItem -Path $repoPath -Recurse -Filter "SKILL.md" -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\\.git\\' } | Sort-Object { $_.FullName -like "*\catalog\*" }, { $_.FullName }

foreach ($file in $all) {
    $hash = (Get-FileHash -Path $file.FullName -Algorithm SHA256).Hash
    if ($seenHashes.ContainsKey($hash)) {
        Write-Host "  [-] Removing duplicate: $($file.Directory.FullName)" -ForegroundColor Yellow
        Remove-Item -Path $file.Directory.FullName -Recurse -Force
        $removed++
    } else {
        $seenHashes[$hash] = $file.Directory.FullName
    }
}
Write-Host "Removed $removed duplicate skill folder(s)." -ForegroundColor Green

$unique = Get-ChildItem -Path $repoPath -Recurse -Filter "SKILL.md" -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\\.git\\' } | Sort-Object { $_.Directory.Name }

$rows = @()
foreach ($file in $unique) {
    $relDir = $file.Directory.FullName.Substring($repoPath.Length + 1).Replace("\", "/")
    $name = $file.Directory.Name
    $status = if ($relDir -like "catalog/*") { "Synced" } else { "Core" }
    $text = Get-Content -Path $file.FullName -Raw -ErrorAction SilentlyContinue
    $desc = "Agent skill"
    if ($text -match '(?s)description:\s*[''"]?(.+?)[''"]?\r?\n') {
        $desc = ($matches[1] -replace '\s+', ' ').Replace('|', '/').Trim()
        if ($desc.Length -gt 110) { $desc = $desc.Substring(0, 107) + "..." }
    }
    $rows += "| ``$name`` | $status | [``$relDir/``]($relDir/) | $desc |"
}

$pluginFile = "$repoPath\plugins-manifest\installed-plugins.txt"
$pluginsText = if (Test-Path $pluginFile) { Get-Content -Path $pluginFile -Raw } else { "No plugin list captured." }

$readme = "# Antigravity Skills`n`n"
$readme += "[![Total Skills](https://img.shields.io/badge/skills-$($rows.Count)-blue?style=flat-square)](#skills-catalog)`n"
$readme += "[![Last Commit](https://img.shields.io/github/last-commit/Faibaman/antigravity-skills?style=flat-square)](https://github.com/Faibaman/antigravity-skills/commits)`n`n"
$readme += "Complete backup and curated catalog of my **Antigravity**, **Gemini CLI**, and **Gemini Apps** skills, synced plugins, and archived tool definitions.`n`n"
$readme += "## Installed Plugins Snapshot`n`n~~~text`n$pluginsText`n~~~`n`n"
$readme += "## Skills Catalog ($($rows.Count) total)`n`n"
$readme += "| Skill | Group | Path | Description |`n| :--- | :--- | :--- | :--- |`n"
$readme += ($rows -join "`n") + "`n`n---`nMaintained by [@Faibaman](https://github.com/Faibaman).`n"

[System.IO.File]::WriteAllText("$repoPath\README.md", $readme, (New-Object System.Text.UTF8Encoding $false))

git add -A
git commit -m "docs: deduplicate skills and rebuild README catalog"
git push
Write-Host "`nDone! Total unique skills: $($rows.Count). Pushed to GitHub." -ForegroundColor Green
