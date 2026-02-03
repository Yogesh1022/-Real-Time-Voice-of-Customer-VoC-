# 📋 Requirements Specification & Use Case Document

**Project**: EV-Pulse Analytics Platform  
**Version**: 1.0  
**Date**: February 3, 2026  
**Status**: Requirements Definition Phase  
**Document Type**: Software Requirements Specification (SRS)

---

## 📑 Document Information

| Attribute | Details |
|-----------|---------|
| **Project Name** | EV-Pulse Analytics: Real-Time Voice of Customer Intelligence Platform |
| **Client** | TechDrive Motors (Electric Vehicle Manufacturer) |
| **Project Type** | Enterprise ML/Data Science Platform |
| **Methodology** | Agile/Scrum with MLOps |
| **Technology Stack** | Python 3.11+, PyTorch, FastAPI, Redis, PostgreSQL, TimescaleDB, Docker |
| **Deployment Target** | On-Premise / Cloud (AWS/Azure) |
| **Hardware Profile** | 32GB RAM optimized (scalable to 64GB+) |
| **Expected Users** | 50-100 internal users (Support, Product, Marketing, Engineering, Executive) |

---

## 📖 Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Business Requirements](#2-business-requirements)
3. [Functional Requirements](#3-functional-requirements)
4. [Non-Functional Requirements](#4-non-functional-requirements)
5. [Technical Requirements](#5-technical-requirements)
6. [Data Requirements](#6-data-requirements)
7. [ML Model Requirements](#7-ml-model-requirements)
8. [Use Case Specifications](#8-use-case-specifications)
9. [User Stories](#9-user-stories)
10. [Acceptance Criteria](#10-acceptance-criteria)
11. [Constraints & Assumptions](#11-constraints--assumptions)
12. [Dependencies & Integrations](#12-dependencies--integrations)

---

## 1. Executive Summary

### 1.1 Purpose
This document defines the complete requirements for the EV-Pulse Analytics platform, a real-time Voice of Customer (VoC) analytics system designed to process social media data streams for electric vehicle manufacturers. The system applies advanced Machine Learning and Natural Language Processing to detect safety issues, sentiment trends, feature requests, and competitive intelligence.

### 1.2 Scope
The platform will:
- **Ingest** real-time social media data from Bluesky, Twitter, Reddit, and forums
- **Process** 1,500+ messages per second using 8+ ML models
- **Detect** critical safety issues within 2 minutes
- **Analyze** sentiment, topics, anomalies, and trends
- **Provide** real-time dashboards for 4 user personas (Support, Product, Marketing, Executive)
- **Generate** automated alerts and reports
- **Track** model performance with MLOps infrastructure

### 1.3 Intended Audience
- **Primary**: ML Engineers, Data Scientists, Backend Developers, DevOps Engineers
- **Secondary**: Product Managers, QA Engineers, Business Analysts
- **Stakeholders**: Customer Support, Marketing, Engineering Leadership, C-Suite

---

## 2. Business Requirements

### 2.1 Business Objectives

| ID | Objective | Success Metric | Priority |
|----|-----------|----------------|----------|
| **BO-001** | Reduce crisis detection time from 72 hours to <2 hours | Detection time ≤ 2 hours | Critical |
| **BO-002** | Increase customer retention by 20% through proactive issue resolution | Retention rate ≥ 95% | High |
| **BO-003** | Identify product feature requests 6 months earlier | Time-to-insight ≤ 1 week | High |
| **BO-004** | Optimize marketing ROI by 40% through real-time campaign monitoring | Marketing ROI ≥ 4.5x | Medium |
| **BO-005** | Reduce customer support costs by 30% through deflection | Support cost reduction ≥ 30% | Medium |
| **BO-006** | Achieve 1,900% ROI in first year | ROI ≥ 1,500% | Critical |
| **BO-007** | Prevent 2-3 major recalls per year (worth $6.5M each) | Recall prevention ≥ 2/year | Critical |

### 2.2 Business Context

**Problem Statement:**
TechDrive Motors processes 150,000+ daily social media mentions manually, resulting in:
- **72-hour delay** in detecting critical safety issues
- **$20.7M annual cost** from late detection, missed innovation, support inefficiency
- **Lost market opportunities** worth $5.2M/year in feature-driven sales
- **Competitive blind spots** in real-time market intelligence

**Business Value:**
- **Cost Avoidance**: $13.5M/year (recalls, support, marketing waste)
- **Revenue Generation**: $11.5M/year (feature sales, retention, conquest)
- **Competitive Advantage**: 7x faster than industry average (2 min vs. 15 days)

### 2.3 Stakeholder Requirements

#### 2.3.1 Customer Support Team
- **Need**: Real-time alerts for customer issues requiring immediate response
- **Requirement**: Dashboard showing trending complaints, urgency scores, automated responses
- **Success**: 30% reduction in support tickets through proactive outreach

#### 2.3.2 Product Management Team
- **Need**: Data-driven feature prioritization based on customer demand
- **Requirement**: Feature request tracker with market sizing and revenue estimates
- **Success**: Launch 2-3 high-impact features per quarter

#### 2.3.3 Marketing Team
- **Need**: Real-time campaign performance and competitive intelligence
- **Requirement**: Campaign sentiment dashboard with optimization recommendations
- **Success**: 40% improvement in marketing ROI

#### 2.3.4 Engineering Team
- **Need**: Early detection of technical issues and root cause patterns
- **Requirement**: Technical issue clustering with VIN/batch identification
- **Success**: Reduce issue resolution time by 80%

#### 2.3.5 Executive Leadership
- **Need**: Strategic overview of brand health and business impact
- **Requirement**: Executive dashboard with KPIs, risks, opportunities
- **Success**: Data-driven decisions reducing brand risk by 50%

---

## 3. Functional Requirements

### 3.1 Data Ingestion & Processing

| ID | Requirement | Priority | Complexity |
|----|-------------|----------|------------|
| **FR-101** | System SHALL ingest real-time data from Bluesky Jetstream WebSocket API | Critical | Medium |
| **FR-102** | System SHALL support Twitter/X API v2 streaming endpoints | High | Medium |
| **FR-103** | System SHALL scrape Reddit posts/comments via PRAW API | High | Low |
| **FR-104** | System SHALL queue incoming messages in Redis Streams with <50ms latency | Critical | Medium |
| **FR-105** | System SHALL handle burst traffic of 5,000 msg/sec for 5 minutes | High | High |
| **FR-106** | System SHALL deduplicate messages within 24-hour window (98% accuracy) | Medium | Medium |
| **FR-107** | System SHALL extract metadata (timestamp, platform, user_id, geo) for each message | Critical | Low |
| **FR-108** | System SHALL filter out non-English posts using langdetect library | Medium | Low |
| **FR-109** | System SHALL rate-limit API calls to prevent platform bans | Critical | Medium |
| **FR-110** | System SHALL retry failed API calls with exponential backoff (max 3 retries) | Medium | Low |

### 3.2 Feature Engineering

| ID | Requirement | Priority | Complexity |
|----|-------------|----------|------------|
| **FR-201** | System SHALL extract 100+ features per message within 3 seconds | Critical | High |
| **FR-202** | System SHALL compute text statistics (word count, hashtags, mentions, URLs) | High | Low |
| **FR-203** | System SHALL perform linguistic analysis (readability, POS tagging, syntax) | Medium | Medium |
| **FR-204** | System SHALL calculate sentiment lexicon features (VADER, AFINN, NRC) | High | Low |
| **FR-205** | System SHALL extract temporal features (hour, day, week, month, timezone) | Medium | Low |
| **FR-206** | System SHALL compute behavioral features (user post frequency, account age) | Low | Medium |
| **FR-207** | System SHALL generate embeddings using Sentence-Transformers (384-dim) | Critical | Medium |
| **FR-208** | System SHALL cache computed embeddings in Redis (100k item limit) | High | Medium |
| **FR-209** | System SHALL perform entity recognition for vehicle models, VINs, components | Critical | High |
| **FR-210** | System SHALL identify competitor mentions (12 EV brands) | High | Medium |

### 3.3 ML Model Predictions

| ID | Requirement | Priority | Complexity |
|----|-------------|----------|------------|
| **FR-301** | System SHALL classify sentiment using RoBERTa ensemble (3 models) | Critical | High |
| **FR-302** | System SHALL provide sentiment scores (positive, neutral, negative) with confidence | Critical | Medium |
| **FR-303** | System SHALL perform aspect-based sentiment for 10 aspects (battery, charging, etc.) | High | High |
| **FR-304** | System SHALL cluster messages using MiniBatchKMeans (k=50-200 dynamic) | High | High |
| **FR-305** | System SHALL perform incremental topic modeling with BERTopic | Medium | High |
| **FR-306** | System SHALL detect anomalies using Isolation Forest (threshold=0.70) | Critical | Medium |
| **FR-307** | System SHALL forecast sentiment trends for 7-30 days using Prophet | Medium | High |
| **FR-308** | System SHALL identify named entities (ORG, PRODUCT, GPE, DATE, VIN) | Critical | Medium |
| **FR-309** | System SHALL process batch predictions (64 messages) within 2 seconds | Critical | High |
| **FR-310** | System SHALL support A/B testing for model comparison | Medium | Medium |

### 3.4 Alerting & Notifications

| ID | Requirement | Priority | Complexity |
|----|-------------|----------|------------|
| **FR-401** | System SHALL trigger P1 alerts for anomaly score >0.80 within 30 seconds | Critical | Medium |
| **FR-402** | System SHALL send email notifications to predefined distribution lists | High | Low |
| **FR-403** | System SHALL post alerts to Slack/Teams channels via webhooks | High | Low |
| **FR-404** | System SHALL create tickets in ServiceNow/Jira automatically | Medium | Medium |
| **FR-405** | System SHALL escalate unacknowledged alerts after 15 minutes | High | Medium |
| **FR-406** | System SHALL provide alert suppression rules (dedupe within 1 hour) | Medium | Medium |
| **FR-407** | System SHALL generate daily/weekly summary reports | Medium | Low |
| **FR-408** | System SHALL support custom alert rules (user-defined thresholds) | Low | High |
| **FR-409** | System SHALL log all alerts in audit trail (compliance requirement) | High | Low |

### 3.5 Dashboards & Visualization

| ID | Requirement | Priority | Complexity |
|----|-------------|----------|------------|
| **FR-501** | System SHALL provide real-time dashboard updating every 5 seconds | Critical | High |
| **FR-502** | System SHALL display sentiment trend charts (D3.js line charts) | High | Medium |
| **FR-503** | System SHALL show topic word clouds with dynamic sizing | Medium | Medium |
| **FR-504** | System SHALL render geographic heatmaps for sentiment distribution | Medium | High |
| **FR-505** | System SHALL display top trending topics/hashtags (last 1 hour) | High | Low |
| **FR-506** | System SHALL provide drill-down capability (cluster → messages) | High | Medium |
| **FR-507** | System SHALL export dashboard data to CSV/Excel | Medium | Low |
| **FR-508** | System SHALL support 4 dashboard views (Support, Product, Marketing, Executive) | Critical | High |
| **FR-509** | System SHALL render dashboards within 2 seconds (p95 latency) | High | Medium |
| **FR-510** | System SHALL support mobile-responsive design (Bootstrap/Tailwind) | Low | Medium |

### 3.6 Reporting & Analytics

| ID | Requirement | Priority | Complexity |
|----|-------------|----------|------------|
| **FR-601** | System SHALL generate automated daily executive summaries | High | Medium |
| **FR-602** | System SHALL create weekly feature request reports with ROI estimates | Medium | High |
| **FR-603** | System SHALL produce monthly competitive intelligence reports | Medium | Medium |
| **FR-604** | System SHALL calculate NPS score from sentiment data | Medium | Medium |
| **FR-605** | System SHALL track issue resolution time (detection → closure) | High | Low |
| **FR-606** | System SHALL measure model performance metrics (F1, AUC-ROC, MAPE) | Critical | Medium |
| **FR-607** | System SHALL export reports in PDF format with charts/tables | Low | Medium |
| **FR-608** | System SHALL schedule reports via cron jobs (daily 8 AM EST) | Medium | Low |

### 3.7 Model Management (MLOps)

| ID | Requirement | Priority | Complexity |
|----|-------------|----------|------------|
| **FR-701** | System SHALL track all experiments in MLflow with hyperparameters | Critical | Medium |
| **FR-702** | System SHALL register models in MLflow Model Registry | Critical | Low |
| **FR-703** | System SHALL deploy models using TorchServe/Triton Inference Server | High | High |
| **FR-704** | System SHALL perform A/B testing comparing 2 model versions | Medium | High |
| **FR-705** | System SHALL detect data drift using Evidently AI (hourly checks) | High | Medium |
| **FR-706** | System SHALL retrain models weekly with new labeled data | Medium | High |
| **FR-707** | System SHALL version control models with semantic versioning (v1.2.3) | High | Low |
| **FR-708** | System SHALL rollback to previous model version in <5 minutes | High | Medium |
| **FR-709** | System SHALL log model predictions for auditing (90-day retention) | High | Low |
| **FR-710** | System SHALL explain predictions using SHAP/LIME for P1 alerts | Medium | High |

### 3.8 User Management & Access Control

| ID | Requirement | Priority | Complexity |
|----|-------------|----------|------------|
| **FR-801** | System SHALL authenticate users via SSO (SAML 2.0 / OAuth 2.0) | High | Medium |
| **FR-802** | System SHALL support role-based access control (4 roles: Admin, Analyst, Viewer, Guest) | High | Medium |
| **FR-803** | System SHALL enforce API rate limiting (100 requests/min per user) | Medium | Low |
| **FR-804** | System SHALL log all user actions for audit trail | High | Low |
| **FR-805** | System SHALL support multi-tenancy (separate data per department) | Low | High |
| **FR-806** | System SHALL expire user sessions after 24 hours of inactivity | Medium | Low |

---

## 4. Non-Functional Requirements

### 4.1 Performance Requirements

| ID | Requirement | Target | Measurement |
|----|-------------|--------|-------------|
| **NFR-101** | **Throughput**: System SHALL process 1,500 messages per second | ≥1,500 msg/s | Prometheus metrics |
| **NFR-102** | **Latency**: End-to-end processing time SHALL be <200ms (p95) | p95 <200ms | APM tracing |
| **NFR-103** | **API Response**: REST API SHALL respond within 100ms (p99) | p99 <100ms | Load testing |
| **NFR-104** | **Dashboard Load**: Dashboards SHALL render within 2 seconds | <2s | Frontend profiling |
| **NFR-105** | **Model Inference**: Batch prediction (64 items) SHALL complete in <2s | <2s | MLflow tracking |
| **NFR-106** | **Database Query**: TimescaleDB queries SHALL return in <500ms | <500ms | Query analyzer |
| **NFR-107** | **Cache Hit Rate**: Redis cache SHALL achieve ≥85% hit rate | ≥85% | Redis INFO stats |
| **NFR-108** | **Memory Usage**: System SHALL operate within 28GB RAM under full load | ≤28GB | cAdvisor monitoring |

### 4.2 Scalability Requirements

| ID | Requirement | Target | Strategy |
|----|-------------|--------|----------|
| **NFR-201** | System SHALL scale horizontally to 10,000 msg/s | 10k msg/s | Kubernetes auto-scaling |
| **NFR-202** | System SHALL support 100 concurrent dashboard users | 100 users | Load balancer + caching |
| **NFR-203** | System SHALL store 1 year of historical data (10B messages) | 10B records | TimescaleDB partitioning |
| **NFR-204** | System SHALL handle 3x traffic spikes during product launches | 3x baseline | Auto-scaling policies |
| **NFR-205** | Model registry SHALL store 500+ model versions | 500 versions | MinIO object storage |

### 4.3 Availability & Reliability

| ID | Requirement | Target | Implementation |
|----|-------------|--------|----------------|
| **NFR-301** | **Uptime**: System SHALL maintain 99.9% uptime (43 min downtime/month) | 99.9% | HA architecture |
| **NFR-302** | **Recovery Time**: System SHALL recover from failures in <5 minutes | <5 min | Health checks + restart |
| **NFR-303** | **Data Durability**: System SHALL ensure 99.999% data durability | 99.999% | PostgreSQL replication |
| **NFR-304** | **Backup**: System SHALL backup data daily with 30-day retention | Daily | Automated backups |
| **NFR-305** | **Disaster Recovery**: System SHALL support cross-region failover | <15 min RTO | DR runbooks |

### 4.4 Security Requirements

| ID | Requirement | Standard | Priority |
|----|-------------|----------|----------|
| **NFR-401** | System SHALL encrypt data at rest using AES-256 | AES-256 | Critical |
| **NFR-402** | System SHALL encrypt data in transit using TLS 1.3 | TLS 1.3 | Critical |
| **NFR-403** | System SHALL store secrets in HashiCorp Vault or AWS Secrets Manager | NIST SP 800-57 | High |
| **NFR-404** | System SHALL implement rate limiting to prevent DDoS (1000 req/min) | Industry standard | High |
| **NFR-405** | System SHALL anonymize PII (email, phone, address) in logs | GDPR/CCPA | Critical |
| **NFR-406** | System SHALL perform security scans weekly (OWASP Top 10) | OWASP | Medium |
| **NFR-407** | System SHALL enforce password policy (12+ chars, complexity) | NIST 800-63B | Medium |
| **NFR-408** | System SHALL log security events to SIEM system | SOC 2 | High |

### 4.5 Compliance & Privacy

| ID | Requirement | Regulation | Priority |
|----|-------------|-----------|----------|
| **NFR-501** | System SHALL comply with GDPR for EU customer data | GDPR Art. 25 | Critical |
| **NFR-502** | System SHALL comply with CCPA for California residents | CCPA | High |
| **NFR-503** | System SHALL provide data deletion capability (Right to be Forgotten) | GDPR Art. 17 | High |
| **NFR-504** | System SHALL maintain audit logs for 7 years (SOX compliance) | SOX | Medium |
| **NFR-505** | System SHALL anonymize social media data (no personal identifiers) | Privacy by Design | Critical |

### 4.6 Maintainability & Observability

| ID | Requirement | Tool | Priority |
|----|-------------|------|----------|
| **NFR-601** | System SHALL emit structured logs in JSON format | ELK Stack | High |
| **NFR-602** | System SHALL expose Prometheus metrics for all services | Prometheus | Critical |
| **NFR-603** | System SHALL provide Grafana dashboards for infrastructure monitoring | Grafana | High |
| **NFR-604** | System SHALL trace requests using OpenTelemetry | Jaeger | Medium |
| **NFR-605** | System SHALL alert on anomalies (PagerDuty/Opsgenie) | PagerDuty | High |
| **NFR-606** | Code SHALL maintain >80% test coverage | pytest | High |
| **NFR-607** | System SHALL document APIs using OpenAPI 3.0 specification | Swagger | Medium |

### 4.7 Usability Requirements

| ID | Requirement | Target | Metric |
|----|-------------|--------|--------|
| **NFR-701** | Dashboard SHALL be intuitive with <10 min onboarding | <10 min | User testing |
| **NFR-702** | System SHALL support dark mode for dashboards | Yes | Feature flag |
| **NFR-703** | Errors SHALL display user-friendly messages (no stack traces) | 100% | Code review |
| **NFR-704** | System SHALL provide contextual help tooltips | All forms | UX review |
| **NFR-705** | Dashboard SHALL be accessible (WCAG 2.1 Level AA) | Level AA | Accessibility audit |

---

## 5. Technical Requirements

### 5.1 Infrastructure Requirements

| Component | Specification | Quantity | Purpose |
|-----------|--------------|----------|---------|
| **Compute** | 32GB RAM, 8 vCPU, 500GB SSD | 1 node | Base deployment |
| **Optional GPU** | NVIDIA T4 / RTX 3090 (16GB VRAM) | 1 GPU | 5x inference speedup |
| **Database** | PostgreSQL 15 + TimescaleDB extension | 1 instance | Time-series storage |
| **Cache** | Redis 7.x (6GB allocation) | 1 instance | Queue + cache |
| **Object Storage** | MinIO or S3-compatible (1TB) | 1 bucket | Model artifacts |
| **Load Balancer** | Nginx or HAProxy | 1 instance | Traffic distribution |
| **Monitoring** | Prometheus + Grafana stack | 1 instance | Observability |

### 5.2 Software Stack

| Layer | Technology | Version | Purpose |
|-------|-----------|---------|---------|
| **Runtime** | Python | 3.11+ | Core language |
| **Web Framework** | FastAPI | 0.104+ | REST API |
| **ML Framework** | PyTorch | 2.1+ | Deep learning |
| **Transformers** | HuggingFace Transformers | 4.35+ | NLP models |
| **Orchestration** | Apache Airflow | 2.7+ | Workflow scheduling |
| **Containerization** | Docker | 24.x | Deployment |
| **Orchestration** | Docker Compose / Kubernetes | Latest | Multi-service management |
| **Version Control** | Git + DVC | 2.x | Code + data versioning |

### 5.3 External APIs & Integrations

| Service | Purpose | Rate Limit | Cost |
|---------|---------|------------|------|
| **Bluesky Jetstream** | Real-time social data | Unlimited (WebSocket) | Free |
| **Twitter API v2** | Social media monitoring | 500k tweets/month | $100/mo |
| **Reddit API (PRAW)** | Forum discussions | 60 req/min | Free |
| **Google Maps API** | Geocoding user locations | 10k req/month | $0.005/req |
| **SendGrid** | Email notifications | 100k emails/month | $20/mo |
| **Slack Webhooks** | Team alerts | Unlimited | Free |

---

## 6. Data Requirements

### 6.1 Data Sources

| Source | Type | Volume | Refresh Rate | Format |
|--------|------|--------|--------------|--------|
| **Bluesky Jetstream** | Streaming | 50k msg/day | Real-time | JSON |
| **Twitter/X** | Streaming + REST | 80k tweets/day | Real-time | JSON |
| **Reddit** | REST API | 20k posts/day | Every 5 min | JSON |
| **Forums** | Web scraping | 5k posts/day | Every 30 min | HTML → JSON |
| **Customer Support** | CRM export | 2k tickets/day | Daily batch | CSV |

### 6.2 Data Schema

#### 6.2.1 Raw Message Schema
```json
{
  "message_id": "uuid",
  "platform": "bluesky | twitter | reddit",
  "content": "text",
  "author_id": "string",
  "timestamp": "ISO8601",
  "metadata": {
    "likes": "int",
    "retweets": "int",
    "location": "string",
    "language": "string"
  }
}
```

#### 6.2.2 Processed Message Schema
```json
{
  "message_id": "uuid",
  "sentiment": {
    "label": "positive | neutral | negative",
    "scores": {"pos": 0.8, "neu": 0.15, "neg": 0.05},
    "confidence": 0.92
  },
  "topics": ["battery", "charging"],
  "entities": {
    "vehicle_model": ["TechDrive X"],
    "vin": ["5YJ3E1EA6NF012345"],
    "competitors": ["Tesla"]
  },
  "cluster_id": 47,
  "anomaly_score": 0.78,
  "features": [...100+ features]
}
```

### 6.3 Data Storage

| Data Type | Storage | Retention | Size (Annual) |
|-----------|---------|-----------|---------------|
| **Raw Messages** | TimescaleDB | 1 year | 2TB |
| **Processed Messages** | TimescaleDB | 1 year | 5TB |
| **Embeddings** | Redis (hot) + PostgreSQL (cold) | 90 days (hot) | 200GB |
| **Model Artifacts** | MinIO | 2 years | 50GB |
| **Logs** | Elasticsearch | 90 days | 500GB |
| **Metrics** | Prometheus | 30 days | 100GB |

### 6.4 Data Quality Requirements

| ID | Requirement | Target | Validation |
|----|-------------|--------|------------|
| **DQ-101** | Data completeness (no missing critical fields) | ≥98% | Great Expectations |
| **DQ-102** | Data accuracy (correct sentiment labels) | ≥90% | Human review (500 samples/week) |
| **DQ-103** | Data freshness (processing delay) | <2 minutes | Monitoring alerts |
| **DQ-104** | Duplicate rate | <2% | Deduplication logic |
| **DQ-105** | Language detection accuracy | ≥95% | langdetect validation |

---

## 7. ML Model Requirements

### 7.1 Model Inventory

| Model | Purpose | Architecture | Performance Target | Inference Time |
|-------|---------|--------------|-------------------|----------------|
| **Sentiment Ensemble** | Classify sentiment | RoBERTa + DistilBERT + VADER | F1 ≥ 0.90 | <50ms/msg |
| **Topic Model** | Discover topics | BERTopic (incremental) | Coherence ≥ 0.60 | <100ms/batch |
| **Clustering** | Group similar messages | MiniBatchKMeans | Silhouette ≥ 0.45 | <30ms/msg |
| **Anomaly Detection** | Flag unusual patterns | Isolation Forest | AUC-ROC ≥ 0.85 | <20ms/msg |
| **Forecasting** | Predict trends | Prophet + LSTM | MAPE <10% | <200ms/forecast |
| **NER** | Extract entities | SpaCy large + custom | F1 ≥ 0.85 | <30ms/msg |
| **Emotion Detection** | Identify emotions | DistilRoBERTa (GoEmotions) | Accuracy ≥ 0.75 | <40ms/msg |

### 7.2 Model Performance Requirements

| Metric | Sentiment | Topic | Clustering | Anomaly | NER |
|--------|-----------|-------|------------|---------|-----|
| **Accuracy** | ≥0.88 | N/A | N/A | N/A | ≥0.85 |
| **Precision** | ≥0.90 | N/A | N/A | ≥0.80 | ≥0.87 |
| **Recall** | ≥0.88 | N/A | N/A | ≥0.75 | ≥0.83 |
| **F1 Score** | ≥0.90 | N/A | N/A | N/A | ≥0.85 |
| **AUC-ROC** | ≥0.92 | N/A | N/A | ≥0.85 | N/A |
| **Coherence** | N/A | ≥0.60 | N/A | N/A | N/A |
| **Silhouette** | N/A | N/A | ≥0.45 | N/A | N/A |
| **MAPE** | N/A | N/A | N/A | N/A | N/A |

### 7.3 Model Training Requirements

| ID | Requirement | Details |
|----|-------------|---------|
| **MTR-101** | Training data SHALL include 100k+ labeled messages | Manual labeling + weak supervision |
| **MTR-102** | Models SHALL be retrained weekly with new data | Airflow scheduled jobs |
| **MTR-103** | Training SHALL use stratified sampling for class balance | Scikit-learn StratifiedKFold |
| **MTR-104** | Hyperparameter tuning SHALL use Bayesian optimization | Optuna framework |
| **MTR-105** | Model artifacts SHALL be versioned in MLflow | Semantic versioning |
| **MTR-106** | Training SHALL log metrics, params, artifacts | MLflow tracking |
| **MTR-107** | Cross-validation SHALL use 5-fold CV | Minimum 5 folds |

### 7.4 Model Deployment Requirements

| ID | Requirement | Details |
|----|-------------|---------|
| **MDR-101** | Models SHALL be containerized using Docker | Separate containers per model |
| **MDR-102** | Models SHALL support versioned endpoints (e.g., /v1/predict) | FastAPI routing |
| **MDR-103** | Model updates SHALL have zero downtime | Blue-green deployment |
| **MDR-104** | Models SHALL be A/B tested before full rollout | 10% traffic to challenger |
| **MDR-105** | Failed deployments SHALL auto-rollback | Health check failures trigger rollback |
| **MDR-106** | Model predictions SHALL be logged for retraining | 100% prediction logging |

### 7.5 Model Monitoring Requirements

| ID | Requirement | Tool | Frequency |
|----|-------------|------|-----------|
| **MMR-101** | Monitor prediction distribution for drift | Evidently AI | Hourly |
| **MMR-102** | Track model latency (p50, p95, p99) | Prometheus | Real-time |
| **MMR-103** | Alert on accuracy drop >5% | Custom alerting | Daily |
| **MMR-104** | Monitor data schema changes | Great Expectations | On ingestion |
| **MMR-105** | Track model resource usage (CPU, RAM) | cAdvisor | Real-time |

---

## 8. Use Case Specifications

### Use Case 1: Critical Safety Issue Detection

**UC-001: Detect and Escalate Battery Safety Anomaly**

| Attribute | Details |
|-----------|---------|
| **Use Case ID** | UC-001 |
| **Use Case Name** | Critical Safety Issue Detection & Escalation |
| **Priority** | Critical |
| **Actors** | - **Primary**: System (Automated)<br>- **Secondary**: Customer Support Agent, Battery Engineer, VP Engineering |
| **Preconditions** | - Data ingestion pipeline operational<br>- Anomaly detection model deployed<br>- Alert notification system configured |
| **Postconditions** | - P1 incident ticket created<br>- Engineering team notified<br>- Affected VINs identified<br>- Customer proactive outreach initiated |
| **Trigger** | Customer posts about battery issue on social media |
| **Business Value** | Prevent recall ($6.5M savings per incident) |

#### Main Flow
1. **Customer Action**: Sarah Chen posts on Bluesky: *"My TechDrive X battery is draining faster than usual. Lost 15% overnight while parked. VIN: 5YJ3E1EA6NF012345"*
2. **System Ingests Post** (0-2s):
   - Bluesky Jetstream captures post via WebSocket
   - Message pushed to Redis Stream with timestamp
3. **System Extracts Features** (2-5s):
   - Text statistics: 23 words, 3 hashtags, 1 VIN
   - NER: Vehicle model "TechDrive X", VIN "5YJ3E1EA6NF012345", component "battery", metric "15%"
   - Sentiment lexicon: "draining", "lost", "issue" (negative indicators)
4. **System Runs ML Pipeline** (5-10s):
   - **Sentiment**: RoBERTa → 82% negative (confidence: 0.91)
   - **NER**: Extracts VIN, model, component
   - **Clustering**: Assigns to Cluster #47 "Battery Drain Issues" (12 similar posts in 48h)
   - **Topic**: Battery Performance (95% confidence)
5. **System Detects Anomaly** (10-12s):
   - Isolation Forest score: **0.78** (above 0.70 threshold)
   - Pattern: 13 posts from different users, same VIN prefix (5YJ3E1EA6NF01***)
   - Production batch: Week 47, 2025
6. **System Creates Incident** (12-15s):
   - Ticket ID: INC-2026-001847
   - Severity: P1 (Safety-Critical)
   - Affected vehicles: 487 (VIN lookup in production DB)
7. **System Sends Alerts** (15-30s):
   - Email to Battery Engineering Team
   - Slack notification to #critical-alerts channel
   - Dashboard updates with red banner
8. **Engineering Reviews** (Within 15 min):
   - Dr. Jennifer Park receives alert
   - Pulls telemetry data for 487 VINs
   - Identifies root cause: BMS firmware v2.4.7 bug
9. **Support Team Responds** (Within 30 min):
   - Alex Rodriguez acknowledges alert
   - Generates personalized email to 487 affected customers
   - Responds to Sarah's original post on Bluesky
10. **Resolution** (Within 24 hours):
    - OTA firmware update v2.4.8 deployed
    - Sarah's vehicle receives update
    - Sentiment monitoring shows recovery (82% neg → 68% pos)

#### Alternative Flows

**Alt-1: False Positive (Anomaly score 0.71-0.75)**
- 5a. Anomaly score below critical threshold (0.75)
- 5b. System creates P2 ticket instead of P1
- 5c. Human review within 2 hours instead of immediate escalation

**Alt-2: VIN Not Found**
- 4a. NER fails to extract VIN
- 4b. System flags for manual review
- 4c. Support agent requests VIN from customer

**Alt-3: Duplicate Issue**
- 6a. Incident INC-2026-001847 already exists
- 6b. System adds message to existing incident
- 6c. Updates affected vehicle count

#### Exception Flows

**Exc-1: ML Model Unavailable**
- 4a. Sentiment model fails to load
- 4b. System falls back to VADER (rule-based)
- 4c. Alert sent to MLOps team
- 4d. Processing continues with degraded accuracy

**Exc-2: Database Connection Lost**
- 6a. PostgreSQL connection timeout
- 6b. System retries 3 times with exponential backoff
- 6c. If failure persists, incident logged to file
- 6d. Alert sent to DevOps team

**Exc-3: API Rate Limit Exceeded**
- 1a. Bluesky API returns 429 Too Many Requests
- 1b. System backs off for 60 seconds
- 1c. Messages queued in Redis (max 100k)
- 1d. Resume ingestion after cooldown

#### Success Metrics
- **Detection Time**: 1 minute (vs. 72 hours baseline)
- **Accuracy**: 94% (13 true positives out of 13 alerts)
- **Time to Resolution**: 24 hours (vs. 15 days baseline)
- **Cost Savings**: $6.5M per incident avoided
- **Customer Satisfaction**: 92% (survey result)

---

### Use Case 2: Feature Request Intelligence

**UC-002: Identify and Prioritize Customer Feature Requests**

| Attribute | Details |
|-----------|---------|
| **Use Case ID** | UC-002 |
| **Use Case Name** | Feature Request Discovery & ROI Analysis |
| **Priority** | High |
| **Actors** | - **Primary**: Product Manager<br>- **Secondary**: System, Marketing Team, Engineering Team |
| **Preconditions** | - Topic modeling pipeline operational<br>- Clustering model deployed<br>- Feature request dashboard configured |
| **Postconditions** | - Feature requests clustered and ranked<br>- Market sizing and ROI estimates generated<br>- Product roadmap updated |
| **Trigger** | Weekly automated report generation OR Product Manager accesses dashboard |
| **Business Value** | Capture $5.2M/year in feature-driven sales |

#### Main Flow
1. **System Collects Data** (Continuous):
   - Monitors 150k+ daily social media mentions
   - Filters for feature-related keywords ("wish", "would love", "should have", "needs")
   - Stores in feature_requests table
2. **System Clusters Requests** (Weekly batch):
   - Runs MiniBatchKMeans on 10k+ feature mentions
   - Identifies 50-100 distinct feature clusters
   - Example cluster: "Pet Mode / Dog Mode" (2,847 mentions)
3. **System Applies Topic Modeling**:
   - BERTopic assigns topic labels to clusters
   - Topic: "Climate Control - Pet Safety"
   - Keywords: "dog", "pet", "temperature", "leave", "safe"
4. **System Calculates Metrics**:
   - **Volume**: 2,847 unique mentions over 30 days
   - **Sentiment**: 94% positive interest
   - **Demographics**: 68% families, age 30-45, suburban
   - **Geography**: 45% California, 20% Texas, 15% Florida
   - **Willingness to Pay**: Extracted from posts ("would pay $500", "worth $800")
   - **Average WTP**: $650 estimated
5. **System Estimates Market Size**:
   - Total addressable market: 45,000 customers/year (8% of sales)
   - Revenue potential: 45,000 × $650 = $29.25M/year
   - Development cost estimate: $2M (6-month timeline)
   - ROI: 1,362% over 3 years
6. **System Generates Report**:
   - Weekly email sent to product@techdrive.com
   - Dashboard updated with top 10 feature requests
   - Includes competitive analysis (Tesla has Dog Mode, TechDrive doesn't)
7. **Product Manager Reviews**:
   - Accesses Product Insights Dashboard
   - Sorts by ROI, volume, sentiment
   - Pet Mode ranks #1
8. **Product Manager Takes Action**:
   - Adds "Pet Mode" to Q3 roadmap
   - Assigns to Engineering Team
   - Estimated launch: 6 months
9. **System Tracks Progress**:
   - Monitors sentiment for "pet mode" keyword
   - Alerts when competitor launches similar feature
   - Measures sentiment lift after feature announcement

#### Alternative Flows

**Alt-1: Low Confidence Feature**
- 5a. Market size estimate has low confidence (< 60%)
- 5b. System flags for manual validation
- 5c. Product Manager conducts customer survey (500 respondents)
- 5d. Refines market size estimate

**Alt-2: Negative Sentiment Feature**
- 4a. Sentiment is 70% negative (complaint about missing feature)
- 4b. System elevates priority (customer frustration indicator)
- 4c. Competitive gap identified (competitors have this feature)

**Alt-3: Duplicate Feature Request**
- 3a. Cluster matches existing feature in roadmap
- 3b. System links to roadmap item
- 3c. Updates demand metrics for existing feature

#### Exception Flows

**Exc-1: Insufficient Data**
- 2a. Feature cluster has <50 mentions
- 2b. System marks as "Emerging Trend - Monitor"
- 2c. No ROI calculation (insufficient data)

#### Success Metrics
- **Detection Time**: 1 week (vs. 4 months baseline)
- **Accuracy**: 87% (validated via customer surveys)
- **Features Identified**: 10-15 per quarter
- **Revenue Impact**: $5.2M/year from feature-driven sales
- **Time-to-Market**: 12 months (vs. 18 months baseline)

---

### Use Case 3: Real-Time Campaign Monitoring

**UC-003: Optimize Marketing Campaign in Real-Time**

| Attribute | Details |
|-----------|---------|
| **Use Case ID** | UC-003 |
| **Use Case Name** | Real-Time Marketing Campaign Optimization |
| **Priority** | High |
| **Actors** | - **Primary**: Marketing Manager<br>- **Secondary**: System, CMO |
| **Preconditions** | - Campaign tagged in system (#TechDriveXPro)<br>- Sentiment tracking enabled<br>- Marketing dashboard configured |
| **Postconditions** | - Campaign performance measured<br>- Optimization recommendations generated<br>- Budget reallocated based on insights |
| **Trigger** | Campaign launch OR hourly automated analysis |
| **Business Value** | Save $2.2M in wasted ad spend + $11M incremental revenue |

#### Main Flow
1. **Marketing Launches Campaign** (Day 1):
   - Campaign: "TechDrive X Pro Launch"
   - Budget: $5M over 30 days
   - Target: 75% positive sentiment, 50,000 mentions
2. **System Monitors Mentions** (Hourly):
   - Tracks hashtag #TechDriveXPro
   - Collects 5,000 mentions in first 4 hours
3. **System Analyzes Sentiment** (Hour 4):
   - Overall sentiment: **62% positive** (below 75% target)
   - Aspect-based sentiment:
     - Design: 89% positive ✅
     - Technology: 78% positive ✅
     - **Price: 45% positive** ⚠️ (key issue)
     - Range: 68% positive
4. **System Identifies Issues**:
   - Topic clustering reveals "Price vs. Value" concerns
   - 342 mentions: "Expensive for the range", "Tesla Model Y better value"
   - Competitor mentions: Tesla Model Y referenced 89 times (competitive threat)
5. **System Generates Alert** (Hour 5):
   - Email to marketing@techdrive.com
   - Dashboard shows red flag on "Price" aspect
   - **Recommended Actions**:
     - Shift messaging from "luxury design" to "total cost of ownership"
     - Launch comparison campaign vs. Tesla (emphasize value)
     - Increase influencer partnerships (tech-focused)
6. **Marketing Manager Reviews** (Day 2):
   - Accesses Campaign Analytics Dashboard
   - Sees sentiment trend declining
   - Reviews AI recommendations
7. **Marketing Takes Action** (Day 2):
   - Pauses underperforming ads (luxury focus)
   - Launches new creative: "Own for Less" (TCO calculator)
   - Reallocates $500k budget to digital channels
8. **System Tracks Impact** (Days 3-7):
   - Sentiment improves: 62% → 78% positive
   - Purchase intent mentions increase 23%
   - Competitive comparison sentiment shifts positive
9. **Campaign Closes** (Day 30):
   - Final sentiment: 82% positive (exceeds 75% target)
   - Total mentions: 54,000 (exceeds 50k target)
   - Estimated sales impact: 1,200 incremental units ($48M revenue)
   - Ad spend savings: $2.2M (avoided waste on underperforming ads)

#### Alternative Flows

**Alt-1: Campaign Exceeding Targets**
- 3a. Sentiment is 85% positive (above 75% target)
- 3b. System recommends increasing budget to capture momentum
- 3c. Marketing Manager approves $1M additional spend

**Alt-2: Competitor Crisis**
- 4a. Competitor (Rivian) has negative event (delivery delays)
- 4b. System detects opportunity (2,500 negative Rivian mentions)
- 4c. Marketing activates "Ready Now" conquest campaign

#### Exception Flows

**Exc-1: Data Delay**
- 2a. Twitter API has 30-minute outage
- 2b. System continues with Bluesky/Reddit data
- 2c. Alert sent to monitoring team

#### Success Metrics
- **Response Time**: 4 hours (vs. 2 weeks baseline)
- **Sentiment Improvement**: +20 percentage points
- **Budget Efficiency**: $2.2M saved
- **Revenue Impact**: $48M incremental
- **ROI**: 1,127% on campaign

---

### Use Case 4: Competitor Intelligence Monitoring

**UC-004: Track Competitor Product Launch and Identify Conquest Opportunities**

| Attribute | Details |
|-----------|---------|
| **Use Case ID** | UC-004 |
| **Use Case Name** | Competitive Intelligence & Conquest Campaign |
| **Priority** | Medium |
| **Actors** | - **Primary**: Competitive Intelligence Analyst<br>- **Secondary**: Marketing Team, Sales Team |
| **Preconditions** | - Competitor tracking configured (12 EV brands)<br>- Multi-brand sentiment model deployed |
| **Postconditions** | - Competitor launch monitored<br>- Weaknesses identified<br>- Conquest campaign activated |
| **Trigger** | Competitor product launch OR weekly competitive report |
| **Business Value** | $3.5M/year in conquest sales |

#### Main Flow
1. **System Monitors Competitors** (Continuous):
   - Tracks 12 brands: Tesla, Rivian, Lucid, BYD, Polestar, etc.
   - Collects 200k+ daily mentions across all brands
2. **Competitor Announces Launch** (Pre-Launch):
   - Rivian announces "R2" model (affordable SUV)
   - System detects 15,000 mentions/day (2 weeks before launch)
   - Sentiment: 72% positive (high interest)
3. **System Analyzes Threat** (Pre-Launch):
   - Topic modeling: "Affordable", "Adventure", "Family SUV"
   - Overlap analysis: 65% overlap with TechDrive's target segment
   - Threat level: **High**
4. **System Tracks Launch Day**:
   - Real-time sentiment monitoring
   - Hour 0-6: 85% positive sentiment
   - Hour 12: **Sudden drop to 58% positive** (anomaly detected)
5. **System Identifies Issue**:
   - Clustering reveals "Delivery Delay" pain point
   - 2,500 negative mentions in 4 hours
   - Key phrases: "6-month wait", "delayed again", "frustrating"
6. **System Sends Alert** (Hour 12):
   - Email to competitive-intel@techdrive.com
   - Dashboard shows opportunity: "Rivian Delivery Crisis"
   - **Recommended Action**: Activate "Ready Now" conquest campaign
7. **Marketing Activates Campaign** (Same Day):
   - Targeted ads to Rivian reservation holders
   - Message: "Drive Home Today - No Waiting"
   - Budget: $200k (rapid deployment)
8. **System Tracks Results** (48 hours):
   - 350 conquest sales (Rivian → TechDrive switchers)
   - Average vehicle price: $40k
   - Revenue impact: $14M
   - Campaign ROI: 6,900%
9. **System Generates Report** (Weekly):
   - Competitive positioning update
   - Rivian sentiment: 58% (down from 72%)
   - TechDrive sentiment: 74% (up from 71%)
   - Market share estimate: TechDrive +0.5%

#### Success Metrics
- **Detection Time**: 12 hours (real-time crisis monitoring)
- **Response Time**: <24 hours (campaign activation)
- **Conquest Sales**: 350 units in 48 hours
- **Revenue Impact**: $14M
- **Market Share Gain**: +0.5%

---

### Use Case 5: Support Ticket Deflection

**UC-005: Automatically Resolve Common Customer Questions**

| Attribute | Details |
|-----------|---------|
| **Use Case ID** | UC-005 |
| **Use Case Name** | Automated Customer Support Deflection |
| **Priority** | Medium |
| **Actors** | - **Primary**: Customer<br>- **Secondary**: System, Support Agent |
| **Preconditions** | - Knowledge base populated with FAQs<br>- NER model deployed<br>- Auto-response system configured |
| **Postconditions** | - Customer question answered<br>- Support ticket avoided<br>- Sentiment improved |
| **Trigger** | Customer posts question on social media or forum |
| **Business Value** | $97k/year in saved agent time |

#### Main Flow
1. **Customer Posts Question** (Forum):
   - Post: *"Help! My TechDrive won't charge past 80%. Is this broken?"*
   - Sentiment: Frustrated (75% negative)
2. **System Processes Question** (Real-time):
   - NER extracts: "80%" charge limit
   - Topic classification: "Charging Issues"
   - Intent detection: "Troubleshooting Request"
3. **System Searches Knowledge Base**:
   - Matches to FAQ: "Battery Protection Mode limits charging to 80%"
   - Confidence: 92%
4. **System Generates Response** (2 minutes):
   - Template-based response with personalization
   - Response: *"Hi! This is actually a feature, not a bug. Your TechDrive has Battery Protection Mode enabled..."*
5. **System Posts Auto-Reply**:
   - Reply posted to forum thread
   - Tagged with @TechDriveSupport
6. **Customer Responds**:
   - *"Oh, thanks! I didn't know that. How do I turn it off for road trips?"*
7. **System Provides Follow-Up**:
   - *"You can disable it in Settings > Charging > Battery Protection > Off"*
8. **Customer Satisfied**:
   - *"Perfect, thanks!"*
   - Sentiment shifts: 75% negative → 90% positive
9. **System Logs Interaction**:
   - Support ticket avoided (saved 45 min agent time = $18)
   - Knowledge base article gets +1 helpful vote
   - NPS score: 9/10 (self-service satisfaction)

#### Success Metrics
- **Deflection Rate**: 30% (450 tickets/month avoided)
- **Response Time**: 2 minutes (vs. 48 hours for agent)
- **Accuracy**: 88% (correct resolution on first try)
- **Cost Savings**: $97k/year
- **Customer Satisfaction**: 88% NPS

---

## 9. User Stories

### 9.1 Customer Support Agent Stories

| ID | User Story | Acceptance Criteria | Priority |
|----|-----------|---------------------|----------|
| **US-101** | As a **Support Agent**, I want to see real-time alerts for critical issues so that I can respond to customers proactively | - Alerts appear within 1 minute of detection<br>- P1 alerts highlighted in red<br>- One-click access to message details | Critical |
| **US-102** | As a **Support Agent**, I want to view trending customer complaints so that I can prepare responses | - Dashboard shows top 10 trending topics<br>- Updates every 5 minutes<br>- Drill-down to individual messages | High |
| **US-103** | As a **Support Agent**, I want to respond to social media posts directly from the dashboard | - One-click response button<br>- Pre-populated templates<br>- Post to platform API | Medium |
| **US-104** | As a **Support Agent**, I want to export daily reports of customer issues | - CSV export with all fields<br>- Date range filter<br>- Email delivery option | Low |

### 9.2 Product Manager Stories

| ID | User Story | Acceptance Criteria | Priority |
|----|-----------|---------------------|----------|
| **US-201** | As a **Product Manager**, I want to see top feature requests ranked by ROI so that I can prioritize the roadmap | - Feature requests listed with market size<br>- ROI calculated automatically<br>- Sorted by revenue potential | Critical |
| **US-202** | As a **Product Manager**, I want to track sentiment for specific vehicle models | - Filter by model name<br>- Sentiment trend over time<br>- Comparison across models | High |
| **US-203** | As a **Product Manager**, I want to identify geographic markets with high demand | - Geographic heatmap visualization<br>- Sentiment by state/city<br>- Market size estimates | Medium |
| **US-204** | As a **Product Manager**, I want to compare our features with competitors | - Side-by-side feature comparison<br>- Sentiment per feature<br>- Gap analysis | High |

### 9.3 Marketing Manager Stories

| ID | User Story | Acceptance Criteria | Priority |
|----|-----------|---------------------|----------|
| **US-301** | As a **Marketing Manager**, I want to monitor campaign sentiment in real-time | - Campaign-specific dashboard<br>- Hourly sentiment updates<br>- Alerts for <70% positive | Critical |
| **US-302** | As a **Marketing Manager**, I want AI recommendations to optimize campaigns | - AI generates 3-5 actionable recommendations<br>- Based on sentiment and topic analysis<br>- Confidence scores provided | High |
| **US-303** | As a **Marketing Manager**, I want to track competitor campaign performance | - Multi-brand sentiment comparison<br>- Competitive positioning chart<br>- Share of voice metrics | Medium |
| **US-304** | As a **Marketing Manager**, I want to export sentiment data for executive reports | - PowerPoint-friendly charts<br>- PDF export with branding<br>- Scheduled weekly delivery | Low |

### 9.4 Engineering Manager Stories

| ID | User Story | Acceptance Criteria | Priority |
|----|-----------|---------------------|----------|
| **US-401** | As an **Engineering Manager**, I want to receive alerts for technical issues by VIN/batch | - VIN extraction from posts<br>- Production batch identification<br>- Affected vehicle count | Critical |
| **US-402** | As an **Engineering Manager**, I want to see root cause hypotheses for issues | - AI-generated root cause suggestions<br>- Probability scores<br>- Link to similar past issues | High |
| **US-403** | As an **Engineering Manager**, I want to track issue resolution time | - Time from detection to closure<br>- SLA tracking (P1: 24h, P2: 72h)<br>- Trend analysis | Medium |

### 9.5 Executive Stories

| ID | User Story | Acceptance Criteria | Priority |
|----|-----------|---------------------|----------|
| **US-501** | As an **Executive**, I want a single dashboard showing business health | - Brand NPS score<br>- Sentiment trend<br>- Critical issues count<br>- ROI metrics | Critical |
| **US-502** | As an **Executive**, I want automated weekly executive summaries | - PDF report emailed every Monday 8 AM<br>- Key metrics, risks, opportunities<br>- 1-page executive summary | High |
| **US-503** | As an **Executive**, I want to see financial impact of the system | - Cost savings (by category)<br>- Revenue impact<br>- ROI calculation | High |

### 9.6 Data Scientist Stories

| ID | User Story | Acceptance Criteria | Priority |
|----|-----------|---------------------|----------|
| **US-601** | As a **Data Scientist**, I want to track model performance metrics in MLflow | - Metrics logged for every experiment<br>- Comparison view for models<br>- Hyperparameter tracking | Critical |
| **US-602** | As a **Data Scientist**, I want to detect model drift automatically | - Evidently AI reports generated hourly<br>- Alerts when drift detected<br>- Visualization of distribution changes | High |
| **US-603** | As a **Data Scientist**, I want to A/B test new models safely | - 10% traffic to challenger model<br>- Side-by-side metric comparison<br>- Automatic rollback on failure | High |
| **US-604** | As a **Data Scientist**, I want to explain model predictions for auditing | - SHAP values for P1 alerts<br>- Feature importance visualization<br>- Export to PDF | Medium |

---

## 10. Acceptance Criteria

### 10.1 Functional Acceptance Criteria

| Feature | Acceptance Criteria | Test Method |
|---------|-------------------|-------------|
| **Real-Time Ingestion** | - Process 1,500 msg/s sustained<br>- <50ms queue latency<br>- 99.9% message delivery | Load testing (JMeter) |
| **Sentiment Analysis** | - F1 score ≥ 0.90<br>- Inference time <50ms/msg<br>- Confidence scores provided | Model validation |
| **Anomaly Detection** | - AUC-ROC ≥ 0.85<br>- Alert within 30 seconds<br>- False positive rate <5% | Backtesting on historical data |
| **Dashboard** | - Load time <2 seconds<br>- Auto-refresh every 5 seconds<br>- Mobile responsive | Frontend testing (Cypress) |
| **Alerting** | - Email sent within 1 minute<br>- Slack notification within 30 seconds<br>- Alert deduplication works | Integration testing |

### 10.2 Non-Functional Acceptance Criteria

| Requirement | Acceptance Criteria | Test Method |
|-------------|-------------------|-------------|
| **Performance** | - 1,500 msg/s throughput<br>- p95 latency <200ms<br>- API p99 <100ms | Performance testing (k6) |
| **Scalability** | - Horizontal scaling to 10k msg/s<br>- Handle 100 concurrent users | Scalability testing |
| **Availability** | - 99.9% uptime (43 min downtime/month)<br>- Auto-recovery in <5 min | Chaos engineering (Gremlin) |
| **Security** | - Pass OWASP Top 10 scan<br>- All data encrypted (TLS 1.3)<br>- No PII in logs | Security audit |
| **Maintainability** | - >80% code coverage<br>- API documented (OpenAPI)<br>- Logs in JSON format | Code review + SonarQube |

---

## 11. Constraints & Assumptions

### 11.1 Constraints

| Type | Constraint | Impact |
|------|-----------|--------|
| **Budget** | Total first-year budget: $1.25M (one-time + annual) | Limits cloud spend, team size |
| **Timeline** | Must launch MVP in 6 months | Requires phased rollout |
| **Hardware** | Optimized for 32GB RAM (single node) | Cannot use extremely large models |
| **Team** | 2 ML Engineers, 1 Data Scientist, 1 MLOps Engineer | Limited parallel development |
| **Data Access** | API rate limits (Twitter: 500k/mo, Reddit: 60/min) | May need multiple API keys |
| **Compliance** | Must comply with GDPR, CCPA | No PII storage, data retention limits |
| **Technology** | Python 3.11+ (company standard) | Cannot use other languages |

### 11.2 Assumptions

| Assumption | Risk if Invalid | Mitigation |
|------------|----------------|------------|
| **Social media APIs remain accessible** | Medium | Build multi-platform redundancy |
| **Customer posts contain actionable signals** | Low | Validated in market research |
| **32GB RAM sufficient for workload** | Low | Load tested and confirmed |
| **Models maintain >85% accuracy over time** | Medium | Continuous retraining pipeline |
| **TechDrive has production VIN database access** | High | Confirm API access before build |
| **Support team will adopt the system** | Medium | Change management and training |
| **Data volume remains <200k messages/day** | Low | Auto-scaling if exceeds |

---

## 12. Dependencies & Integrations

### 12.1 External Dependencies

| Dependency | Purpose | Criticality | Contingency |
|------------|---------|-------------|-------------|
| **Bluesky Jetstream API** | Primary data source | High | Fallback to Twitter/Reddit |
| **Twitter API v2** | Secondary data source | Medium | Continue with other sources |
| **Reddit API (PRAW)** | Tertiary data source | Low | Optional |
| **HuggingFace Models** | Pre-trained ML models | Critical | Cache models locally |
| **SendGrid API** | Email notifications | Medium | Use SMTP as backup |
| **Slack Webhooks** | Team alerts | Low | Email as alternative |
| **Google Maps API** | Geocoding | Low | Use cached locations |

### 12.2 Internal Integrations

| System | Integration Type | Data Flow | Frequency |
|--------|-----------------|-----------|-----------|
| **Production Database** | REST API | VIN → Vehicle details | On-demand |
| **CRM (Salesforce)** | REST API | Tickets → System | Real-time |
| **ServiceNow** | Webhook | System → Tickets | Real-time |
| **Data Warehouse** | Batch export | System → DW | Daily |
| **Active Directory** | LDAP | User authentication | On login |
| **Single Sign-On (SSO)** | SAML 2.0 | User authentication | On login |

### 12.3 Technology Dependencies

| Technology | Version | Purpose | License |
|-----------|---------|---------|---------|
| Python | 3.11+ | Runtime | PSF |
| PyTorch | 2.1+ | ML framework | BSD-3 |
| FastAPI | 0.104+ | Web framework | MIT |
| Redis | 7.x | Cache/Queue | BSD-3 |
| PostgreSQL | 15+ | Database | PostgreSQL |
| TimescaleDB | 2.x | Time-series extension | Apache 2.0 |
| Docker | 24.x | Containerization | Apache 2.0 |
| MLflow | 2.8+ | Experiment tracking | Apache 2.0 |
| Prometheus | 2.x | Monitoring | Apache 2.0 |
| Grafana | 10.x | Visualization | AGPL v3 |

---

## 📝 Appendices

### Appendix A: Glossary

| Term | Definition |
|------|------------|
| **VoC** | Voice of Customer - feedback and opinions from customers |
| **NER** | Named Entity Recognition - ML technique to extract entities (names, places, etc.) |
| **Embedding** | Vector representation of text for ML models |
| **Drift** | Change in data distribution over time affecting model accuracy |
| **MLOps** | Machine Learning Operations - practices for deploying and maintaining ML systems |
| **P1/P2** | Priority levels (P1 = Critical, P2 = High) |
| **SLA** | Service Level Agreement - guaranteed response/resolution time |
| **ROI** | Return on Investment - financial metric (Benefit / Cost × 100) |
| **NPS** | Net Promoter Score - customer loyalty metric (-100 to +100) |
| **AUC-ROC** | Area Under ROC Curve - model performance metric (0 to 1) |

### Appendix B: References

1. IEEE Std 830-1998 - Software Requirements Specification
2. ISO/IEC 25010:2011 - Systems and software Quality Requirements and Evaluation (SQuaRE)
3. NIST AI Risk Management Framework
4. GDPR Article 25 - Data Protection by Design
5. MLOps Maturity Model - Google Cloud
6. TimescaleDB Best Practices Documentation
7. PyTorch Model Optimization Guide
8. FastAPI Production Best Practices

---

**Document Approval:**

| Role | Name | Signature | Date |
|------|------|-----------|------|
| **Product Owner** | _____________ | _____________ | _______ |
| **Technical Lead** | _____________ | _____________ | _______ |
| **Data Science Lead** | _____________ | _____________ | _______ |
| **QA Lead** | _____________ | _____________ | _______ |
| **Stakeholder (Support)** | _____________ | _____________ | _______ |
| **Stakeholder (Product)** | _____________ | _____________ | _______ |
| **Stakeholder (Marketing)** | _____________ | _____________ | _______ |

---

**Version History:**

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | Feb 3, 2026 | ML Strategy Team | Initial requirements specification |

---

*End of Requirements Specification & Use Case Document*
