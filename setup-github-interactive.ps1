# Script interativo para criar repositório no GitHub
# Solicita token e username de forma segura

Write-Host "🚀 Configuração do Repositório GitHub - SaaS Educação" -ForegroundColor Green
Write-Host ""

# Solicitar token do GitHub
Write-Host "📝 Para criar o repositório, você precisa de um GitHub Personal Access Token" -ForegroundColor Yellow
Write-Host "   Acesse: https://github.com/settings/tokens" -ForegroundColor Cyan
Write-Host "   Clique em 'Generate new token (classic)' e marque a permissão 'repo'" -ForegroundColor Cyan
Write-Host ""

$token = Read-Host "🔑 Cole seu GitHub Personal Access Token" -AsSecureString
$tokenPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($token))

if ([string]::IsNullOrWhiteSpace($tokenPlain)) {
    Write-Host "❌ Token não fornecido. Operação cancelada." -ForegroundColor Red
    exit 1
}

# Solicitar username (opcional, pode ser obtido do token)
$username = Read-Host "👤 Digite seu username do GitHub (ou pressione Enter para detectar automaticamente)"

$repositoryName = "SaaS-Educacao"
$description = "Sistema de Gestão Escolar Municipal"

Write-Host ""
Write-Host "🚀 Criando repositório no GitHub..." -ForegroundColor Green

# Se o username não foi fornecido, tentar obter do token
if ([string]::IsNullOrWhiteSpace($username)) {
    try {
        $headers = @{
            "Authorization" = "token $tokenPlain"
            "Accept" = "application/vnd.github.v3+json"
        }
        $userResponse = Invoke-RestMethod -Uri "https://api.github.com/user" -Headers $headers -Method Get
        $username = $userResponse.login
        Write-Host "✅ Username detectado: $username" -ForegroundColor Green
    } catch {
        Write-Host "❌ Erro ao obter username. Por favor, forneça o username manualmente." -ForegroundColor Red
        $username = Read-Host "👤 Digite seu username do GitHub"
    }
}

# Criar repositório via API
$body = @{
    name = $repositoryName
    description = $description
    private = $false
    auto_init = $false
} | ConvertTo-Json

$headers = @{
    "Authorization" = "token $tokenPlain"
    "Accept" = "application/vnd.github.v3+json"
}

try {
    Write-Host "📦 Criando repositório '$repositoryName'..." -ForegroundColor Yellow
    $response = Invoke-RestMethod -Uri "https://api.github.com/user/repos" -Headers $headers -Method Post -Body $body -ContentType "application/json"
    
    Write-Host "✅ Repositório criado com sucesso!" -ForegroundColor Green
    Write-Host "🔗 URL: $($response.html_url)" -ForegroundColor Cyan
    
    # Configurar remote
    $remoteUrl = "https://github.com/$username/$repositoryName.git"
    Write-Host "📡 Configurando remote..." -ForegroundColor Yellow
    
    # Remover remote se já existir
    $existingRemote = git remote get-url origin 2>$null
    if ($existingRemote) {
        git remote remove origin
        Write-Host "   Removido remote existente" -ForegroundColor Gray
    }
    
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
    $errorMessage = $_.Exception.Message
    Write-Host $errorMessage -ForegroundColor Red
    
    if ($_.Exception.Response.StatusCode -eq 422) {
        Write-Host ""
        Write-Host "💡 O repositório pode já existir. Tentando configurar remote e fazer push..." -ForegroundColor Yellow
        
        $remoteUrl = "https://github.com/$username/$repositoryName.git"
        
        # Remover remote se já existir
        $existingRemote = git remote get-url origin 2>$null
        if ($existingRemote) {
            git remote remove origin
        }
        
        git remote add origin $remoteUrl
        
        try {
            git push -u origin main
            Write-Host "✅ Arquivos enviados com sucesso!" -ForegroundColor Green
            Write-Host "🔗 Acesse: https://github.com/$username/$repositoryName" -ForegroundColor Cyan
        } catch {
            Write-Host "❌ Erro ao fazer push:" -ForegroundColor Red
            Write-Host $_.Exception.Message -ForegroundColor Red
            Write-Host ""
            Write-Host "💡 Verifique se o repositório existe no GitHub e se você tem permissões." -ForegroundColor Yellow
        }
    } elseif ($_.Exception.Response.StatusCode -eq 401) {
        Write-Host ""
        Write-Host "❌ Token inválido ou expirado. Verifique seu GitHub Personal Access Token." -ForegroundColor Red
    }
}

# Limpar token da memória
$tokenPlain = $null
[Runtime.InteropServices.Marshal]::ZeroFreeBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($token))

