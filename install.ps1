# 一键安装 podcast-pipeline 技能
# 用法：
#   .\install.ps1                        # 装到用户级 ~\.agents\skills
#   .\install.ps1 -Scope Project         # 装到当前项目的 .agents\skills
#   .\install.ps1 -CheckDirs             # 只检查 config.json 里的目录是否存在
#   .\install.ps1 -CreateDirs            # 缺失的目录直接创建

param(
  [string]$Target = "$env:USERPROFILE\.agents\skills",
  [ValidateSet("User", "Project")]
  [string]$Scope = "User",
  [switch]$CheckDirs,
  [switch]$CreateDirs
)

$ErrorActionPreference = "Stop"

if ($Scope -eq "Project") {
  $Target = Join-Path (Get-Location) ".agents\skills"
}

$dst = Join-Path $Target "podcast-pipeline"

# ---------- 目录体检 ----------
function Test-SkillDirs {
  param([string]$ConfigPath)
  if (-not (Test-Path $ConfigPath)) {
    Write-Host "找不到 config.json：$ConfigPath" -ForegroundColor Yellow
    return
  }
  $cfg = Get-Content $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
  $keys = @("doubaoDir", "videoDir", "coverDir", "cutDir")
  $missing = @()
  foreach ($k in $keys) {
    $p = $cfg.$k
    if (-not $p) { continue }
    if (Test-Path $p) {
      Write-Host ("  [OK]   {0} = {1}" -f $k, $p) -ForegroundColor Green
    } else {
      Write-Host ("  [缺失] {0} = {1}" -f $k, $p) -ForegroundColor Yellow
      $missing += $p
    }
  }
  if ($missing.Count -eq 0) {
    Write-Host "四个素材目录齐备。" -ForegroundColor Green
    return
  }
  if ($CreateDirs) {
    foreach ($p in $missing) {
      New-Item -ItemType Directory -Force -Path $p | Out-Null
      Write-Host "  已创建: $p" -ForegroundColor Green
    }
  } else {
    Write-Host ""
    Write-Host "以上目录不存在。两种办法：" -ForegroundColor Yellow
    Write-Host "  a) 改 config.json 里的路径指向你自己的目录"
    Write-Host "  b) 重新运行：.\install.ps1 -CreateDirs   （按当前配置直接创建）"
  }
}

# ---------- 安装 ----------
if (-not $CheckDirs) {
  $src = Join-Path $PSScriptRoot "podcast-pipeline"
  if (-not (Test-Path $src)) {
    $src = $PSScriptRoot   # 脚本本身就在技能目录里
  }

  # 若脚本就在目标位置（重复安装到同一处），跳过复制
  if ([IO.Path]::GetFullPath($src) -eq [IO.Path]::GetFullPath($dst)) {
    Write-Host "已在该位置，跳过复制：$dst"
    $src = $null
  }

  Write-Host "技能目录: $dst"
  New-Item -ItemType Directory -Force -Path $Target | Out-Null

  if ($src -and (Test-Path $dst)) {
    $backup = "$dst.bak.$((Get-Date).ToString('yyyyMMddHHmmss'))"
    Move-Item $dst $backup
    Write-Host "已备份旧版本: $backup"
  }

  if ($src) {
    New-Item -ItemType Directory -Force -Path $dst | Out-Null
    Copy-Item "$src\*" $dst -Recurse -Force -Exclude @("*.bak.*")
  }

  $cfg = Join-Path $dst "config.json"
  if (-not (Test-Path $cfg)) {
    Copy-Item (Join-Path $dst "config.example.json") $cfg
    Write-Host "已生成 config.json —— 请按本机路径修改后再用。"
    Write-Host "  notepad `"$cfg`""
  }
}

# ---------- 体检（每次都跑） ----------
Write-Host ""
Write-Host "检查素材目录..." -ForegroundColor Cyan
Test-SkillDirs -ConfigPath (Join-Path $dst "config.json")

Write-Host ""
Write-Host "完成。调用方式：" -ForegroundColor Green
Write-Host "  /podcast-pipeline <选题标题>"
