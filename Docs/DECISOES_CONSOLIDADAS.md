# 📋 DECISÕES CONSOLIDADAS - SISTEMA DE GESTÃO ESCOLAR MUNICIPAL

## 📅 Data: Novembro 2024
## 🎯 Total de Decisões: 52

---

## 🏗️ CATEGORIA 1: ARQUITETURA E INFRAESTRUTURA (Decisões 1-10, 21)

### ✅ Decisão 1: App Mobile
**Decisão:** Deixar para fase futura
**Impacto:** API será preparada para consumo mobile, mas app não será desenvolvido agora
**Implementação:** Arquitetura REST API com documentação OpenAPI/Swagger

### ✅ Decisão 2: Processamento
**Decisão:** Operações síncronas (sem filas)
**Exceção:** Exportações serão assíncronas (Decisão 32)
**Impacto:** Arquitetura mais simples, mas loading states precisam ser bem implementados
**Implementação:** Feedback visual claro para operações longas

### ✅ Decisão 3: Integrações Externas
**Decisão:** Nenhuma integração externa
**Impacto:** Sistema autocontido, sem dependências de terceiros
**Implementação:** APIs externas apenas para validação (ViaCEP opcional)

### ✅ Decisão 4: Armazenamento de Arquivos
**Decisão:** PostgreSQL (bytea)
**Limite:** 5MB por arquivo
**Impacto:** Backups maiores, mas sem dependência de S3/storage externo
**Implementação:** Campo bytea no Prisma + validação de tamanho

### ✅ Decisão 5: Controle de Frequência
**Decisão:** 3 tipos configuráveis por turma
- **UNIFIED_DAILY:** 1 presença por dia (Creche ao 5º ano)
- **BY_COMPONENT:** Por disciplina (6º ao 9º ano)
- **BY_CLASS_PERIOD:** Por aula individual (casos específicos)
**Impacto:** Interface de lançamento adapta-se automaticamente
**Implementação:** Enum AttendanceType no Schema + lógica condicional

### ✅ Decisão 6: Matrículas Simultâneas
**Decisão:** 
- ✅ Permitir: Regular + Profissionalizante
- ✅ Permitir: Série atual + Dependências
- ❌ Bloquear: Regular + EJA
**Impacto:** Validações na criação de matrícula
**Implementação:** Business rules no service layer

### ✅ Decisão 7: Número de Matrícula
**Decisão:** `EDU` + 5 dígitos sequenciais (ex: EDU00001)
**Características:**
- Único e permanente por aluno
- Gerado automaticamente pelo banco após finalizar matrícula
- Não muda em transferências
**Impacto:** Trigger/sequence no PostgreSQL
**Implementação:** 
```sql
CREATE SEQUENCE student_registration_seq START 1;
-- Trigger após INSERT na tabela Enrollment (status ACTIVE)
```

### ✅ Decisão 8: Transferência entre Escolas
**Decisão:** Encerra matrícula na origem + Nova na destino
**Mantém:** Mesmo registrationNumber do Student
**Impacto:** Histórico completo por escola mantido
**Implementação:** Status TRANSFERRED + nova Enrollment

### ✅ Decisão 9: Rematrícula
**Decisão:** Dois fluxos disponíveis
1. **Rematrícula Segura:** Após histórico processado (ACTIVE)
2. **Rematrícula Provisória:** Antecipada com status PROVISIONAL
**Impacto:** Enum EnrollmentStatus adicional + dashboard de pendências
**Implementação:** Workflow condicional + notificações

### ✅ Decisão 10: Backup
**Decisão:**
- Frequência: A cada 12 horas
- Retenção: 30 dias
- Restauração: Interface para administrador
**Impacto:** Script de backup automatizado + interface de restore
**Implementação:** Cron job + pg_dump + interface admin

### ✅ Decisão 21: Multi-tenant
**Decisão:** Single-tenant (1 instalação por município)
**Impacto:** 
- Sem tenant_id nas tabelas
- Segurança simplificada
- Customizações livres
**Implementação:** Banco dedicado por município

---

## 📚 CATEGORIA 2: AVALIAÇÃO E PEDAGOGIA (Decisões 11-20)

### ✅ Decisão 11: Recuperação Paralela e Final
**Decisão:**
**Recuperação Paralela:**
- Obrigatória em todos os bimestres
- Substitui menor nota OU mantém original (sempre maior)
- 1 oportunidade por bimestre

**Recuperação Final:**
- Apenas disciplinas sem média
- Substitui menor das 4 notas do ano
- Segunda chance após recuperação paralela

**Impacto:** Campos adicionais no StudentGrade
**Implementação:**
```prisma
model StudentGrade {
  gradeValue            Decimal?
  recoveryGrade         Decimal?  // Recuperação paralela
  parallelRecoveryGrade Decimal?  // Recuperação final
  finalExamGrade        Decimal?
  finalAverage          Decimal?
}
```

### ✅ Decisão 12: Média Ponderada
**Decisão:** Configurável por fórmula
**Exemplo (São Sebastião da Boa Vista):**
```
(E1×2 + E2×3 + E3×2 + E4×3) / 10
```
**Impacto:** Tabela AverageFormula com campo de fórmula
**Implementação:** Parser de expressões matemáticas + validação

### ✅ Decisão 13: Nota Mínima para Aprovação
**Decisão:** 
- Padrão: 5.0
- Configurável por regra de avaliação
**Impacto:** Campo minimumGradeApproval em EvaluationRule
**Implementação:** Validação na aprovação

### ✅ Decisão 14: Frequência Mínima
**Decisão:** 
- Mínimo: 75% (LDB)
- Aluno com média boa + baixa frequência: Análise caso a caso
**Impacto:** Não reprova automaticamente
**Implementação:** Status WARNING + decisão manual coordenação

### ✅ Decisão 15: Tipo de Avaliação
**Decisão:** Configurável por série
**Opções:**
- NUMERIC (0-10)
- CONCEPTUAL (A, B, C, D, E)
- MIXED (Nota + Conceito)
- DESCRIPTIVE_ONLY (Só parecer - Ed. Infantil)
**Impacto:** Campo evaluationType em GradeSchool
**Implementação:**
```prisma
enum EvaluationType {
  NUMERIC
  CONCEPTUAL
  MIXED
  DESCRIPTIVE_ONLY
}
```

### ✅ Decisão 16: Dependência e Progressão Parcial
**Decisão:** 
- Aluno SEMPRE avança de série
- Cursa TODAS disciplinas reprovadas em dependência
- Limite configurável serve apenas para controle
- Dependências no contraturno (turma específica)
**Impacto:** Múltiplas ClassEnrollment por aluno
**Implementação:** Enturmação simultânea em turma regular + dependência

### ✅ Decisão 17: Responsáveis e Dados de Saúde
**Decisão:**
- Responsáveis: Mínimo 1 obrigatório
- Dados de saúde: Opcionais
**Impacto:** Validação no cadastro de aluno
**Implementação:** Required validation no form

### ✅ Decisão 18: Assinatura em Documentos
**Decisão:** Impressão em branco (assinatura manual)
**Impacto:** Sem necessidade de certificado digital
**Implementação:** PDF com espaço para assinatura física

### ✅ Decisão 19: Calendário Escolar
**Decisão:** Cadastro manual por escola
**Características:**
- Escola define dias letivos
- Pode marcar sábados/feriados como letivos
- Sem importação automática de feriados
**Impacto:** Interface simples de calendário
**Implementação:** CRUD de eventos + marcação de dias letivos

### ✅ Decisão 20: Dashboards
**Decisão:** Aprovados conforme sugeridos
**Por perfil:**
- Secretário Municipal: Visão geral da rede
- Diretor: Dados da escola
- Coordenador Pedagógico: Acompanhamento turmas
- Professor: Suas turmas e pendências
**Impacto:** Dashboards customizados por role
**Implementação:** Componentes React condicionais

---

## 💾 CATEGORIA 3: DADOS E IMPORTAÇÃO (Decisões 22-24)

### ✅ Decisão 22: Importação de Dados
**Decisão:** Módulo de importação robusto
**Funcionalidades:**
- Upload Excel/CSV
- Preview antes de importar
- Validações em tempo real
- Log de erros linha a linha
- Rollback em caso de erro
- Templates para download
- Mapeamento de colunas flexível
**Impacto:** Módulo dedicado de importação
**Implementação:** Parser de planilhas + validação + transaction

### ✅ Decisão 23: Versionamento de Documentos
**Decisão:** Documentos refletem dados atuais
**Características:**
- Sem versionamento de PDFs
- Reimpressão sempre atualizada
- Auditoria rastreia alterações
**Impacto:** Geração de PDF em tempo real
**Implementação:** Template engine + dados do banco

### ✅ Decisão 24: Turmas Multi-seriadas
**Decisão:** Interface agrupa alunos por série
**Características:**
- Professor lança notas separadas por série
- Cada série tem suas avaliações
- Interface visual clara de agrupamento
**Impacto:** Campo isMultiGrade + UI condicional
**Implementação:** Agrupamento no frontend + validações

---

## 👥 CATEGORIA 4: USUÁRIOS E PERMISSÕES (Decisões 25-27, 33-34)

### ✅ Decisão 25: Lançamento de Notas
**Decisão:** 100% digital
**Quem pode lançar:**
- Professor (suas turmas/disciplinas)
- Secretário Escolar (qualquer turma da escola)
- Coordenador Pedagógico (qualquer turma da escola)
- Administrativo (conforme permissões)
**Impacto:** Sistema de permissões granular
**Implementação:** Guards + Role-based access control

### ✅ Decisão 26: Notificações
**Decisão:** Apenas dentro do sistema
**Características:**
- Sino/badge no header
- Dashboard de alertas dedicado
- Categorizados (crítico/aviso/info)
- Filtros e marcação lido/não lido
**Impacto:** Tabela de notificações + componente UI
**Implementação:** WebSocket opcional ou polling

### ✅ Decisão 27: Turno Integral
**Decisão:** 1 turma com shift = FULL_TIME
**Características:**
- Todas atividades na mesma turma
- Horário estendido
- Frequência conforme configuração
**Impacto:** Enum Shift incluindo FULL_TIME
**Implementação:** Lógica de horários estendidos

### ✅ Decisão 33: Coordenador Pedagógico
**Decisão:** Novo perfil de usuário
**Permissões:**
- ✅ Ver todas turmas da escola
- ✅ Lançar/editar notas de qualquer turma
- ✅ Lançar/editar frequência
- ✅ Ver relatórios pedagógicos
- ✅ Dashboard de acompanhamento
- ❌ Editar estrutura da escola
- ❌ Fazer matrículas
- ❌ Gerenciar professores
**Impacto:** UserType adicional + permissões específicas
**Implementação:** Role COORDINATOR no sistema de permissões

### ✅ Decisão 34: Prazo de Lançamento
**Decisão:** 
- Prazo automático: 15 dias após fim do bimestre
- Sistema calcula baseado no calendário
- Vencido: Alerta mas permite lançamento
- Dashboard mostra turmas em atraso
**Impacto:** Cálculo automático + alertas visuais
**Implementação:** Job que verifica prazos diariamente

---

## 🗑️ CATEGORIA 5: MÓDULOS REMOVIDOS (Decisões 28-29, 35, 42)

### ❌ Decisão 28: Reuniões de Pais
**Decisão:** Não precisa - controlado externamente
**Impacto:** Sistema não gerencia reuniões
**Implementação:** N/A

### ❌ Decisão 29: Biblioteca e Transporte
**Decisão:** Remover ambos os módulos
**Impacto:** Sistema mais focado e enxuto
**Implementação:** Removido dos diagramas e schema

### ❌ Decisão 35: Módulo AEE/Inclusão
**Decisão:** Deixar para fase posterior
**Por enquanto:**
- Mantém campo PersonDisability
- Campo de observações
- Arquitetura preparada para expansão
**Impacto:** Implementação em Fase 3
**Implementação:** Schema já contempla, UI para depois

### ❌ Decisão 42: Alimentação Escolar
**Decisão:** Não precisa - controlado externamente
**Impacto:** Sem módulo de merenda
**Implementação:** N/A

---

## 📊 CATEGORIA 6: EXPORTAÇÃO E RELATÓRIOS (Decisões 30-32, 43-45)

### ✅ Decisão 30: Censo Escolar (INEP)
**Decisão:** Preparado na arquitetura, implementar em Fase 2
**Características:**
- Campos INEP já mapeados
- Códigos nos lugares certos
- Módulo de exportação futuro
**Impacto:** Schema pronto, funcionalidade depois
**Implementação:** Fase 2 do roadmap

### ✅ Decisão 31: Relatórios Prioritários
**Decisão:** TODOS os relatórios sugeridos
- Taxa de aprovação/reprovação
- Distorção idade-série
- Baixa frequência (<75%)
- Desempenho por disciplina
- Mapa de vagas
- Quantitativo por turno
- Alunos NEE
- Professores e carga horária
- Histórico de transferências
**Impacto:** Módulo robusto de relatórios
**Implementação:** Queries otimizadas + cache

### ✅ Decisão 32: Exportação de Dados
**Decisão:** 
**Formatos:** PDF, Excel, CSV, Word
**Processamento:** Assíncrono (fila de jobs)
**Limite:** 10.000 registros por exportação
**Características:**
- Processa em background
- Notifica quando pronto
- Download disponível por 24h
**Impacto:** BullMQ + Redis para filas (apenas exportações)
**Implementação:** Worker queue + gerador de arquivos

### ✅ Decisão 43: Templates de Documentos
**Decisão:** Templates prontos com geração automática
**Documentos:**
1. Declaração de matrícula
2. Declaração de vínculo
3. Atestado de frequência
4. Declaração de escolaridade
5. Declaração para trabalho
6. Nada consta
7. Histórico escolar
8. Boletim escolar
**Impacto:** Template engine + dados automáticos
**Implementação:** Handlebars/EJS + PDF generation

### ✅ Decisão 44: Personalização Visual
**Decisão:** Tela de configuração
**2 níveis:**
1. **Instituição:** Logo secretaria, brasão, dados gerais
2. **Escola:** Logo própria, dados específicos
**Impacto:** Upload de imagens + configurações
**Implementação:** CRUD de configurações + storage de imagens

### ✅ Decisão 45: Múltiplos Anos Ativos
**Decisão:** Sim, permite anos simultâneos
**Cenário:**
- Ano 2024 finalizando (notas sendo lançadas)
- Ano 2025 preparando (matrículas, turmas)
**Impacto:** Interface indica ano atual de trabalho
**Implementação:** Selector de ano + contexto global

---

## 📋 CATEGORIA 7: OPERACIONAL E VALIDAÇÕES (Decisões 36-41, 46-48)

### ✅ Decisão 36: LGPD e Retenção
**Decisão:**
**Consentimento:** Termo na ficha de matrícula (pasta física)
**Retenção:** Dados permanentes no sistema
**Exclusão:** Apenas inativar (nunca deletar)
**Impacto:** Soft delete + auditoria completa
**Implementação:** Campo isActive + preserved data

### ✅ Decisão 37: Código de Turma
**Decisão:** Cadastro manual
**Características:**
- Código: Manual pela secretaria (único)
- Nome/Sigla: Manual (ex: "1º A", "7º C")
- Sistema valida duplicidade
**Impacto:** Input manual + unique constraint
**Implementação:** Validation no form + DB constraint

### ✅ Decisão 38: Hierarquia de Acesso
**Decisão:** Confirmada
- Secretário Municipal: Todas escolas
- Diretor: Sua escola apenas
- Coordenador: Sua escola (pedagógico)
- Professor: Suas turmas
**Impacto:** Filtros por contexto de usuário
**Implementação:** Middleware de contexto + queries filtradas

### ✅ Decisão 39: Conflitos de Horário
**Decisão:** Alerta mas permite
**Conflitos detectados:**
- Professor em 2 turmas mesmo horário
- 2 turmas na mesma sala
- Aluno com aulas conflitantes
**Impacto:** Validação + alertas visuais
**Implementação:** Checker de conflitos + UI de alertas

### ✅ Decisão 40: Gestão de Vagas
**Decisão:** Dashboard completo
**Funcionalidades:**
- Mapa visual por escola/série/turno
- Alertas de ocupação (80%, 90%, 100%)
- Previsão de demanda (histórico)
- Relatórios gerenciais
- Gráficos evolutivos
- Lista de espera integrada
**Impacto:** Módulo analítico robusto
**Implementação:** Queries agregadas + charts

### ✅ Decisão 41: Performance
**Decisão:**
**Relatórios históricos:** Cache em Redis (atualiza diariamente)
**Listagens:** Paginação 50 itens
**Busca:** Múltiplos critérios (nome, CPF, matrícula, responsável)
**Índices:** Estratégicos conforme schema
**Impacto:** Redis para cache + índices otimizados
**Implementação:** Cache layer + indexed queries

### ✅ Decisão 46: Auditoria Completa
**Decisão:** Registrar tudo
**O que auditar:**
- ✅ Alteração de notas/frequência
- ✅ Login/logout
- ✅ Visualização de dados sensíveis
- ✅ Criação/exclusão de registros
- ✅ Exportação de relatórios
- ✅ Alteração de configurações
**Interface:** Tela de consulta no sistema
**Permissões:** Admin e Diretor
**Impacto:** Tabela AuditLog + UI de consulta
**Implementação:** Interceptor global + storage

### ✅ Decisão 47: Política de Senhas
**Decisão:** Moderada (equilíbrio)
**Requisitos:**
- Mínimo 8 caracteres
- 1 maiúscula, 1 minúscula, 1 número
- Caractere especial opcional
- Não expira
- Não repete últimas 3 senhas
- Bloqueio após 5 tentativas (30 min)
- Recuperação via email
**Impacto:** Validação de senha + controle de tentativas
**Implementação:** Password policy + rate limiting

### ✅ Decisão 48: Ambiente de Homologação
**Decisão:** Separado de produção
**Características:**
- Bancos separados
- Domínios diferentes
- Dados fictícios ou anonimizados
- Testes sem risco
**Impacto:** Infraestrutura duplicada
**Implementação:** Deploy em ambientes distintos

---

## 🚀 CATEGORIA 8: AUTOMAÇÃO E FEATURES AVANÇADAS (Decisões 49-52)

### ✅ Decisão 49: Wizard de Virada de Ano
**Decisão:** Passo a passo guiado
**Funcionalidades:**
1. Seleciona anos (base e novo)
2. Preview de estrutura
3. Preview de alunos aprovados
4. Configurar calendário novo ano
5. Confirmar e processar
6. Barra de progresso
7. Relatório final
8. Rollback se necessário
**Impacto:** Feature complexa e valiosa
**Implementação:** Multi-step wizard + transaction management

### ✅ Decisão 50: Responsividade
**Decisão:** Totalmente responsivo
**Dispositivos:**
- Desktop: Layout completo
- Tablet: Interface adaptada
- Celular: Mobile-first
**Casos de uso mobile:**
- Professor lança notas/faltas pelo celular
- Coordenador consulta em reuniões
- Diretor acessa dashboards
**Impacto:** Design mobile-first
**Implementação:** Tailwind + shadcn/ui responsivo

### ✅ Decisão 51: Modo Offline
**Decisão:** Apenas online
**Características:**
- Sem modo offline
- Indicador visual de conexão
- Alertas se internet cair
**Impacto:** Arquitetura simplificada
**Implementação:** Connection status indicator

### ✅ Decisão 52: Roadmap de Implementação
**Decisão:** 3 Fases aprovadas
**FASE 1 (MVP - 3-4 meses):**
- Autenticação e permissões
- Cadastros básicos
- Estrutura escolar
- Matrículas e enturmação
- Lançamento notas/frequência
- Documentos básicos

**FASE 2 (3-4 meses):**
- Histórico escolar
- Relatórios completos
- Dashboard vagas
- Importação em massa
- Wizard virada de ano
- Auditoria avançada

**FASE 3 (2-3 meses):**
- Otimizações performance
- Módulo AEE
- Exportação Censo
- Melhorias UX
**Impacto:** Desenvolvimento iterativo
**Implementação:** Sprints de 2 semanas

---

## 📊 RESUMO EXECUTIVO

### ✅ **DECISÕES POR CATEGORIA:**
- **Arquitetura:** 11 decisões
- **Avaliação/Pedagogia:** 10 decisões
- **Dados/Importação:** 3 decisões
- **Usuários/Permissões:** 5 decisões
- **Módulos Removidos:** 4 decisões
- **Exportação/Relatórios:** 6 decisões
- **Operacional/Validações:** 9 decisões
- **Automação/Features:** 4 decisões

### 🎯 **PRINCIPAIS CARACTERÍSTICAS DO SISTEMA:**

1. **Single-tenant** (1 município por instalação)
2. **100% online** (sem modo offline)
3. **Totalmente responsivo** (desktop, tablet, mobile)
4. **Importação robusta** (Excel/CSV com validações)
5. **Auditoria completa** (todos eventos rastreados)
6. **Exportações assíncronas** (filas para processamento)
7. **Progressão continuada** (aluno sempre avança)
8. **Frequência configurável** (3 tipos por turma)
9. **Wizard de virada de ano** (automatização inteligente)
10. **Dashboard de vagas** (gestão analítica)

### 💻 **STACK TECNOLÓGICA CONFIRMADA:**

**Backend:**
- NestJS + TypeScript
- Prisma ORM
- PostgreSQL 15+
- Redis (cache + filas)
- BullMQ (exportações)

**Frontend:**
- Next.js 14 (App Router)
- React 18 + TypeScript
- shadcn/ui + Tailwind CSS
- TanStack Table/Query
- Recharts (gráficos)

**DevOps:**
- Docker + Docker Compose
- Nginx
- Prometheus + Grafana
- Sentry

### 📅 **TIMELINE:**
- **Fase 1 (MVP):** 3-4 meses
- **Fase 2:** 3-4 meses
- **Fase 3:** 2-3 meses
- **Total:** 8-11 meses para sistema completo

---

## 🔗 DOCUMENTOS RELACIONADOS

- `DIAGRAMAS_ATUALIZADOS.md` - Diagramas com todos ajustes
- `SCHEMA_PRISMA_FINAL.prisma` - Schema completo do banco
- `ROADMAP_IMPLEMENTACAO.md` - Plano detalhado das fases
- `PROMPT_DESENVOLVIMENTO.md` - Documento mestre para dev

---

**Documento criado:** Novembro 2024  
**Versão:** 1.0 Final  
**Status:** ✅ Aprovado e Consolidado
