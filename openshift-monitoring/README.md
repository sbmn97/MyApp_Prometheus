# OpenShift Monitoring Stack Deployment

This directory contains all the necessary files to deploy a complete monitoring stack on OpenShift with Prometheus and Grafana to monitor your Spring Boot application.

## 📁 Files Structure

```
openshift-monitoring/
├── rbac.yaml                      # Namespace and RBAC configuration
├── prometheus-config.yaml         # Prometheus configuration
├── prometheus-deployment.yaml     # Prometheus deployment
├── grafana-datasources.yaml       # Grafana datasources configuration
├── grafana-deployment.yaml        # Grafana deployment
├── myapp-deployment.yaml          # Your Spring Boot app deployment
├── deploy-monitoring.sh           # Linux/Mac deployment script
├── deploy-monitoring.bat          # Windows deployment script
├── spring-boot-dashboard.json     # Grafana dashboard for Spring Boot
└── README.md                      # This file
```

## 🚀 Quick Start

### Prerequisites

1. **OpenShift CLI (oc)** installed and configured
2. **Docker** installed (for building the updated image)
3. **Access to OpenShift cluster** with cluster-admin privileges
4. **Updated Spring Boot application** with Prometheus metrics

### Step 1: Update Your Spring Boot Application

Your `pom.xml` has been updated with the necessary dependencies:
- `spring-boot-starter-actuator`
- `micrometer-registry-prometheus`

Your `application.properties` has been configured to expose metrics at `/actuator/prometheus`.

### Step 2: Build and Push Updated Docker Image

```bash
# Navigate to your project directory
cd /path/to/your/project

# Build the updated application
mvn clean package

# Build and push the new Docker image with Prometheus support
docker build -t sbmn97/myapp_v3:latest .
docker push sbmn97/myapp_v3:latest
```

### Step 3: Deploy to OpenShift

#### Option A: Using the Deployment Script (Recommended)

**Linux/Mac:**
```bash
cd openshift-monitoring
chmod +x deploy-monitoring.sh
./deploy-monitoring.sh
```

**Windows:**
```cmd
cd openshift-monitoring
deploy-monitoring.bat
```

#### Option B: Manual Deployment

```bash
# 1. Create namespace and RBAC
oc apply -f rbac.yaml

# 2. Deploy Prometheus
oc apply -f prometheus-config.yaml
oc apply -f prometheus-deployment.yaml

# 3. Deploy Grafana
oc apply -f grafana-datasources.yaml
oc apply -f grafana-deployment.yaml

# 4. Deploy your Spring Boot application
oc apply -f myapp-deployment.yaml

# 5. Wait for deployments to be ready
oc wait --for=condition=available --timeout=300s deployment/prometheus -n monitoring
oc wait --for=condition=available --timeout=300s deployment/grafana -n monitoring
oc wait --for=condition=available --timeout=300s deployment/myapp -n default
```

## 🔗 Accessing the Applications

After deployment, get the routes:

```bash
# Get Prometheus URL
oc get route prometheus-route -n monitoring

# Get Grafana URL
oc get route grafana-route -n monitoring

# Get your Spring Boot app URL
oc get route myapp-route -n default
```

### Default Credentials

- **Grafana**: `admin` / `admin123`

## 📊 Monitoring Your Application

### 1. Verify Metrics Endpoint

Check that your Spring Boot application is exposing metrics:
```bash
curl http://your-app-url/actuator/prometheus
```

### 2. Import Grafana Dashboard

1. Log into Grafana with the default credentials
2. Go to **Dashboards** → **Import**
3. Copy the content of `spring-boot-dashboard.json` or upload the file
4. Configure the dashboard to use the Prometheus datasource

### 3. Key Metrics to Monitor

- **Application Health**: `up{job="spring-boot-app"}`
- **HTTP Request Rate**: `rate(http_server_requests_seconds_count[5m])`
- **Response Time**: `http_server_requests_seconds`
- **JVM Memory**: `jvm_memory_used_bytes`
- **CPU Usage**: `system_cpu_usage`, `process_cpu_usage`

## 🛠️ Troubleshooting

### Check Pod Status
```bash
oc get pods -n monitoring
oc get pods -n default
```

### View Logs
```bash
# Prometheus logs
oc logs deployment/prometheus -n monitoring

# Grafana logs
oc logs deployment/grafana -n monitoring

# Your app logs
oc logs deployment/myapp -n default
```

### Port Forward for Local Access
```bash
# Access Grafana locally
oc port-forward service/grafana-service 3000:3000 -n monitoring

# Access Prometheus locally
oc port-forward service/prometheus-service 9090:9090 -n monitoring

# Access your app locally
oc port-forward service/myapp-service 8080:8080 -n default
```

### Verify Prometheus Targets

1. Access Prometheus UI
2. Go to **Status** → **Targets**
3. Verify that `spring-boot-app` target is UP and being scraped

## 🔧 Configuration Details

### Prometheus Configuration
- Scrapes metrics from your Spring Boot app every 5 seconds
- Configured to scrape `/actuator/prometheus` endpoint
- Includes service discovery for OpenShift

### Grafana Configuration
- Pre-configured with Prometheus as datasource
- Includes ready-to-use dashboard for Spring Boot monitoring
- Default admin credentials (change after first login)

### Spring Boot Configuration
- Actuator endpoints exposed: health, info, prometheus
- Metrics exported in Prometheus format
- Health checks configured for OpenShift

## 📈 Custom Dashboards

You can create custom dashboards in Grafana using these PromQL queries:

```promql
# Request rate by endpoint
rate(http_server_requests_seconds_count{job="spring-boot-app"}[5m])

# 95th percentile response time
histogram_quantile(0.95, rate(http_server_requests_seconds_bucket{job="spring-boot-app"}[5m]))

# Error rate
rate(http_server_requests_seconds_count{job="spring-boot-app",status=~"4.."}[5m])

# JVM heap usage
jvm_memory_used_bytes{job="spring-boot-app",area="heap"} / jvm_memory_max_bytes{job="spring-boot-app",area="heap"}
```

## 🚨 Alerts (Optional)

You can set up alerts in Prometheus by creating alerting rules. Example alert for high response time:

```yaml
groups:
  - name: spring-boot-alerts
    rules:
      - alert: HighResponseTime
        expr: histogram_quantile(0.95, rate(http_server_requests_seconds_bucket[5m])) > 1
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: High response time detected
```

## 📞 Support

If you encounter issues:
1. Check the troubleshooting section
2. Review the logs using the commands provided
3. Verify that all prerequisites are met
4. Ensure your OpenShift user has the necessary permissions

## 🎉 Success!

Once everything is deployed and working, you'll have:
- ✅ Prometheus collecting metrics from your Spring Boot application
- ✅ Grafana displaying beautiful dashboards
- ✅ Real-time monitoring of your application performance
- ✅ Health checks and observability