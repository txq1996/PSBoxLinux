$time=Get-Date -Format "yyyyMMddHHmmss"

IF( Test-Path('data.zip')){
    Remove-Item -Path ('data.zip') -Recurse -Force
}
if (-Not (Test-Path -Path '../Release')) {
    New-Item -Path '../Release' -ItemType Directory
}

Remove-Item -Path 'src\TestLog' -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -Path 'src\__pycache__' -Recurse -Force -ErrorAction SilentlyContinue

Compress-Archive  -CompressionLevel Optimal -Path src/* -DestinationPath data.zip
Compress-Archive  -CompressionLevel Optimal -Path data.zip -DestinationPath ../Release/PSBoxLinux-$time.zip -Force
Compress-Archive  -CompressionLevel Optimal  -Path install-offline.sh -DestinationPath ../Release/PSBoxLinux-$time.zip -Update
Compress-Archive  -CompressionLevel Optimal  -Path install-online.sh  -DestinationPath ../Release/PSBoxLinux-$time.zip -Update
Compress-Archive  -CompressionLevel Optimal  -Path download-package.sh  -DestinationPath ../Release/PSBoxLinux-$time.zip -Update
Compress-Archive  -CompressionLevel Optimal  -Path 开发者模式.deb  -DestinationPath ../Release/PSBoxLinux-$time.zip -Update

IF( Test-Path('data.zip')){
    Remove-Item -Path ('data.zip') -Recurse -Force
}

TIMEOUT 10