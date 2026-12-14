# StockFlow Enterprise - One-Command Setup Script (Windows PowerShell)
$ErrorActionPreference = "Stop"

Write-Host "1. Installing Laravel dependencies..." -ForegroundColor Cyan
Push-Location "$PSScriptRoot\backend"
if (!(Test-Path ".env")) { Copy-Item ".env.example" ".env" }
composer install --no-interaction
php artisan migrate --force
php artisan db:seed --force
Pop-Location

Write-Host "2. Installing Frontend dependencies & building..." -ForegroundColor Cyan
Push-Location "$PSScriptRoot"
npm install
npm run build
Pop-Location

Write-Host "Setup selesai! Jalankan backend (php artisan serve --port=8000) dan frontend (npm run dev)." -ForegroundColor Green
