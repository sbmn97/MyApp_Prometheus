@echo off
REM OpenShift Deployment Script for MyApp v3 with Monitoring (Windows)
REM Usage: deploy-to-openshift.bat

echo 🚀 Deploying MyApp v3 to OpenShift with Monitoring Stack...

REM Check if oc is installed
oc version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Error: OpenShift CLI ^(oc^) is not installed or not in PATH
    echo Please install from: https://mirror.openshift.com/pub/openshift-v4/clients/oc/latest/
    exit /b 1
)

REM Check if logged in to OpenShift
oc whoami >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Error: Not logged in to OpenShift cluster
    echo Please run: oc login ^<your-cluster-url^>
    exit /b 1
)

echo ✅ OpenShift CLI is ready

REM Navigate to monitoring directory
if not exist "openshift-monitoring" (
    echo ❌ Error: openshift-monitoring directory not found
    echo Please run this script from the project root directory
    exit /b 1
)

cd openshift-monitoring
echo 📁 Deploying from: %CD%

REM Deploy RBAC
echo 🔐 Deploying RBAC configuration...
oc apply -f rbac.yaml
echo ✅ RBAC deployed

REM Deploy Prometheus Configuration
echo ⚙️ Deploying Prometheus configuration...
oc apply -f prometheus-config.yaml
echo ✅ Prometheus config deployed

REM Deploy Prometheus
echo 📊 Deploying Prometheus server...
oc apply -f prometheus-deployment.yaml
echo ✅ Prometheus deployed

REM Deploy Grafana DataSources
echo 🔗 Deploying Grafana datasources...
oc apply -f grafana-datasources.yaml
echo ✅ Grafana datasources deployed

REM Deploy Grafana
echo 📈 Deploying Grafana dashboard...
oc apply -f grafana-deployment.yaml
echo ✅ Grafana deployed

REM Deploy Application
echo 🎯 Deploying MyApp application...
oc apply -f myapp-deployment.yaml
echo ✅ MyApp deployed

echo.
echo 🎉 Deployment complete! Checking status...
echo.

REM Wait a moment for pods to start
timeout /t 5 /nobreak >nul

REM Show deployment status
echo 📋 Deployment Status:
oc get deployments
echo.

echo 🏃 Pod Status:
oc get pods
echo.

echo 🌐 Services:
oc get services
echo.

echo 🔗 Routes:
oc get routes
echo.

echo 📊 Access Monitoring:
echo    Prometheus: oc port-forward service/prometheus-service 9090:9090
echo             → http://localhost:9090
echo    Grafana:    oc port-forward service/grafana-service 3000:3000
echo             → http://localhost:3000 ^(admin/admin^)
echo.

echo ✅ Deployment successful! 🎉
echo.
echo 🚀 Your Spring Boot app with Prometheus metrics is now live on OpenShift!

REM Get route URL for testing
for /f "tokens=*" %%i in ('oc get route myapp-route -o jsonpath^="{.spec.host}" 2^>nul') do set ROUTE_URL=%%i

if defined ROUTE_URL (
    echo.
    echo 🎯 Your application is available at:
    echo    http://%ROUTE_URL%
    echo.
    echo 🧪 Test endpoints:
    echo    curl http://%ROUTE_URL%/mapping1
    echo    curl http://%ROUTE_URL%/mapping2
    echo    curl http://%ROUTE_URL%/mapping3
    echo    curl http://%ROUTE_URL%/mapping4
    echo    curl http://%ROUTE_URL%/actuator/health
    echo    curl http://%ROUTE_URL%/actuator/prometheus
)

echo.
pause