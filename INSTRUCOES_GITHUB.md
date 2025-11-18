# 📋 Instruções para Criar Repositório no GitHub

## Opção 1: Usando o Script Automático (Recomendado)

### Pré-requisitos:
1. Ter um **GitHub Personal Access Token** com permissão `repo`
   - Acesse: https://github.com/settings/tokens
   - Clique em "Generate new token (classic)"
   - Marque a permissão `repo`
   - Copie o token gerado

### Executar o script:

```powershell
.\create-github-repo.ps1 -GitHubToken "seu_token_aqui" -GitHubUsername "seu_usuario"
```

O script irá:
- ✅ Criar o repositório "SaaS-Educacao" no GitHub
- ✅ Configurar o remote origin
- ✅ Fazer push de todos os arquivos

---

## Opção 2: Criar Manualmente no GitHub

### Passo 1: Criar o Repositório no GitHub

1. Acesse https://github.com/new
2. Nome do repositório: `SaaS-Educacao`
3. Descrição: `Sistema de Gestão Escolar Municipal`
4. Escolha **Público** ou **Privado**
5. **NÃO** marque "Initialize this repository with a README"
6. Clique em "Create repository"

### Passo 2: Configurar o Remote e Fazer Push

Execute os seguintes comandos (substitua `SEU_USUARIO` pelo seu username do GitHub):

```powershell
# Adicionar remote
git remote add origin https://github.com/SEU_USUARIO/SaaS-Educacao.git

# Verificar branch atual
git branch

# Se estiver em 'master', renomear para 'main'
git branch -M main

# Fazer push
git push -u origin main
```

---

## Opção 3: Usando o Script de Setup (após criar manualmente)

Se você já criou o repositório manualmente no GitHub:

```powershell
.\setup-github.ps1 -GitHubUsername "seu_usuario" -RepositoryName "SaaS-Educacao"
```

Depois execute:
```powershell
git push -u origin main
```

---

## ✅ Verificação

Após qualquer uma das opções, verifique se tudo está correto:

```powershell
# Verificar remote configurado
git remote -v

# Verificar status
git status

# Verificar branches
git branch -a
```

O repositório deve estar disponível em:
`https://github.com/SEU_USUARIO/SaaS-Educacao`

