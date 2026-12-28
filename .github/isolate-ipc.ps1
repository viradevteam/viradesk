param([Parameter(Mandatory = $true)][string]$Dll)

# Give the embedded engine its own named pipes so a separately installed
# legacy service cannot take over its IPC channel.
$path = (Resolve-Path $Dll).Path
$bytes = [IO.File]::ReadAllBytes($path)
$enc = [Text.Encoding]::GetEncoding(28591)
$text = $enc.GetString($bytes)

$renames = @(
  @('\\.\pipe\\query', '\\.\pipe\\malid'),
  @('\\.\pipe\ViraDesk\inject', '\\.\pipe\MaliDesk\inject')
)
foreach ($pair in $renames) {
  $old = $pair[0]; $new = $pair[1]
  $at = $text.IndexOf($old, [StringComparison]::Ordinal)
  if ($at -lt 0) {
    if ($text.IndexOf($new, [StringComparison]::Ordinal) -ge 0) { continue }
    throw "IPC pipe name not found: $old"
  }
  if ($text.IndexOf($old, $at + 1, [StringComparison]::Ordinal) -ge 0) {
    throw "IPC pipe name is ambiguous: $old"
  }
  $repl = $enc.GetBytes($new)
  [Array]::Copy($repl, 0, $bytes, $at, $repl.Length)
}
[IO.File]::WriteAllBytes($path, $bytes)
