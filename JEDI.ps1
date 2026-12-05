param([switch]$Preview)
& (Join-Path $PSScriptRoot 'Library.ps1') -Preview:$Preview
