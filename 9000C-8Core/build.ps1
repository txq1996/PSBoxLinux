$time=Get-Date -Format "yyyyMMddHHmmss"

IF( Test-Path('data.zip')){
    Remove-Item -Path ('data.zip') -Recurse -Force
}
if (-Not (Test-Path -Path '../Release')) {
    New-Item -Path '../Release' -ItemType Directory
}

Compress-Archive  -CompressionLevel Optimal -Path src/* -DestinationPath data.zip
Compress-Archive  -CompressionLevel Optimal -Path data.zip -DestinationPath ../Release/HWTool8Core-$time.zip -Force
Compress-Archive  -CompressionLevel Optimal  -Path kos-install.sh -DestinationPath ../Release/HWTool8Core-$time.zip -Update
Compress-Archive  -CompressionLevel Optimal  -Path net-install.sh -DestinationPath ../Release/HWTool8Core-$time.zip -Update
Compress-Archive  -CompressionLevel Optimal  -Path uos-signed_open-root.deb -DestinationPath ../Release/HWTool8Core-$time.zip -Update


IF( Test-Path('data.zip')){
    Remove-Item -Path ('data.zip') -Recurse -Force
}

TIMEOUT 10