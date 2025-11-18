# Script para configurar o repositório GitHub
# Execute este script após criar o repositório no GitHub

param(
    [Parameter(Mandatory=$true)]
    [string]$GitHubUsername,
    
    [Parameter(Mandatory=$false)]
    [string]$RepositoryName = "SaaS-Educacao"
)

Write-Host "🚀 Configurando repositório GitHub..." -ForegroundColor Green

# Adicionar remote origin
$remoteUrl = "https://github.com/$GitHubUsername/$RepositoryName.git"
Write-Host "📡 Adicionando remote: $remoteUrl" -ForegroundColor Yellow

git remote add origin $remoteUrl

# Verificar se foi adicionado corretamente
Write-Host "✅ Remote adicionado com sucesso!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Próximos passos:" -ForegroundColor Cyan
Write-Host "1. Certifique-se de que o repositório '$RepositoryName' foi criado no GitHub" -ForegroundColor White
Write-Host "2. Execute: git branch -M main" -ForegroundColor White
Write-Host "3. Execute: git push -u origin main" -ForegroundColor White

