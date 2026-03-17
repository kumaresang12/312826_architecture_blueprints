param()

$inputJson = [Console]::In.ReadToEnd()

if ([string]::IsNullOrWhiteSpace($inputJson)) {
    Write-Output '{"continue": true}'
    exit 0
}

try {
    $payload = $inputJson | ConvertFrom-Json
} catch {
    Write-Error "Invalid hook input JSON"
    exit 2
}

# Replace this logic with repo-specific behavior.
# Examples:
# - inspect $payload.hookEventName
# - inspect $payload.tool_name and $payload.tool_input
# - emit hookSpecificOutput for PreToolUse or SessionStart

$result = @{
    continue = $true
    systemMessage = "Replace this template message with repo-specific hook behavior."
} | ConvertTo-Json -Compress

Write-Output $result
exit 0