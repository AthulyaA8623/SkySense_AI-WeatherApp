$pgRoot = "C:\Program Files\PostgreSQL\15"
$srcRoot = "D:\Temp\pgvector"

Write-Host "Installing pgvector v0.8.3 into PostgreSQL 15..."

Copy-Item "$srcRoot\lib\vector.dll" "$pgRoot\lib\" -Force
Write-Host "  Copied vector.dll"

Copy-Item "$srcRoot\share\extension\*" "$pgRoot\share\extension\" -Force
Write-Host "  Copied extension SQL/control files"

$hdrDest = "$pgRoot\include\server\extension\vector"
if (!(Test-Path $hdrDest)) { New-Item -ItemType Directory -Path $hdrDest | Out-Null }
Copy-Item "$srcRoot\include\server\extension\vector\*" $hdrDest -Force
Write-Host "  Copied header files"

if (Test-Path "$pgRoot\share\extension\vector.control") {
    Write-Host "pgvector installed successfully!"
} else {
    Write-Host "Installation may have failed. vector.control not found."
}
