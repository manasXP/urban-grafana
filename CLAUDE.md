# CLAUDE.md

This file provides guidance to Claude Code when working in this repository.

## What This Repo Is

`urban-grafana` is the dashboard-as-code repository for Urban.ai's Grafana Cloud observability stack. It contains:

- **Dashboards** — Grafana dashboard JSON definitions (provisioned via Grafana API or UI import)
- **Alert rules** — YAML-defined alert rules for API, database, infrastructure, and business metrics
- **Data source configs** — Prometheus, Loki, PostgreSQL, CloudWatch connection definitions
- **Alloy config** — Grafana Alloy pipeline for shipping Pino JSON logs to Loki
- **Provisioning** — Grafana provisioning configs for dashboards and notification channels
- **Business KPI queries** — SQL queries for the Business KPIs dashboard

This is NOT a code repository — it contains config files (JSON, YAML, SQL) and documentation.

## Related Repos

| Repo | Path | Relationship |
|------|------|-------------|
| `urban-api` | `/Users/manaspradhan/Documents/urban-api/` | NestJS backend — exposes `/metrics` (Prometheus) and Pino logs (Loki) |
| `urban-ai` | `/Users/manaspradhan/Documents/urban-ai/` | Docs monorepo — architecture specs, MON epic stories, Prisma schema |

## Key Reference Docs

- `urban-ai/docs/architecture/System-Monitor-Architecture.md` — Dashboard catalog, data sources, alert rules
- `urban-ai/docs/infrastructure/Monitoring-Alerting-Playbook.md` — Full alert rules, runbooks, escalation
- `urban-ai/docs/project-management/epics/MON-system-monitor.md` — MON epic stories (10 stories, sprints 17–18)

## Architecture

```
NestJS API ──(prom-client)──→ Prometheus ──→ Grafana Cloud
NestJS API ──(Pino JSON)───→ Grafana Alloy ──→ Loki ──→ Grafana Cloud
Neon Postgres ──(direct)───→ PostgreSQL plugin ──→ Grafana Cloud
AWS ──(CloudWatch plugin)──→ Grafana Cloud
```

## Conventions

- **Dashboard UIDs** — Kebab-case, prefixed: `urban-api-performance`, `urban-db-health`, `urban-infra`, `urban-business-kpis`
- **Dashboard tags** — Always include `urban-ai` plus relevant tags (e.g., `api`, `database`, `infrastructure`, `business`)
- **Alert rule groups** — One YAML file per domain (api, database, infrastructure, business)
- **Environment variables** — Use `${VAR_NAME}` placeholders in data source configs; never commit secrets
- **JSON formatting** — 2-space indent, formatted with Prettier
- **YAML formatting** — 2-space indent

## Data Sources

| Name | Type | Purpose |
|------|------|---------|
| Prometheus | `prometheus` | Application metrics from NestJS `prom-client` |
| Loki | `loki` | Structured JSON logs via Grafana Alloy |
| PostgreSQL | `postgres` | Business KPI queries against Neon read replica |
| CloudWatch | `cloudwatch` | AWS infrastructure metrics (ECS, RDS, ElastiCache, S3, ALB) |

## Dashboard Panels Reference

When adding panels to dashboards, refer to the panel specifications in `urban-ai/docs/architecture/System-Monitor-Architecture.md` §3. Each dashboard section lists the exact panels, visualizations, data sources, and queries.

## Alert Severity Levels

| Severity | Response Time | Notification |
|----------|--------------|-------------|
| Critical | < 15 min | PagerDuty + Slack #alerts-critical |
| Warning | < 1 hour | Slack #alerts-high |
| Info | < 4 hours | Slack #alerts-medium |

## Working in This Repo

- Run `npm run validate` to check JSON validity and formatting before committing
- Dashboard JSON must be valid Grafana dashboard format (test by importing in Grafana UI)
- Alert YAML follows Grafana Alerting rule format
- SQL in `queries/` should target Neon Postgres (PostgreSQL 16+)
- Never commit real credentials — use `${PLACEHOLDER}` syntax
