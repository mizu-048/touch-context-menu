param (
    [Parameter(Mandatory=$true, ValueFromRemainingArguments=$true)]
    [string[]]$Paths
)

foreach ($path in $Paths) {
    if (Test-Path $path) {
        $item = Get-Item $path

        if ($item.PSIsContainer) {
            # For folders, create then remove a temp file to update folder timestamp
            $tempFile = Join-Path $path "~tmp.tmp"
            New-Item -Path $tempFile -ItemType File -Force | Out-Null
            Remove-Item -Path $tempFile -Force
            # This updates folder's LastWriteTime because content changed
        }
        else {
            # For files, update the LastWriteTime directly
            $item.LastWriteTime = Get-Date
        }
    }
    else {
        # Path does not exist, create an empty file
        New-Item -Path $path -ItemType File -Force | Out-Null
    }
}
