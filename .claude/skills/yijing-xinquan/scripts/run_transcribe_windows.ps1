# 《易經新詮》一鍵轉錄（Windows + NVIDIA 顯卡）
# 用法：在檔案總管對這個檔案按右鍵 →「用 PowerShell 執行」
#       或在 PowerShell 執行：powershell -ExecutionPolicy Bypass -File run_transcribe_windows.ps1
# 文字稿輸出到 C:\Users\<你>\OneDrive\文件\yijing-transcripts\transcripts\
# 中途中斷可以直接重跑，已轉好的會跳過。

$ErrorActionPreference = "Stop"
$OutDir = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "yijing-transcripts"
$Script = Join-Path $PSScriptRoot "transcribe_playlist.py"

Write-Host "== 1/4 檢查 Python 和顯卡 =="
python --version
nvidia-smi --query-gpu=name,driver_version --format=csv,noheader

Write-Host "== 2/4 安裝 ffmpeg（已安裝會略過）=="
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    winget install --id Gyan.FFmpeg -e --accept-source-agreements --accept-package-agreements
    $env:PATH = [Environment]::GetEnvironmentVariable("PATH", "Machine") + ";" + [Environment]::GetEnvironmentVariable("PATH", "User")
}

Write-Host "== 3/4 安裝 Python 套件（含 CUDA 函式庫）=="
python -m pip install -U yt-dlp faster-whisper opencc-python-reimplemented nvidia-cublas-cu12 "nvidia-cudnn-cu12==9.*"

Write-Host "== 4/4 開始轉錄（第一次會下載約 3GB 的模型）=="
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
Set-Location $OutDir
python $Script @args

Write-Host "完成。文字稿在 $OutDir\transcripts"
Read-Host "按 Enter 關閉"
