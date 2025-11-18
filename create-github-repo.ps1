# Script para criar repositório no GitHub e fazer push
# Requer: GitHub Personal Access Token com permissão 'repo'

param(
    [Parameter(Mandatory=$true)]
    [string]$GitHubToken,
    
    [Parameter(Mandatory=$false)]
    [string]$GitHubUsername,
    
    [Parameter(Mandatory=$false)]
    [string]$RepositoryName = "SaaS-Educacao",
    
    [Parameter(Mandatory=$false)]
    [string]$Description = "Sistema de Gestão Escolar Municipal"
)

Write-Host "🚀 Criando repositório no GitHub..." -ForegroundColor Green

# Se o username não foi fornecido, tentar obter do token
if (-not $GitHubUsername) {
    try {
        $headers = @{
            "Authorization" = "token $GitHubToken"
            "Accept" = "application/vnd.github.v3+json"
        }
        $userResponse = Invoke-RestMethod -Uri "https://api.github.com/user" -Headers $headers -Method Get
        $GitHubUsername = $userResponse.login
        Write-Host "✅ Username detectado: $GitHubUsername" -ForegroundColor Green
    } catch {
        Write-Host "❌ Erro ao obter username. Por favor, forneça o parâmetro -GitHubUsername" -ForegroundColor Red
        exit 1
    }
}

# Criar repositório via API
$body = @{
    name = $RepositoryName
    description = $Description
    private = $false
    auto_init = $false
} | ConvertTo-Json

$headers = @{
    "Authorization" = "token $GitHubToken"
    "Accept" = "application/vnd.github.v3+json"
}

try {
    Write-Host "📦 Criando repositório '$RepositoryName'..." -ForegroundColor Yellow
    $response = Invoke-RestMethod -Uri "https://api.github.com/user/repos" -Headers $headers -Method Post -Body $body -ContentType "application/json"
    
    Write-Host "✅ Repositório criado com sucesso!" -ForegroundColor Green
    Write-Host "🔗 URL: $($response.html_url)" -ForegroundColor Cyan
    
    # Configurar remote
    $remoteUrl = "https://github.com/$GitHubUsername/$RepositoryName.git"
    Write-Host "📡 Configurando remote..." -ForegroundColor Yellow
    
    # Remover remote se já existir
    git remote remove origin 2>$null
    
    # Adicionar remote
    git remote add origin $remoteUrl
    
    Write-Host "✅ Remote configurado!" -ForegroundColor Green
    
    # Fazer push
    Write-Host "📤 Enviando arquivos para o GitHub..." -ForegroundColor Yellow
    git push -u origin main
    
    Write-Host ""
    Write-Host "🎉 Repositório criado e arquivos enviados com sucesso!" -ForegroundColor Green
    Write-Host "🔗 Acesse: $($response.html_url)" -ForegroundColor Cyan
    
} catch {
    Write-Host "❌ Erro ao criar repositório:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    
    if ($_.Exception.Response.StatusCode -eq 422) {
        Write-Host ""
        Write-Host "💡 O repositório pode já existir. Tentando configurar remote e fazer push..." -ForegroundColor Yellow
        
        $remoteUrl = "https://github.com/$GitHubUsername/$RepositoryName.git"
        git remote remove origin 2>$null
        git remote add origin $remoteUrl
        
        try {
            git push -u origin main
            Write-Host "✅ Arquivos enviados com sucesso!" -ForegroundColor Green
        } catch {
            Write-Host "❌ Erro ao fazer push. Verifique se o repositório existe no GitHub." -ForegroundColor Red
        }
    }
}

