# 💾 Storage Requirements for EV-Pulse Analytics

**Last Updated**: February 3, 2026  
**Project**: Real-Time VoC Analytics Pipeline

---

## 📊 Total Storage Requirements

| Configuration | Minimum | Recommended | Production |
|---------------|---------|-------------|------------|
| **Total Space** | **50 GB** | **100 GB** | **500 GB+** |
| **SSD Required** | Yes (for performance) | Yes | Yes |

---

## 🔍 Detailed Space Breakdown

### 1. **Base System & Code** (~5 GB)

| Component | Size | Notes |
|-----------|------|-------|
| **Project Code** | 100 MB | Python source files, configs, scripts |
| **Python Environment** | 2 GB | Virtual env with all packages |
| **Node Modules** (frontend) | 500 MB | If using npm packages |
| **Git Repository** | 50 MB | Version history |
| **Documentation** | 50 MB | README, diagrams, guides |
| **Test Data** | 500 MB | Sample datasets for testing |
| **Jupyter Notebooks** | 200 MB | Experiment notebooks |
| **Config Files** | 10 MB | YAML, JSON configs |
| **Scripts** | 50 MB | Bash, Python automation scripts |
| **Subtotal** | **~3.5 GB** | |

---

### 2. **Docker Images** (~8 GB)

| Image | Size | Purpose |
|-------|------|---------|
| **PostgreSQL 15** | 300 MB | Main database |
| **TimescaleDB** | 350 MB | Time-series extension |
| **Redis 7** | 100 MB | Cache and queue |
| **Python 3.11 base** | 1 GB | Runtime environment |
| **FastAPI app** | 2 GB | Your app with dependencies |
| **MLflow** | 1.5 GB | Experiment tracking |
| **Prometheus** | 200 MB | Metrics collection |
| **Grafana** | 500 MB | Dashboards |
| **Nginx** (optional) | 150 MB | Web server |
| **Build cache** | 1.5 GB | Docker layer cache |
| **Subtotal** | **~8 GB** | |

**💡 Tip**: Use `docker system prune -a` to clean unused images (saves 2-3 GB).

---

### 3. **ML Models & Weights** (~15 GB)

| Model | Size | Format | Cache Location |
|-------|------|--------|----------------|
| **RoBERTa-base** | 500 MB | PyTorch | `~/.cache/huggingface/` |
| **DistilBERT** | 250 MB | PyTorch | `~/.cache/huggingface/` |
| **Sentence-Transformers** | 120 MB | PyTorch | `~/.cache/huggingface/` |
| **SpaCy en_core_web_lg** | 800 MB | SpaCy | `~/.cache/spacy/` |
| **VADER Lexicon** | 2 MB | Text file | Local |
| **BERTopic Models** | 1 GB | Mixed | `models/` |
| **Custom Fine-tuned Models** | 5 GB | PyTorch | `models/custom/` |
| **Model Checkpoints** | 3 GB | Training snapshots | `checkpoints/` |
| **ONNX Optimized Models** | 2 GB | Optimized inference | `models/onnx/` |
| **Quantized Models (int8)** | 1.5 GB | Smaller versions | `models/quantized/` |
| **Subtotal** | **~14 GB** | |

**💡 Tip**: Delete checkpoints after training to save 3 GB.

---

### 4. **Database Storage** (~20-50 GB)

#### PostgreSQL + TimescaleDB

**For 1 Month of Data** (assuming 10,000 posts/day):

| Table | Rows | Avg Row Size | Total Size |
|-------|------|--------------|------------|
| **raw_posts** | 300,000 | 2 KB | 600 MB |
| **processed_posts** | 300,000 | 1 KB | 300 MB |
| **sentiment_results** | 300,000 | 500 bytes | 150 MB |
| **features** | 300,000 | 5 KB | 1.5 GB |
| **embeddings** | 300,000 | 1.5 KB | 450 MB |
| **clusters** | 300,000 | 200 bytes | 60 MB |
| **topics** | 1,000 | 10 KB | 10 MB |
| **anomalies** | 5,000 | 1 KB | 5 MB |
| **alerts** | 2,000 | 2 KB | 4 MB |
| **user_metadata** | 50,000 | 500 bytes | 25 MB |
| **Indexes** | - | - | 1 GB |
| **WAL Logs** | - | - | 500 MB |
| **Subtotal (1 month)** | | | **~4.6 GB** |

**Scaling by Time:**
- **1 week**: ~1.2 GB
- **1 month**: ~5 GB
- **3 months**: ~15 GB
- **6 months**: ~30 GB
- **1 year**: ~60 GB

**💡 Student Recommendation**: Keep 1-3 months of data, archive older data.

---

### 5. **Redis Cache** (~2-6 GB)

| Data Type | Size | Retention |
|-----------|------|-----------|
| **Message Queue** | 500 MB | Real-time (1 hour) |
| **Embedding Cache** | 3 GB | Hot cache (100k items) |
| **Feature Cache** | 1 GB | Recent features |
| **Session Data** | 100 MB | Active sessions |
| **Rate Limiting** | 50 MB | Request counters |
| **Temporary Results** | 500 MB | Processing buffers |
| **Subtotal** | **~5 GB** | |

**💡 Tip**: Redis is in-memory. Set `maxmemory 4gb` and eviction policy `allkeys-lru`.

---

### 6. **MLflow Artifacts** (~5-10 GB)

| Artifact Type | Size | Purpose |
|---------------|------|---------|
| **Experiment Logs** | 500 MB | Training history |
| **Model Registry** | 3 GB | Versioned models |
| **Metrics & Params** | 200 MB | Experiment metadata |
| **Plots & Charts** | 500 MB | Visualization artifacts |
| **Datasets** | 2 GB | Training/validation data |
| **Run Artifacts** | 2 GB | Custom outputs |
| **Subtotal** | **~8 GB** | |

**💡 Tip**: Clean old experiments every month: `mlflow gc --backend-store-uri sqlite:///mlflow.db`

---

### 7. **Logs & Monitoring** (~2-5 GB)

| Log Type | Daily Size | 30-Day Size | Retention |
|----------|------------|-------------|-----------|
| **Application Logs** | 50 MB | 1.5 GB | 30 days |
| **API Access Logs** | 100 MB | 3 GB | 30 days |
| **Error Logs** | 10 MB | 300 MB | 90 days |
| **Prometheus Metrics** | 20 MB | 600 MB | 15 days |
| **Grafana Data** | 10 MB | 300 MB | 30 days |
| **Docker Logs** | 30 MB | 900 MB | 7 days |
| **Subtotal (30 days)** | | **~6.6 GB** | |

**💡 Tip**: Use log rotation:
```bash
# Rotate logs daily, keep 7 days
/var/log/app/*.log {
    daily
    rotate 7
    compress
    delaycompress
}
```

---

### 8. **Backup & Snapshots** (Optional) (~10 GB)

| Backup Type | Size | Frequency |
|-------------|------|-----------|
| **Database Dump** | 5 GB | Daily |
| **Code Snapshot** | 100 MB | On git push |
| **Docker Volumes** | 3 GB | Weekly |
| **Config Backup** | 10 MB | On change |
| **Subtotal** | **~8 GB** | (Keep 2 copies = 16 GB) |

**💡 Student Tip**: Skip backups for learning projects, rely on Git.

---

## 📦 Storage by Project Phase

### **Phase 1: Development (Weeks 1-4)**
```
Code & Environment:     3.5 GB
Docker Images:          8 GB
ML Models:              5 GB (only 2-3 models)
Sample Data:            1 GB (small dataset)
Logs:                   500 MB
-----------------------------------
Total:                 ~18 GB
```

### **Phase 2: Testing (Weeks 5-8)**
```
Phase 1:               18 GB
More Models:            5 GB (additional models)
Test Data:              3 GB (larger datasets)
MLflow:                 3 GB
Logs:                   2 GB
-----------------------------------
Total:                 ~31 GB
```

### **Phase 3: Production-Like (Weeks 9-12)**
```
Phase 2:               31 GB
Full Database:         15 GB (3 months data)
Redis Cache:            5 GB
MLflow Full:            8 GB
Monitoring:             3 GB
Backups:                10 GB
-----------------------------------
Total:                 ~72 GB
```

---

## 💾 Recommended Disk Allocation

### **Student Setup (Minimum Viable)**
```
OS Partition:           C:\ (Windows) or / (Linux)
Free Space Required:    50 GB

Breakdown:
- Windows/Linux OS:     25 GB (reserved)
- Project:              18 GB (Phase 1)
- Workspace:            5 GB (other files)
- Buffer:               2 GB (safety margin)
-----------------------------------
Total Disk:            ≥ 50 GB free
```

### **Recommended Setup (Comfortable)**
```
OS Partition:           C:\ or /
Free Space Required:    100 GB

Breakdown:
- OS:                   25 GB
- Project:              50 GB (all phases)
- Other projects:       15 GB
- Buffer:               10 GB
-----------------------------------
Total Disk:            ≥ 100 GB free
```

### **Production Setup (Enterprise)**
```
OS:                     / or C:\     50 GB
Data:                   /data        200 GB
Models:                 /models      50 GB
Logs:                   /logs        20 GB
Backups:                /backups     100 GB
-----------------------------------
Total:                 420 GB
```

---

## 🧹 Space Optimization Tips

### **Save 10-20 GB with These Commands:**

#### 1. Clean Docker (Saves ~5 GB)
```bash
# Remove unused containers, images, networks
docker system prune -a --volumes

# Remove dangling images
docker image prune -a

# Clean build cache
docker builder prune
```

#### 2. Clean Python Cache (Saves ~1 GB)
```bash
# Remove __pycache__
find . -type d -name __pycache__ -exec rm -r {} +

# Remove .pyc files
find . -name "*.pyc" -delete

# Clean pip cache
pip cache purge
```

#### 3. Clean ML Models (Saves ~5 GB)
```bash
# Remove HuggingFace cache (models re-download when needed)
rm -rf ~/.cache/huggingface/hub/*

# Keep only quantized models
rm -rf models/checkpoints/*
```

#### 4. Archive Old Data (Saves ~10 GB)
```bash
# Export old data to compressed CSV
psql -c "COPY (SELECT * FROM raw_posts WHERE created_at < NOW() - INTERVAL '3 months') TO '/tmp/archive.csv' CSV"

# Compress
gzip /tmp/archive.csv

# Delete from database
psql -c "DELETE FROM raw_posts WHERE created_at < NOW() - INTERVAL '3 months'"
```

#### 5. Rotate Logs (Saves ~3 GB)
```bash
# Delete old logs
find /var/log -name "*.log" -mtime +7 -delete

# Compress current logs
find /var/log -name "*.log" -exec gzip {} \;
```

#### 6. Clean MLflow (Saves ~3 GB)
```python
import mlflow

# Delete experiments older than 30 days
client = mlflow.tracking.MlflowClient()
for exp in client.list_experiments():
    # Delete old runs
    runs = client.search_runs(exp.experiment_id)
    for run in runs:
        if run.info.end_time < (time.time() - 30*24*3600) * 1000:
            client.delete_run(run.info.run_id)
```

---

## 📊 Storage Growth Over Time

```
Week 1:   5 GB   (setup)
Week 2:   12 GB  (+7 GB data ingestion)
Week 4:   25 GB  (+13 GB ML models)
Week 8:   45 GB  (+20 GB full pipeline)
Week 12:  65 GB  (+20 GB experiments + logs)
Month 6:  120 GB (+55 GB historical data)
Year 1:   250 GB (+130 GB production usage)
```

**💡 Growth Rate**: ~5-10 GB per month with active usage.

---

## 🎯 Quick Checklist

### **Before Starting (Check Your System):**
```bash
# Windows
dir C:\ | findstr "bytes free"

# Linux/Mac
df -h /

# Check available space
# You need: 50 GB minimum, 100 GB recommended
```

### **During Development (Monitor Usage):**
```bash
# Check Docker disk usage
docker system df

# Check database size
psql -c "SELECT pg_size_pretty(pg_database_size('ev_pulse'));"

# Check Redis memory
redis-cli INFO memory

# Check total project size
du -sh /path/to/project
```

### **Cleanup Routine (Monthly):**
- [ ] Run `docker system prune -a` (saves 3-5 GB)
- [ ] Delete old logs (saves 2-3 GB)
- [ ] Archive data >3 months old (saves 10-15 GB)
- [ ] Clean MLflow old experiments (saves 2-3 GB)
- [ ] Remove unused models (saves 3-5 GB)

---

## 💡 Cost-Effective Storage Solutions

### **External Storage (Optional)**
If your laptop is tight on space:

1. **External SSD** ($50-100)
   - 500 GB SSD: Store models, data, backups
   - Mount as `/data` or `D:\`
   - USB 3.0 or better (for speed)

2. **Cloud Storage (Free Tiers)**
   - **Google Drive**: 15 GB free (for backups)
   - **GitHub**: Unlimited for code (use Git LFS for large files)
   - **Kaggle Datasets**: Upload/download datasets free
   - **HuggingFace Hub**: Store models free

3. **Network Storage (If Available)**
   - University NAS
   - Home NAS (Synology, QNAP)

---

## 🔍 Real-World Example (Student Laptop)

```
Dell XPS 15 (2024)
- Total SSD: 512 GB
- OS (Windows): 80 GB
- Other apps: 150 GB
- Available: 282 GB

Project Allocation:
✅ EV-Pulse Project: 60 GB
✅ Buffer: 20 GB
✅ Remaining: 202 GB

Status: ✅ PLENTY OF SPACE!
```

---

## ✅ Final Recommendation

### **For Students:**
**50-100 GB free space** is ideal for this project.

- **Minimum**: 50 GB (tight but doable)
- **Comfortable**: 100 GB (recommended)
- **Production**: 200+ GB (if keeping 6+ months data)

### **What You'll Actually Use:**
- **Week 1-4**: ~20 GB
- **Week 5-8**: ~40 GB
- **Week 9-12**: ~60 GB
- **After 6 months**: ~100 GB

**Most student laptops (256GB+ SSD) can handle this easily!**

---

## 📞 Quick Answer

**TL;DR**: You need **50-100 GB** of free disk space.

- **Minimum (Phase 1)**: 20 GB
- **Recommended (Full Project)**: 60 GB
- **With 6 months data**: 100 GB

**If you have a 256GB+ SSD with 100GB+ free, you're good to go!** ✅

---

**Last Updated**: February 3, 2026  
**Next Review**: After completing Week 4 (re-assess actual usage)
