# 🔄 DIAGRAMAS ATUALIZADOS - Sistema de Gestão Escolar Municipal

## 📅 Data: Novembro 2024
## 🎯 Versão: 2.0 Final (Incorpora 52 decisões)

---

## 📝 PRINCIPAIS AJUSTES EM RELAÇÃO À VERSÃO INICIAL

### ✅ Ajustes Implementados:
1. ✅ Adicionado `AttendanceType` configurável por turma
2. ✅ Status `PROVISIONAL` para rematrículas antecipadas
3. ✅ Perfil **Coordenador Pedagógico** nas permissões
4. ✅ Campos de recuperação paralela e final em `StudentGrade`
5. ✅ `EvaluationType` configurável em `GradeSchool`
6. ✅ Número de matrícula único: `EDU` + 5 dígitos
7. ✅ Exportações assíncronas (BullMQ)
8. ✅ Auditoria completa de visualizações
9. ❌ Removido: Módulo de Biblioteca
10. ❌ Removido: Módulo de Transporte Escolar

---

## 🗄️ DIAGRAMA ER ATUALIZADO - PRINCIPAIS MÓDULOS

### 1. MÓDULO DE FREQUÊNCIA (Atualizado)

```mermaid
erDiagram
    CLASS {
        uuid id PK
        string code UK
        string name
        enum shift
        enum attendance_type "NOVO: UNIFIED_DAILY, BY_COMPONENT, BY_CLASS_PERIOD"
        int max_students
        boolean is_multi_grade
        json multi_grades
    }
    
    STUDENT_GRADE {
        uuid id PK
        uuid enrollment_id FK
        uuid class_id FK
        uuid curriculum_component_id FK
        int stage_number
        decimal grade_value
        decimal recovery_grade "NOVO: Recuperação paralela"
        decimal parallel_recovery_grade "NOVO: Recuperação final"
        decimal final_exam_grade
        decimal calculated_average
        decimal final_average
        int absences
        int justified_absences
        int total_classes
        decimal attendance_percentage
        enum grade_status
    }
```

**Mudanças:**
- ✅ `attendance_type` na turma define como frequência é controlada
- ✅ Campos separados para recuperação paralela e final
- ✅ `justified_absences` para faltas justificadas

---

### 2. MÓDULO DE MATRÍCULA (Atualizado)

```mermaid
erDiagram
    STUDENT {
        uuid id PK
        uuid person_id FK UK
        string registration_number UK "NOVO: EDU00001 - Único e permanente"
        string inep_code UK
        string student_code "REMOVIDO"
        string photo_url
        json medical_record
    }
    
    ENROLLMENT {
        uuid id PK
        uuid student_id FK
        uuid course_id FK
        uuid grade_id FK
        uuid school_year_id FK
        uuid school_id FK
        string enrollment_code "REMOVIDO - usa registration_number"
        date enrollment_date
        enum status "ATUALIZADO: + PROVISIONAL"
        enum shift
    }
    
    ENROLLMENT_STATUS {
        ACTIVE
        PROVISIONAL "NOVO: Rematrícula antecipada"
        CONFIRMED "NOVO: Provisória confirmada"
        TRANSFERRED
        DROPOUT
        CANCELLED
        ON_HOLD
        COMPLETED
    }
```

**Mudanças:**
- ✅ `registration_number` único em Student (EDU + 5 dígitos)
- ✅ Removido `enrollment_code` (usa `registration_number`)
- ✅ Novo status `PROVISIONAL` para rematrícula antecipada
- ✅ Novo status `CONFIRMED` após aprovação

---

### 3. MÓDULO DE AVALIAÇÃO (Atualizado)

```mermaid
erDiagram
    GRADE_SCHOOL {
        uuid id PK
        uuid grade_id FK
        uuid school_id FK
        enum evaluation_type "NOVO: NUMERIC, CONCEPTUAL, MIXED, DESCRIPTIVE_ONLY"
        json evaluation_periods "NOVO: {periods: 4, type: 'BIMESTRAL'}"
        boolean use_descriptive
        json concept_scale "NOVO: Escala de conceitos customizada"
        decimal workload
    }
    
    AVERAGE_FORMULA {
        uuid id PK
        uuid institution_id FK
        string name
        string formula "NOVO: Fórmula matemática customizada"
        json weights "NOVO: {E1: 2, E2: 3, E3: 2, E4: 3}"
        json variables
        string description
    }
    
    EVALUATION_RULE {
        uuid id PK
        string name
        enum grade_system_type
        enum progression_type
        decimal minimum_grade_approval
        decimal minimum_attendance_percentage
        int max_dependencies_per_enrollment "NOVO: Configurável"
        boolean allow_parallel_recovery
        json parallel_recovery_config
    }
```

**Mudanças:**
- ✅ `evaluation_type` configurável por série em `GradeSchool`
- ✅ `evaluation_periods` define bimestral/trimestral/semestral
- ✅ `formula` em `AverageFormula` permite cálculos customizados
- ✅ `weights` define pesos da média ponderada
- ✅ `max_dependencies` configurável por regra

---

### 4. MÓDULO DE USUÁRIOS (Atualizado)

```mermaid
erDiagram
    USER_TYPE {
        uuid id PK
        string name
        string description
        int level
    }
    
    USER_TYPES_VALUES {
        ADMIN_MUNICIPAL "Secretário Municipal"
        SCHOOL_DIRECTOR "Diretor de Escola"
        PEDAGOGICAL_COORDINATOR "NOVO: Coordenador Pedagógico"
        SCHOOL_SECRETARY "Secretário Escolar"
        TEACHER "Professor"
    }
    
    PERMISSION {
        uuid id PK
        string module
        string resource
        string action "CREATE, READ, UPDATE, DELETE, VIEW_SENSITIVE"
        string code UK
    }
    
    AUDIT_LOG {
        uuid id PK
        uuid user_id FK
        string entity_type
        uuid entity_id
        enum action_type "CREATE, UPDATE, DELETE, READ, VIEW_SENSITIVE, EXPORT"
        json old_data
        json new_data
        string ip_address
        timestamp created_at
    }
```

**Mudanças:**
- ✅ Novo perfil: `PEDAGOGICAL_COORDINATOR`
- ✅ Nova ação: `VIEW_SENSITIVE` para visualizações auditadas
- ✅ Nova ação: `EXPORT` para auditoria de exportações
- ✅ `AuditLog` registra visualizações de dados sensíveis

---

### 5. MÓDULO DE EXPORTAÇÃO (NOVO)

```mermaid
erDiagram
    EXPORT_JOB {
        uuid id PK
        uuid user_id FK
        enum export_type "PDF, EXCEL, CSV, WORD"
        string report_name
        json filters
        enum status "PENDING, PROCESSING, COMPLETED, FAILED"
        string file_url
        int records_count
        datetime expires_at
        timestamp created_at
        timestamp processed_at
    }
    
    USER ||--o{ EXPORT_JOB : "solicita"
```

**Mudanças:**
- ✅ Tabela nova para controle de exportações assíncronas
- ✅ Integração com BullMQ via campo `status`
- ✅ Expiração automática após 24h

---

### 6. MÓDULO DE TURMAS (Atualizado)

```mermaid
erDiagram
    CLASS {
        uuid id PK
        uuid school_id FK
        string code UK "MANUAL: Secretaria define"
        string name "MANUAL: Ex: 1º Ano A"
        enum attendance_type "NOVO: Define tipo de frequência"
        boolean is_multi_grade
        json multi_grades
    }
    
    CLASS_ENROLLMENT {
        uuid id PK
        uuid enrollment_id FK
        uuid class_id FK
        date enrollment_date
        int sequence_number
        boolean is_active
    }
    
    SCHEDULE_CONFLICT {
        uuid id PK
        enum conflict_type "TEACHER, ROOM, STUDENT"
        string description
        json affected_schedules
        enum severity "WARNING, ERROR"
        boolean resolved
        timestamp created_at
    }
```

**Mudanças:**
- ✅ `code` e `name` são manuais (secretaria define)
- ✅ `attendance_type` na turma
- ✅ Nova tabela `SCHEDULE_CONFLICT` para alertas

---

### 7. MÓDULO DE VAGAS (NOVO)

```mermaid
erDiagram
    VACANCY_TRACKING {
        uuid id PK
        uuid school_id FK
        uuid grade_id FK
        enum shift
        int total_capacity
        int occupied
        int available
        decimal occupation_rate
        date reference_date
        timestamp created_at
    }
    
    VACANCY_FORECAST {
        uuid id PK
        uuid school_id FK
        uuid grade_id FK
        int year
        int predicted_demand
        json historical_data
        timestamp created_at
    }
```

**Mudanças:**
- ✅ Novas tabelas para gestão avançada de vagas
- ✅ `VACANCY_FORECAST` para previsão de demanda

---

### 8. MÓDULO DE DOCUMENTOS (Atualizado)

```mermaid
erDiagram
    DOCUMENT_TEMPLATE {
        uuid id PK
        uuid institution_id FK
        string name
        enum document_type "ENROLLMENT, TRANSCRIPT, DECLARATION, REPORT"
        string template_content
        json variables
        boolean is_active
        timestamp created_at
    }
    
    GENERATED_DOCUMENT {
        uuid id PK
        uuid template_id FK
        uuid user_id FK
        uuid entity_id "student_id, enrollment_id, etc"
        string entity_type
        bytea file_data "PDF gerado"
        timestamp generated_at
    }
```

**Mudanças:**
- ✅ Templates customizáveis
- ✅ PDFs armazenados em bytea
- ✅ Limite 5MB por arquivo

---

## 🔄 DIAGRAMA DE FLUXO ATUALIZADO - REMATRÍCULA

```mermaid
flowchart TD
    Start([Início: Rematrícula]) --> CheckType{Tipo de<br/>Rematrícula?}
    
    CheckType -->|Segura| CheckTranscript{Histórico<br/>processado?}
    CheckType -->|Antecipada| CreateProvisional[Criar Matrícula PROVISIONAL]
    
    CheckTranscript -->|Não| Error[Erro: Processar histórico primeiro]
    CheckTranscript -->|Sim| CheckApproved{Aluno<br/>aprovado?}
    
    CheckApproved -->|Não| ErrorNotApproved[Erro: Aluno não aprovado]
    CheckApproved -->|Sim| CreateActive[Criar Matrícula ACTIVE]
    
    CreateActive --> Success1[✅ Rematrícula Confirmada]
    Success1 --> End([Fim])
    
    CreateProvisional --> WaitHistoric[Aguarda Processamento<br/>Histórico]
    WaitHistoric --> HistoricProcessed{Histórico<br/>processado?}
    
    HistoricProcessed -->|Aprovado| ConfirmEnrollment[Confirmar: PROVISIONAL → ACTIVE]
    HistoricProcessed -->|Reprovado| CancelEnrollment[Cancelar: PROVISIONAL → CANCELLED]
    
    ConfirmEnrollment --> Success2[✅ Matrícula Confirmada]
    Success2 --> End
    
    CancelEnrollment --> NotifyReversal[Notificar Secretaria]
    NotifyReversal --> End
    
    Error --> End
    ErrorNotApproved --> End

    style Start fill:#3B82F6,color:#fff
    style Success1 fill:#10B981,color:#fff
    style Success2 fill:#10B981,color:#fff
    style CreateProvisional fill:#F59E0B,color:#fff
```

---

## 🎯 DIAGRAMA DE SEQUÊNCIA - EXPORTAÇÃO ASSÍNCRONA

```mermaid
sequenceDiagram
    actor User as Usuário
    participant UI as Interface
    participant API as API
    participant Queue as BullMQ
    participant Worker as Worker
    participant Storage as Storage
    participant Notify as Notification
    
    User->>UI: Solicita exportação (5000 registros)
    UI->>API: POST /exports {type, filters}
    API->>API: Valida: limite 10.000
    API->>Queue: Adiciona job na fila
    Queue-->>API: Job ID
    API-->>UI: {jobId, status: PENDING}
    UI-->>User: "Processando... Você será notificado"
    
    Note over Worker: Background Processing
    
    Worker->>Queue: Pega próximo job
    Queue-->>Worker: Job data
    Worker->>Worker: Gera arquivo (30s)
    Worker->>Storage: Salva arquivo
    Storage-->>Worker: File URL
    Worker->>Queue: Atualiza: status COMPLETED
    Worker->>Notify: Dispara notificação
    
    Notify->>UI: WebSocket/Polling
    UI-->>User: 🔔 "Exportação pronta!"
    
    User->>UI: Clica na notificação
    UI->>API: GET /exports/{jobId}/download
    API-->>UI: File stream
    UI-->>User: Download iniciado
```

---

## 🔐 DIAGRAMA DE PERMISSÕES ATUALIZADO

```mermaid
graph TB
    subgraph "Perfis de Usuário"
        ADM[Secretário Municipal<br/>Acesso Total]
        DIR[Diretor de Escola<br/>Sua Escola]
        COORD[Coordenador Pedagógico<br/>NOVO<br/>Pedagógico apenas]
        SEC[Secretário Escolar<br/>Operacional]
        PROF[Professor<br/>Suas Turmas]
    end
    
    subgraph "Permissões por Módulo"
        PERM_ESCOLAS[Gerenciar Escolas]
        PERM_CURSOS[Gerenciar Cursos]
        PERM_TURMAS[Gerenciar Turmas]
        PERM_MATRICULAS[Fazer Matrículas]
        PERM_NOTAS[Lançar Notas]
        PERM_FREQ[Lançar Frequência]
        PERM_HIST[Processar Histórico]
        PERM_REL[Ver Relatórios]
        PERM_AUDIT[Ver Auditoria]
    end
    
    ADM --> PERM_ESCOLAS
    ADM --> PERM_CURSOS
    ADM --> PERM_TURMAS
    ADM --> PERM_MATRICULAS
    ADM --> PERM_NOTAS
    ADM --> PERM_FREQ
    ADM --> PERM_HIST
    ADM --> PERM_REL
    ADM --> PERM_AUDIT
    
    DIR --> PERM_TURMAS
    DIR --> PERM_MATRICULAS
    DIR --> PERM_NOTAS
    DIR --> PERM_FREQ
    DIR --> PERM_HIST
    DIR --> PERM_REL
    DIR --> PERM_AUDIT
    
    COORD --> PERM_NOTAS
    COORD --> PERM_FREQ
    COORD --> PERM_REL
    
    SEC --> PERM_MATRICULAS
    SEC --> PERM_NOTAS
    SEC --> PERM_FREQ
    
    PROF --> PERM_NOTAS
    PROF --> PERM_FREQ

    style ADM fill:#EF4444,color:#fff
    style DIR fill:#3B82F6,color:#fff
    style COORD fill:#8B5CF6,color:#fff
    style PROF fill:#10B981,color:#fff
```

---

## 🗓️ DIAGRAMA DE GESTÃO DE VAGAS

```mermaid
graph TB
    subgraph "Entrada de Dados"
        MATRICULAS[Matrículas Ativas]
        TURMAS[Capacidade Turmas]
        HISTORICO[Dados Históricos<br/>Últimos 3 anos]
    end
    
    subgraph "Processamento"
        CALC[Cálculo Ocupação]
        FORECAST[Previsão Demanda]
        ALERTS[Geração Alertas]
    end
    
    subgraph "Saídas"
        DASH[Dashboard Visual]
        MAP[Mapa de Vagas]
        RELAT[Relatórios]
        NOTIF[Notificações]
    end
    
    MATRICULAS --> CALC
    TURMAS --> CALC
    HISTORICO --> FORECAST
    
    CALC --> ALERTS
    FORECAST --> ALERTS
    
    CALC --> DASH
    CALC --> MAP
    FORECAST --> DASH
    ALERTS --> NOTIF
    
    DASH --> RELAT

    style CALC fill:#8B5CF6,color:#fff
    style DASH fill:#3B82F6,color:#fff
    style ALERTS fill:#EF4444,color:#fff
```

---

## 📊 DIAGRAMA DE DEPLOYMENT ATUALIZADO

```mermaid
graph TB
    subgraph "Produção"
        NGINX_PROD[Nginx<br/>Load Balancer]
        APP_PROD[Next.js + NestJS<br/>Containers]
        REDIS_PROD[(Redis<br/>Cache + Queue)]
        PG_PROD[(PostgreSQL<br/>Primary)]
        WORKER_PROD[BullMQ Worker<br/>Exportações]
    end
    
    subgraph "Homologação"
        NGINX_HOM[Nginx]
        APP_HOM[Next.js + NestJS]
        REDIS_HOM[(Redis)]
        PG_HOM[(PostgreSQL)]
        WORKER_HOM[BullMQ Worker]
    end
    
    subgraph "Backup"
        BACKUP[(Backup<br/>12/12h<br/>30 dias)]
    end
    
    subgraph "Monitoramento"
        SENTRY[Sentry]
        GRAFANA[Grafana]
    end
    
    NGINX_PROD --> APP_PROD
    APP_PROD --> REDIS_PROD
    APP_PROD --> PG_PROD
    REDIS_PROD --> WORKER_PROD
    WORKER_PROD --> PG_PROD
    
    PG_PROD -.Backup 12/12h.-> BACKUP
    
    APP_PROD --> SENTRY
    APP_PROD --> GRAFANA
    
    NGINX_HOM --> APP_HOM
    APP_HOM --> REDIS_HOM
    APP_HOM --> PG_HOM
    REDIS_HOM --> WORKER_HOM

    style NGINX_PROD fill:#8B5CF6,color:#fff
    style PG_PROD fill:#10B981,color:#fff
    style REDIS_PROD fill:#EF4444,color:#fff
    style WORKER_PROD fill:#F59E0B,color:#fff
```

---

## 📝 RESUMO DAS MUDANÇAS

### ✅ **Adições Principais:**
1. ✅ `AttendanceType` configurável (3 tipos)
2. ✅ Status `PROVISIONAL` para matrículas
3. ✅ Perfil Coordenador Pedagógico
4. ✅ Campos recuperação paralela e final
5. ✅ `EvaluationType` configurável
6. ✅ Módulo de Exportação assíncrona
7. ✅ Gestão avançada de vagas
8. ✅ Templates de documentos customizáveis
9. ✅ Auditoria de visualizações
10. ✅ Wizard de virada de ano

### ❌ **Remoções:**
1. ❌ Biblioteca escolar
2. ❌ Transporte escolar
3. ❌ Modo offline

### 🔄 **Modificações:**
1. 🔄 Número matrícula único (EDU + 5 dígitos)
2. 🔄 Exportações via fila (BullMQ)
3. 🔄 Múltiplas dependências sem limite
4. 🔄 Código de turma manual
5. 🔄 Calendário por escola

---

## 🔗 DOCUMENTOS RELACIONADOS

- `DECISOES_CONSOLIDADAS.md` - Todas as 52 decisões
- `SCHEMA_PRISMA_FINAL.prisma` - Schema atualizado
- `ROADMAP_IMPLEMENTACAO.md` - Plano de implementação
- `PROMPT_DESENVOLVIMENTO.md` - Documento mestre

---

**Versão:** 2.0 Final  
**Data:** Novembro 2024  
**Status:** ✅ Consolidado
