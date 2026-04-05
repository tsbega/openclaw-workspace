---
name: daily-briefing
version: "0.1.0"
description: Gera briefing matinal com emails, eventos e tarefas
author: OpenClaw
repository: https://git.example.com/skills/core/daily-briefing.git
tags: [automation, daily, briefing, routine]
requires:
  - skill: gog
platform: linux
---

# Daily Briefing Skill

Gera um briefing matinal automatizado com:
- Emails importantes das últimas 24h
- Próximos eventos do calendário
- Tarefas pendentes do MEMORY.md
- Resumo de métricas (se configurado)

## Instalação

```bash
./scripts/skillmgr.sh install daily-briefing
```

## Uso

### Comando Principal

```
/daily-briefing
```

ou

```
/briefing
```

### Opções

| Flag | Descrição | Default |
|------|-----------|---------|
| `--today` | Apenas hoje | false |
| `--include-tasks` | Incluir tarefas pendentes | true |
| `--include-calendar` | Incluir eventos | true |
| `--include-email` | Incluir emails | true |
| `--format` | Formato: short, normal, detailed | normal |

### Exemplos

```bash
/daily-briefing                  # Briefing completo
/daily-briefing --format short   # Resumo rápido
/daily-briefing --today          # Apenas de hoje
```

## Configuração

Crie em `config/daily-briefing.yaml`:

```yaml
daily_briefing:
  # Horário do briefing (para automação)
  schedule_time: "08:00"
  
  # Canais a incluir
  include:
    email: true
    calendar: true
    tasks: true
    weather: true
  
  # Filtros de email
  email_filters:
    # Marcas/ remetentes importantes
    important_senders:
      - "chefia@empresa.com"
      - "cliente@important.com"
    # Palavras-chave importantes
    important_keywords:
      - "urgente"
      - "prioridade"
      - "decisão"
  
  # Filtros de calendário
  calendar_filters:
    # Mostrar eventos apenas dos próximos X horas
    hours_ahead: 8
    # Ignorar eventos com menos de X minutos
    min_duration_minutes: 15
  
  # Canais de notificação
  notify:
    telegram: true
    whatsapp: false
    email: false
```

## Output

### Formato Normal

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📅 BOM DIA! Quinta-feira, 05 de Abril de 2026
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📧 EMAILS IMPORTANTES (3)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  1. [Urgente] Projeto X - Aprovação pendente
     De: chefia@empresa.com | Há 2h
     
  2. Reunião remarcada - Sexta 14h
     De: colleague@empresa.com | Há 5h
     
  3. Relatório semanal disponível
     De: reports@company.com | Há 1d

📆 PRÓXIMOS EVENTOS (2)
━━━━━━━━━━━━━━━━━━━━━━━━━

  • 10:00 - Daily Standup (30min)
    📍 Google Meet
    
  • 14:00 - Review Projeto X (1h)
    📍 Sala de Reunião B

📋 TAREFAS PENDENTES (4)
━━━━━━━━━━━━━━━━━━━━━━━━━

  • [Alta] Revisar proposta cliente
  • [Média] Atualizar documentação
  • [Baixa] Responder emails
  • [Alta] Preparar apresentação

☀️ CLIMA
━━━━━━━━━━━
  São Paulo, SP
  🌤️ 23°C parcialmente nublado
  Sensação: 24°C

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
⏰ Próximo briefing: Amanhã 08:00
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### Formato Short

```
📅 05/04 - Bom dia!
📧 3 emails importantes
📆 2 eventos hoje (10h, 14h)
📋 4 tarefas pendentes
☀️ 23°C ☁️
```

## Fluxo de Execução

```
1. Carregar config
2. Buscar emails (gog gmail search)
3. Buscar eventos (gog calendar)
4. Ler tarefas do MEMORY.md
5. Buscar clima (skill weather)
6. Compilar briefing
7. Formatar output
8. Notificar (se configurado)
```

## Integração com Heartbeat

Adicione ao `HEARTBEAT.md`:

```markdown
## Daily Briefing (a cada 24 heartbeats ~12h)
- [ ] Se manhã (6-10h): gerar briefing
- [ ] Se configurado: enviar por Telegram
```

## Arquivos Gerados

- `data/daily-briefing/last-run.json` - Timestamp do último実行
- `data/daily-briefing/history/` - Histórico de briefings

## Troubleshooting

**Problema:** "gog not configured"
**Solução:** Execute `gog auth add` para configurar Gmail/Calendar

**Problema:** Briefing vazio
**Solução:** Verifique se há emails/eventos no período

**Problema:** Formato errado
**Solução:** Verifique se o terminal suporta emojis

## Changelog

### 0.1.0 (2026-04-05)
- Versão inicial
- Suporte a emails, calendário, tarefas, clima
- Formatos normal e short
