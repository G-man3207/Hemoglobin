# `hemo mcp` on Windows from the folder where the installer puts it, with real clients: the Inspector of the protocol's own authors, their kit for Python, and the lines that docs/agents.md has for Claude Code, Codex and Gemini, whose lists of servers start ours and ask it. With RUN: its build in the place of the released one.
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'; [Console]::OutputEncoding = [Text.Encoding]::UTF8; $env:PYTHONIOENCODING = 'utf-8'; $env:PYTHONUTF8 = 1; $env:NO_COLOR = 1
"$((Get-CimInstance Win32_OperatingSystem).Caption), Node $(node --version), $(python --version)"
Invoke-RestMethod https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.ps1 -OutFile install.ps1; Get-Content install.ps1 -Raw | Invoke-Expression 2>&1 | Select-Object -First 2
$to = "$env:LOCALAPPDATA\Programs\Hemoglobin"; $env:Path = "$([Environment]::GetEnvironmentVariable('Path', 'Machine'));$([Environment]::GetEnvironmentVariable('Path', 'User'))"
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $to }
"by its name: $((Get-Command hemo).Source), $(hemo --version)"
function left { Start-Sleep 2; "  left of it: $(@(Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue).Count)" }
'--- the Inspector'; $c = [Diagnostics.Stopwatch]::StartNew(); $all = npx.cmd -y '@modelcontextprotocol/inspector' --cli hemo mcp --method tools/list 2>&1 | Out-String; try { "  tools: $((($all.Substring($all.IndexOf('{')) | ConvertFrom-Json).tools | ForEach-Object name) -join ', ') ($([int]$c.Elapsed.TotalSeconds) s with fetching it)" } catch { "  $($all.Trim())" }
$c.Restart(); $o = npx.cmd -y '@modelcontextprotocol/inspector' --cli hemo mcp --method tools/call --tool-name open --tool-arg 'url=data:text/html,Hello' 2>&1 | Out-String; "  open: $(($o -replace '\s+', ' ').Trim()) ($([int]$c.Elapsed.TotalMilliseconds) ms)"; left
'--- the kit for Python'; python -m pip install -q mcp 2>&1 | Select-Object -Last 1; python .github\probe\client.py "$to\hemo.exe" 2>&1 | ForEach-Object { "$_" }; left
'--- agents, by the lines of the guide'; npm.cmd install -g --silent '@anthropic-ai/claude-code' '@openai/codex' '@google/gemini-cli' 2>&1 | Select-Object -Last 2 | ForEach-Object { "  $_" }
$text = { param($x) ($x | Out-String).Trim() -replace '\s*\r?\n\s*', ' | ' }
"  Claude Code $(& $text (claude --version 2>&1)): $(& $text (claude mcp add --scope user hemo -- hemo mcp 2>&1))"; # It only starts servers in a folder that somebody trusts.
$f = "$env:USERPROFILE\.claude.json"; $j = Get-Content $f -Raw | ConvertFrom-Json; $here = @{}; foreach ($p in "$PWD", ("$PWD" -replace '\\', '/')) { $here[$p] = @{ hasTrustDialogAccepted = $true } }; $j | Add-Member -NotePropertyName projects -NotePropertyValue $here -Force; [IO.File]::WriteAllText($f, ($j | ConvertTo-Json -Depth 20))
"    its list: $(& $text (claude mcp list 2>&1))"; left
"  Codex $(& $text (codex --version 2>&1)): $(& $text (codex mcp add hemo -- hemo mcp 2>&1))"; "    its list: $(& $text (codex mcp list 2>&1))"
"  Gemini $(& $text (gemini --version 2>&1)): $(& $text (gemini mcp add --scope user hemo hemo mcp 2>&1))"; [IO.File]::WriteAllText("$env:USERPROFILE\.gemini\trustedFolders.json", (@{ "$PWD" = 'TRUST_FOLDER' } | ConvertTo-Json)); $env:GEMINI_CLI_TRUST_WORKSPACE = 'true'
"    its list: $(& $text (gemini mcp list 2>&1))"; left
exit 0
