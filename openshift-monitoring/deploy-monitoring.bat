@echo off
REM OpenShift Monitoring Stack Deployment Script (Windows)
REM This script deploys Prometheus, Grafana, and your Spring Boot application on OpenShift

setlocal enabledelayedexpansion

echo 🚀 Deploying Monitoring Stack to OpenShift...
echo ==============================================

REM Check if oc command is available
where oc >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ OpenShift CLI (oc) is not installed or not in PATH
    echo Please install the OpenShift CLI and try again
    pause
    exit /b 1
)

REM Check if logged into OpenShift
oc whoami >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ Not logged into OpenShift cluster
    echo Please run 'oc login' first
    pause
    exit /b 1
)

for /f "tokens=*" %%i in ('oc whoami') do set USERNAME=%%i
echo ✅ OpenShift CLI detected and logged in as: %USERNAME%
echo.

REM Step 1: Create namespace and RBAC
echo 📋 Step 1: Creating namespace and RBAC...
oc apply -f rbac.yaml
if %errorlevel% neq 0 (
    echo ❌ Failed to create namespace and RBAC
    pause
    exit /b 1
)
echo ✅ Namespace 'monitoring' and RBAC created
echo.

REM Step 2: Deploy Prometheus
echo 📊 Step 2: Deploying Prometheus...
oc apply -f prometheus-config.yaml
oc apply -f prometheus-deployment.yaml
if %errorlevel% neq 0 (
    echo ❌ Failed to deploy Prometheus
    pause
    exit /b 1
)
echo ✅ Prometheus deployed
echo.

REM Step 3: Deploy Grafana
echo 📈 Step 3: Deploying Grafana...
oc apply -f grafana-datasources.yaml
oc apply -f grafana-deployment.yaml
if %errorlevel% neq 0 (
    echo ❌ Failed to deploy Grafana
    pause
    exit /b 1
)
echo ✅ Grafana deployed
echo.

REM Step 4: Deploy your Spring Boot application
echo ☕ Step 4: Deploying Spring Boot application...
oc apply -f myapp-deployment.yaml
if %errorlevel% neq 0 (
    echo ❌ Failed to deploy Spring Boot application
    pause
    exit /b 1
)
echo ✅ Spring Boot application deployed
echo.

REM Wait for deployments to be ready
echo ⏳ Waiting for deployments to be ready...
oc wait --for=condition=available --timeout=300s deployment/prometheus -n monitoring
oc wait --for=condition=available --timeout=300s deployment/grafana -n monitoring
oc wait --for=condition=available --timeout=300s deployment/myapp -n default
echo ✅ All deployments are ready
echo.

REM Get routes
echo 🌐 Getting application routes...
echo.
echo 📊 Prometheus URL:
for /f "tokens=*" %%i in ('oc get route prometheus-route -n monitoring -o jsonpath="{.spec.host}" 2^>nul') do echo http://%%i
echo.
echo 📈 Grafana URL:
for /f "tokens=*" %%i in ('oc get route grafana-route -n monitoring -o jsonpath="{.spec.host}" 2^>nul') do echo http://%%i
echo    Default credentials: admin / admin123
echo.
echo ☕ Spring Boot Application URL:
for /f "tokens=*" %%i in ('oc get route myapp-route -n default -o jsonpath="{.spec.host}" 2^>nul') do echo http://%%i
echo.

echo 🎉 Deployment completed successfully!
echo.
echo 📋 Next steps:
echo 1. Access Grafana and log in with admin/admin123
echo 2. Prometheus datasource should be automatically configured
echo 3. Create dashboards to monitor your Spring Boot application
echo 4. Test your application endpoints:
echo    - /mapping1, /mapping2, /mapping3, /mapping4
echo    - /actuator/health (health check)
echo    - /actuator/prometheus (metrics)
echo.
echo 🔧 Useful commands:
echo - Check pod status: oc get pods -n monitoring ^&^& oc get pods -n default
echo - View logs: oc logs deployment/prometheus -n monitoring
echo - Port forward Grafana: oc port-forward service/grafana-service 3000:3000 -n monitoring

pause