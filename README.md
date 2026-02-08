# urban-grafana

Dashboard-as-code, alert rules, and observability configuration for Urban.ai's Grafana Cloud stack.

## Overview

This repository contains the Grafana configuration for Urban.ai's unified observability platform. It manages dashboards, alert rules, data source configs, and log pipelines as code.

**Stack:** Grafana Cloud (Prometheus + Loki + PostgreSQL + CloudWatch)

## Repository Structure

```
urban-grafana/
├── dashboards/              # Grafana dashboard JSON definitions
│   ├── api-performance.json     # API request rate, latency, errors
│   ├── database-health.json     # Postgres connections, slow queries, replication
│   ├── infrastructure.json      # CPU, memory, containers, Redis, S3
│   └── business-kpis.json       # Revenue, dues, DAU/WAU/MAU, SLA
├── alerts/                  # Alert rule definitions (YAML)
│   ├── api-alerts.yaml          # API error rate, latency, zero traffic
│   ├── database-alerts.yaml     # Connection pool, slow queries, replication
│   ├── infrastructure-alerts.yaml # CPU, memory, container restarts, Redis
│   └── business-alerts.yaml     # Payment failures, SLA breach
├── datasources/             # Data source provisioning configs
│   └── datasources.yaml         # Prometheus, Loki, PostgreSQL, CloudWatch
├── alloy/                   # Grafana Alloy log pipeline
│   └── config.alloy             # Pino JSON → Loki shipping config
├── provisioning/            # Grafana provisioning configs
│   ├── dashboards.yaml          # Dashboard auto-provisioning
│   └── notifiers.yaml           # Notification channels (Slack, PagerDuty)
├── queries/                 # SQL queries for dashboard panels
│   └── business-kpis.sql        # Business KPI dashboard queries
└── .github/workflows/
    └── ci.yml               # JSON/YAML lint on push/PR
```

## Data Sources

| Source | Type | Purpose |
|--------|------|---------|
| **Prometheus** | Metrics | Application metrics from NestJS `prom-client` (`/metrics` endpoint) |
| **Loki** | Logs | Structured Pino JSON logs shipped via Grafana Alloy |
| **PostgreSQL** | SQL | Business KPIs from Neon Postgres read replica |
| **CloudWatch** | Metrics | AWS infrastructure (ECS, RDS, ElastiCache, S3, ALB) |

## Dashboards

| Dashboard | Story | Description |
|-----------|-------|-------------|
| API Performance | MON-DSH.01 | Request rate, latency (p50/p95/p99), error rate, slow endpoints |
| Database Health | MON-DSH.02 | Connections, pool utilization, slow queries, table sizes, replication lag |
| Infrastructure | MON-DSH.03 | CPU/memory, container health, Redis, S3, network I/O |
| Business KPIs | MON-DSH.04 | Societies, units, revenue, dues, payment rate, SLA, DAU/WAU/MAU |

## Setup

### Prerequisites

- Node.js 20+ (for formatting/validation tooling)
- Access to Urban.ai Grafana Cloud instance

### Local Development

```bash
# Install dependencies
npm install

# Format all files
npm run format

# Validate JSON and formatting
npm run validate
```

### Importing Dashboards

Dashboards can be imported into Grafana via:

1. **Grafana UI** — Dashboards > Import > Upload JSON
2. **Grafana API** — `POST /api/dashboards/db` with dashboard JSON
3. **Grafana provisioning** — Place JSON files in the provisioned directory (see `provisioning/dashboards.yaml`)

### Configuring Data Sources

1. Copy `datasources/datasources.yaml` to your Grafana provisioning directory
2. Set environment variables for secrets (see placeholders in the file)
3. Restart Grafana to pick up the data sources

## Alert Rules

Alert rules are defined in `alerts/*.yaml` and follow Grafana Alerting format. Import via Grafana UI or API.

| Category | File | Key Alerts |
|----------|------|-----------|
| API | `api-alerts.yaml` | High error rate, slow response, zero traffic, request spike |
| Database | `database-alerts.yaml` | High connections, slow queries, replication lag, pool exhaustion |
| Infrastructure | `infrastructure-alerts.yaml` | High CPU/memory, container restarts, Redis memory |
| Business | `business-alerts.yaml` | Payment failure spike, SLA breach, zero DAU |

## Environment Variables

Data source configs use `${PLACEHOLDER}` syntax. Set these in your Grafana environment:

| Variable | Description |
|----------|-------------|
| `PROMETHEUS_URL` | Grafana Cloud Prometheus remote write URL |
| `PROMETHEUS_USERNAME` | Grafana Cloud Prometheus username |
| `PROMETHEUS_PASSWORD` | Grafana Cloud API key |
| `LOKI_URL` | Grafana Cloud Loki push URL |
| `LOKI_USERNAME` | Grafana Cloud Loki username |
| `LOKI_PASSWORD` | Grafana Cloud API key |
| `POSTGRES_HOST` | Neon Postgres read replica host |
| `POSTGRES_DATABASE` | Database name (default: `neondb`) |
| `POSTGRES_USER` | Read-only database user |
| `POSTGRES_PASSWORD` | Database password |
| `AWS_ACCESS_KEY_ID` | AWS IAM access key for CloudWatch |
| `AWS_SECRET_ACCESS_KEY` | AWS IAM secret key |
| `AWS_REGION` | AWS region (default: `ap-south-1`) |

## Related Repositories

| Repo | Contents |
|------|----------|
| [`urban-api`](https://github.com/urban-ai/urban-api) | NestJS backend + Next.js web admin |
| [`urban-ai`](https://github.com/urban-ai/urban-ai) | Documentation, Prisma schema, project management |
| [`urban-ios`](https://github.com/urban-ai/urban-ios) | iOS resident/staff app |
| [`urban-android`](https://github.com/urban-ai/urban-android) | Android resident + gatekeeper kiosk app |

## Documentation

- [System Monitor Architecture](https://github.com/urban-ai/urban-ai/blob/main/docs/architecture/System-Monitor-Architecture.md)
- [Monitoring & Alerting Playbook](https://github.com/urban-ai/urban-ai/blob/main/docs/infrastructure/Monitoring-Alerting-Playbook.md)
- [MON Epic Stories](https://github.com/urban-ai/urban-ai/blob/main/docs/project-management/epics/MON-system-monitor.md)
