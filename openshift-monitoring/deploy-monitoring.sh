#!/bin/bash

# OpenShift Monitoring Stack Deployment Script
# This script deploys Prometheus, Grafana, and your Spring Boot application on OpenShift

set -e

echo "🚀 Deploying Monitoring Stack to OpenShift..."
echo "=============================================="

# Check if oc command is available
if ! command -v oc &> /dev/null; then
    echo "❌ OpenShift CLI (oc) is not installed or not in PATH"
    echo "Please install the OpenShift CLI and try again"
    exit 1
fi

# Check if logged into OpenShift
if ! oc whoami &> /dev/null; then
    echo "❌ Not logged into OpenShift cluster"
    echo "Please run 'oc login' first"
    exit 1
fi

echo "✅ OpenShift CLI detected and logged in as: $(oc whoami)"
echo "Cluster: $(oc cluster-info | head -n1)"
echo ""

# Step 1: Create namespace and RBAC
echo "📋 Step 1: Creating namespace and RBAC..."
oc apply -f rbac.yaml
echo "✅ Namespace 'monitoring' and RBAC created"
echo ""

# Step 2: Deploy Prometheus
echo "📊 Step 2: Deploying Prometheus..."
oc apply -f prometheus-config.yaml
oc apply -f prometheus-deployment.yaml
echo "✅ Prometheus deployed"
echo ""

# Step 3: Deploy Grafana
echo "📈 Step 3: Deploying Grafana..."
oc apply -f grafana-datasources.yaml
oc apply -f grafana-deployment.yaml
echo "✅ Grafana deployed"
echo ""

# Step 4: Deploy your Spring Boot application
echo "☕ Step 4: Deploying Spring Boot application..."
oc apply -f myapp-deployment.yaml
echo "✅ Spring Boot application deployed"
echo ""

# Wait for deployments to be ready
echo "⏳ Waiting for deployments to be ready..."
oc wait --for=condition=available --timeout=300s deployment/prometheus -n monitoring
oc wait --for=condition=available --timeout=300s deployment/grafana -n monitoring
oc wait --for=condition=available --timeout=300s deployment/myapp -n default
echo "✅ All deployments are ready"
echo ""

# Get routes
echo "🌐 Getting application routes..."
echo ""
echo "📊 Prometheus URL:"
oc get route prometheus-route -n monitoring -o jsonpath='{.spec.host}' 2>/dev/null && echo "" || echo "Route not found"
echo ""
echo "📈 Grafana URL:"
GRAFANA_URL=$(oc get route grafana-route -n monitoring -o jsonpath='{.spec.host}' 2>/dev/null) && echo "http://$GRAFANA_URL" || echo "Route not found"
echo "   Default credentials: admin / admin123"
echo ""
echo "☕ Spring Boot Application URL:"
MYAPP_URL=$(oc get route myapp-route -n default -o jsonpath='{.spec.host}' 2>/dev/null) && echo "http://$MYAPP_URL" || echo "Route not found"
echo ""

echo "🎉 Deployment completed successfully!"
echo ""
echo "📋 Next steps:"
echo "1. Access Grafana and log in with admin/admin123"
echo "2. Prometheus datasource should be automatically configured"
echo "3. Create dashboards to monitor your Spring Boot application"
echo "4. Test your application endpoints:"
echo "   - /mapping1, /mapping2, /mapping3, /mapping4"
echo "   - /actuator/health (health check)"
echo "   - /actuator/prometheus (metrics)"
echo ""
echo "🔧 Useful commands:"
echo "- Check pod status: oc get pods -n monitoring && oc get pods -n default"
echo "- View logs: oc logs deployment/prometheus -n monitoring"
echo "- Port forward Grafana: oc port-forward service/grafana-service 3000:3000 -n monitoring"