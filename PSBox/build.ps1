$time=Get-Date -Format "yyyyMMddHHmmss"

IF( Test-Path('data.zip')){
    Remove-Item -Path ('data.zip') -Recurse -Force
}
if (-Not (Test-Path -Path '../Release')) {
    New-Item -Path '../Release' -ItemType Directory
}

Compress-Archive  -CompressionLevel Optimal -Path src/* -DestinationPath data.zip
Compress-Archive  -CompressionLevel Optimal -Path data.zip -DestinationPath ../Release/PSBoxLinux-$time.zip -Force
Compress-Archive  -CompressionLevel Optimal  -Path install-offline.sh -DestinationPath ../Release/PSBoxLinux-$time.zip -Update
Compress-Archive  -CompressionLevel Optimal  -Path install-online.sh  -DestinationPath ../Release/PSBoxLinux-$time.zip -Update

IF( Test-Path('data.zip')){
    Remove-Item -Path ('data.zip') -Recurse -Force
}

TIMEOUT 10