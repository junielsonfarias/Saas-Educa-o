# 🎯 PROMPT MESTRE - Sistema de Gestão Escolar Municipal

## 📋 DOCUMENTO CONSOLIDADO PARA DESENVOLVIMENTO

**Versão:** 1.0 Final  
**Data:** Novembro 2024  
**Status:** ✅ Aprovado para Implementação

---

## 🎯 VISÃO GERAL DO PROJETO

### **Objetivo:**
Desenvolver sistema completo de gestão escolar para redes municipais de educação, cobrindo desde matrículas até emissão de históricos escolares, com foco em usabilidade, performance e conformidade legal.

### **Público-Alvo:**
- Secretarias Municipais de Educação
- Escolas da Rede Municipal
- Professores, Diretores, Coordenadores
- Alunos e Responsáveis (fase futura - mobile)

### **Diferencial:**
- 100% digital (paperless)
- Interface responsiva e intuitiva
- Importação robusta de dados legado
- Wizard automático de virada de ano
- Gestão inteligente de vagas
- Exportações assíncronas

---

## 🏗️ ARQUITETURA TÉCNICA

### **Modelo de Deployment:**
- **Single-tenant:** 1 instalação por município
- **Ambientes:** Produção + Homologação separados
- **Backup:** Automático 12/12h, retenção 30 dias

### **Stack Tecnológica:**

**Backend:**
```
- Runtime: Node.js 20 LTS
- Framework: NestJS 10+
- ORM: Prisma 5+
- Database: PostgreSQL 15+
- Cache/Queue: Redis 7+
- Queue: BullMQ (apenas exportações)
- Validation: class-validator + class-transformer
- Auth: JWT + Refresh Tokens
- Logging: Winston
- Monitoring: Sentry + Prometheus
```

**Frontend:**
```
- Framework: Next.js 14 (App Router)
- UI Library: React 18
- Language: TypeScript 5+
- UI Components: shadcn/ui
- Styling: Tailwind CSS 3+
- Forms: React Hook Form + Zod
- State: Zustand (global) + React Query (server)
- Tables: TanStack Table
- Charts: Recharts
- PDF: @react-pdf/renderer ou jsPDF
```

**DevOps:**
```
- Containers: Docker + Docker Compose
- Reverse Proxy: Nginx
- CI/CD: GitHub Actions
- Monitoring: Grafana + Prometheus
- Error Tracking: Sentry
- Logs: Winston + Loki (opcional)
```

---

## 📊 MÓDULOS DO SISTEMA

### **Core (Fase 1 - MVP):**
1. ✅ Autenticação e Permissões
2. ✅ Cadastro de Pessoas
3. ✅ Instituição e Escolas
4. ✅ Cursos e Séries
5. ✅ Alunos e Responsáveis
6. ✅ Professores e Servidores
7. ✅ Matrículas e Enturmação
8. ✅ Lançamento de Notas/Frequência
9. ✅ Calendário Escolar
10. ✅ Documentos Básicos (Boletim, Declarações)

### **Avançado (Fase 2):**
11. ✅ Histórico Escolar Completo
12. ✅ Relatórios Gerenciais
13. ✅ Dashboard de Vagas
14. ✅ Importação em Massa
15. ✅ Exportações Assíncronas
16. ✅ Wizard de Virada de Ano
17. ✅ Auditoria Avançada

### **Refinamento (Fase 3):**
18. ✅ Otimizações de Performance
19. ✅ Módulo AEE/Inclusão
20. ✅ Exportação Censo INEP
21. ✅ Melhorias de UX/Acessibilidade

---

## 🔑 DECISÕES CRÍTICAS

### **1. Número de Matrícula:**
- Formato: `EDU00001` (prefixo + 5 dígitos)
- Geração: Automática via sequence/trigger no PostgreSQL
- Características: Único, permanente, não muda em transferências
- Momento: Após finalizar matrícula (status ACTIVE)

### **2. Tipos de Frequência (Configurável por Turma):**
```typescript
enum AttendanceType {
  UNIFIED_DAILY      // 1 presença por dia (Creche ao 5º ano)
  BY_COMPONENT       // Por disciplina (6º ao 9º ano)
  BY_CLASS_PERIOD    // Por aula individual (raro)
}
```

### **3. Recuperação de Notas:**
**Recuperação Paralela (obrigatória):**
- 1 oportunidade por bimestre
- Substitui menor nota OU mantém original (sempre maior)

**Recuperação Final:**
- Apenas disciplinas sem média
- Substitui menor das 4 notas do ano

### **4. Média Ponderada Configurável:**
```typescript
// Exemplo: São Sebastião da Boa Vista
formula: "(E1*2 + E2*3 + E3*2 + E4*3) / 10"
weights: {E1: 2, E2: 3, E3: 2, E4: 3}
```

### **5. Progressão Parcial:**
- Aluno **SEMPRE avança** de série
- Cursa **TODAS** disciplinas reprovadas em dependência
- Turmas específicas no contraturno
- Limite configurável serve apenas para alertas

### **6. Rematrícula (Dual Flow):**
**Rematrícula Segura:**
- Após histórico processado
- Status: ACTIVE direto

**Rematrícula Provisória:**
- Antes de processar histórico
- Status: PROVISIONAL
- Confirma/cancela após processamento

### **7. Exportações:**
- **Assíncronas** via BullMQ
- Formatos: PDF, Excel, CSV, Word
- Limite: 10.000 registros por vez
- Disponibilidade: 24h após geração

### **8. Perfis de Usuário:**
1. **Secretário Municipal:** Acesso total (todas escolas)
2. **Diretor de Escola:** Acesso completo (sua escola)
3. **Coordenador Pedagógico:** Lançamento notas + relatórios
4. **Secretário Escolar:** Operacional (matrículas + notas)
5. **Professor:** Apenas suas turmas/disciplinas

### **9. Auditoria:**
**Registra:**
- Alterações de notas/frequência
- Login/logout
- Visualizações de dados sensíveis
- Criação/exclusão de registros
- Exportações
- Alterações de configurações

**Interface:** Tela de consulta acessível a Admin e Diretor

### **10. Validações de Horário:**
- Detecta conflitos (professor, sala, aluno)
- **Alerta mas não bloqueia**
- Dashboard de conflitos para resolução

---

## 📐 REGRAS DE NEGÓCIO PRINCIPAIS

### **Matrículas:**
✅ **Permitido:**
- Regular + Profissionalizante (simultâneo)
- Série atual + Dependências (simultâneo)

❌ **Bloqueado:**
- Regular + EJA (simultâneo)

### **Frequência:**
- Mínimo: **75%** (LDB)
- Aluno com média boa + baixa frequência: **Análise caso a caso** (não reprova automaticamente)

### **Aprovação:**
- Nota mínima: **5.0** (configurável)
- Progressão: **Continuada** (sempre avança)
- Dependências: **Sem limite** (cursa todas no contraturno)

### **Prazos de Lançamento:**
- Automático: **15 dias** após fim do bimestre
- Vencido: **Alerta mas permite** lançamento
- Auditoria registra lançamentos fora do prazo

### **Documentos:**
- Geração: **Em tempo real** (reflete dados atuais)
- Assinatura: **Manual** (impressão em branco)
- Sem versionamento de PDFs

---

## 💾 SCHEMA PRISMA - PRINCIPAIS ENTIDADES

### **Core:**
```prisma
model Person {}          // Base: alunos, professores, responsáveis
model Student {}         // registration_number: EDU00001
model Teacher {}         
model Guardian {}        
model User {}            // Autenticação

model Institution {}     // Secretaria Municipal
model School {}          // Escolas da rede
model Course {}          // Cursos oferecidos
model Grade {}           // Séries/Anos
model Class {}           // Turmas (código manual)
```

### **Acadêmico:**
```prisma
model Enrollment {
  status: ACTIVE | PROVISIONAL | CONFIRMED | TRANSFERRED...
}
model ClassEnrollment {} // Enturmação (pode ter múltiplas)
model StudentGrade {
  gradeValue
  recoveryGrade           // Recuperação paralela
  parallelRecoveryGrade   // Recuperação final
  finalExamGrade
  finalAverage
  attendancePercentage
}
```

### **Configuração:**
```prisma
model EvaluationRule {
  gradeSystemType      // NUMERIC | CONCEPTUAL
  minimumGradeApproval // 5.0 default
  averageFormulaId     // Fórmula customizada
}

model GradeSchool {
  evaluationType     // NUMERIC | CONCEPTUAL | MIXED | DESCRIPTIVE_ONLY
  attendanceType     // UNIFIED_DAILY | BY_COMPONENT | BY_CLASS_PERIOD
  evaluationPeriods  // JSON: {periods: 4, type: "BIMESTRAL"}
}
```

### **Exportação:**
```prisma
model ExportJob {
  exportType  // PDF | EXCEL | CSV | WORD
  status      // PENDING | PROCESSING | COMPLETED | FAILED
  fileUrl
  expiresAt   // 24h
}
```

---

## 🎨 PADRÕES DE DESIGN

### **Backend (NestJS):**
```
src/
├── modules/
│   ├── auth/
│   ├── students/
│   │   ├── domain/           # Entities & Value Objects
│   │   ├── application/      # Use Cases
│   │   ├── infrastructure/   # Repositories & Adapters
│   │   └── presentation/     # Controllers
│   ├── enrollments/
│   └── ...
├── shared/
│   ├── guards/
│   ├── decorators/
│   ├── interceptors/
│   ├── filters/
│   └── utils/
└── config/
```

**Arquitetura:** Hexagonal (Ports & Adapters)

### **Frontend (Next.js):**
```
app/
├── (auth)/
│   ├── login/
│   └── esqueci-senha/
├── (dashboard)/
│   ├── layout.tsx              # Sidebar + Header
│   ├── alunos/
│   │   ├── page.tsx            # Lista
│   │   ├── novo/
│   │   └── [id]/
│   │       ├── page.tsx        # Detalhes
│   │       └── editar/
│   ├── matriculas/
│   ├── turmas/
│   ├── notas/
│   └── ...
├── components/
│   ├── ui/                     # shadcn/ui
│   ├── forms/
│   ├── tables/
│   └── shared/
├── lib/
│   ├── api/                    # API client
│   ├── hooks/                  # Custom hooks
│   ├── utils/
│   └── validations/            # Zod schemas
└── stores/                     # Zustand stores
```

---

## 🔐 SEGURANÇA

### **Autenticação:**
- JWT (access token): 15 minutos
- Refresh token: 7 dias
- Stored: httpOnly cookies

### **Autorização:**
- RBAC (Role-Based Access Control)
- Permissões granulares por módulo/ação
- Guards em todas as rotas

### **Senhas:**
- Mínimo 8 caracteres
- 1 maiúscula, 1 minúscula, 1 número
- Bcrypt hash (salt rounds: 12)
- Não expira
- Não repete últimas 3
- Bloqueio: 5 tentativas / 30 min

### **Dados Sensíveis:**
- HTTPS obrigatório
- Auditoria de visualizações
- Soft delete (nunca deleta definitivamente)
- Criptografia em trânsito e repouso

---

## ⚡ PERFORMANCE

### **Backend:**
- Connection pooling (max 20)
- Índices estratégicos
- Eager/Lazy loading apropriado
- N+1 prevention
- Cache Redis para queries frequentes

### **Frontend:**
- Code splitting
- Lazy loading de rotas
- Virtual scrolling (listas >100 itens)
- Debouncing em buscas (300ms)
- Image optimization
- Paginação: 50 itens padrão

### **Cache Strategy:**
```
- Relatórios históricos: Cache 24h
- Listagens: Cache 5min
- Dashboards: Cache 10min
- Invalidação: On data change
```

---

## 📱 RESPONSIVIDADE

### **Breakpoints (Tailwind):**
```
sm: 640px   // Mobile landscape
md: 768px   // Tablet
lg: 1024px  // Desktop
xl: 1280px  // Large desktop
2xl: 1536px // Extra large
```

### **Design:**
- Mobile-first approach
- Touch-friendly (44px mínimo)
- Menus colapsáveis em mobile
- Tabelas com scroll horizontal
- Formulários empilhados em mobile

---

## 🧪 TESTES

### **Cobertura Mínima:**
- Unit tests: 70%
- Integration tests: 50%
- E2E tests: Critical paths

### **Ferramentas:**
- Jest (unit/integration)
- Testing Library (React)
- Playwright ou Cypress (E2E)

---

## 📚 DOCUMENTAÇÃO

### **Obrigatória:**
- [ ] README.md completo
- [ ] API documentation (Swagger/OpenAPI)
- [ ] Schema ER atualizado
- [ ] Deployment guide
- [ ] Environment variables
- [ ] Backup/restore procedures
- [ ] Manual do usuário
- [ ] Troubleshooting guide

---

## 🚀 DEPLOYMENT

### **Docker Compose (Produção):**
```yaml
services:
  nginx:
    image: nginx:alpine
    ports: ["80:80", "443:443"]
  
  app:
    build: .
    replicas: 2
    environment:
      NODE_ENV: production
      DATABASE_URL: ...
      REDIS_URL: ...
  
  postgres:
    image: postgres:15-alpine
    volumes:
      - pg_data:/var/lib/postgresql/data
  
  redis:
    image: redis:7-alpine
  
  worker:
    build: .
    command: npm run worker
```

### **CI/CD Pipeline:**
```
1. Push to main
2. Run tests
3. Build Docker images
4. Push to registry
5. Deploy to homologação
6. Run E2E tests
7. Manual approval
8. Deploy to produção
9. Health checks
10. Rollback if needed
```

---

## 📊 MONITORAMENTO

### **Métricas Essenciais:**
- Request rate (req/s)
- Error rate (%)
- Response time (p95, p99)
- Active users
- DB connections
- Cache hit rate
- Queue length (BullMQ)

### **Alertas:**
- Error rate > 1%
- Response time > 2s (p95)
- DB connections > 18
- Disk usage > 80%
- Memory usage > 85%

---

## 🎯 DEFINIÇÃO DE PRONTO (DoD)

### **Feature está pronta quando:**
- [ ] Código implementado e revisado
- [ ] Testes unitários passando
- [ ] Testes de integração passando
- [ ] Documentação atualizada
- [ ] UI responsiva testada
- [ ] Performance aceitável (<2s)
- [ ] Auditoria implementada
- [ ] Validações de negócio OK
- [ ] Deploy em homologação OK
- [ ] Product Owner aprovou

---

## 📞 CONTATOS E RECURSOS

### **Documentos Relacionados:**
- `DECISOES_CONSOLIDADAS.md` - 52 decisões documentadas
- `DIAGRAMAS_ATUALIZADOS.md` - Diagramas ER e fluxos
- `ROADMAP_IMPLEMENTACAO.md` - Plano de 3 fases
- `prisma_schema_inicial.prisma` - Schema do banco

### **Links Úteis:**
- NestJS: https://nestjs.com
- Next.js: https://nextjs.org
- Prisma: https://prisma.io
- shadcn/ui: https://ui.shadcn.com
- Tailwind: https://tailwindcss.com

---

## ✅ CHECKLIST DE INÍCIO

Antes de começar o desenvolvimento:

- [ ] Ler todas as 52 decisões consolidadas
- [ ] Revisar diagramas ER
- [ ] Entender fluxos principais
- [ ] Configurar ambiente de desenvolvimento
- [ ] Criar repositório Git
- [ ] Setup Docker Compose
- [ ] Inicializar NestJS + Prisma
- [ ] Inicializar Next.js
- [ ] Criar primeiro schema Prisma
- [ ] Primeira migração
- [ ] Setup CI/CD básico
- [ ] Alinhar equipe sobre padrões

---

**Documento aprovado para desenvolvimento**  
**Versão:** 1.0 Final  
**Data:** Novembro 2024  
**Bons códigos! 🚀**
