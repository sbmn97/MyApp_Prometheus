# OpenShift Deployment Guide for MyApp v3

## Step 1: Install OpenShift CLI (oc)

### For Windows:
1. Download the latest `oc` client from: https://mirror.openshift.com/pub/openshift-v4/clients/oc/latest/
2. Extract the executable and add it to your PATH
3. Or use chocolatey: `choco install openshift-cli`

### Alternative - Use Web Console
You can also deploy using the OpenShift Web Console if you don't want to install CLI.

## Step 2: Connect to Your OpenShift Cluster

```bash
# Login to your OpenShift cluster (replace with your cluster URL)
oc login https://your-openshift-cluster-url

# Create a new project (optional)
oc new-project myapp-monitoring

# Or use existing project
oc project default
```

## Step 3: Deploy the Complete Stack

### Option A: Deploy Everything at Once

Navigate to the monitoring directory and apply all configurations:

```bash
cd openshift-monitoring

# Deploy in this order:
oc apply -f rbac.yaml
oc apply -f prometheus-config.yaml
oc apply -f prometheus-deployment.yaml
oc apply -f grafana-datasources.yaml
oc apply -f grafana-deployment.yaml
oc apply -f myapp-deployment.yaml
```

### Option B: Deploy Step by Step

#### 1. Deploy RBAC (Role-Based Access Control)
```bash
oc apply -f rbac.yaml
```
This creates the necessary permissions for Prometheus to scrape metrics.

#### 2. Deploy Prometheus
```bash
oc apply -f prometheus-config.yaml
oc apply -f prometheus-deployment.yaml
```
This sets up Prometheus server with configuration to scrape your app.

#### 3. Deploy Grafana
```bash
oc apply -f grafana-datasources.yaml
oc apply -f grafana-deployment.yaml
```
This creates Grafana with Prometheus as data source.

#### 4. Deploy Your Application
```bash
oc apply -f myapp-deployment.yaml
```
This deploys your Spring Boot app with Prometheus annotations.

## Step 4: Verify Deployment

```bash
# Check all pods are running
oc get pods

# Check services
oc get services

# Check routes
oc get routes

# Check deployment status
oc get deployments
```

Expected output should show all pods in "Running" status:
```
NAME                           READY   STATUS    RESTARTS   AGE
grafana-xxx                   1/1     Running   0          2m
myapp-xxx                     1/1     Running   0          1m
prometheus-xxx                1/1     Running   0          3m
```

## Step 5: Access Your Applications

### Access Your Spring Boot App
```bash
# Get the route URL
oc get route myapp-route

# Test the endpoints
curl http://<route-url>/mapping1
curl http://<route-url>/mapping2
curl http://<route-url>/mapping3
curl http://<route-url>/mapping4
curl http://<route-url>/actuator/health
```

### Access Prometheus
```bash
# Port forward to access Prometheus UI
oc port-forward service/prometheus-service 9090:9090

# Open browser to: http://localhost:9090
# Check targets at: http://localhost:9090/targets
```

### Access Grafana
```bash
# Port forward to access Grafana
oc port-forward service/grafana-service 3000:3000

# Open browser to: http://localhost:3000
# Default credentials: admin/admin (change on first login)
```

## Step 6: Configure Grafana Dashboards

1. Login to Grafana (admin/admin)
2. Change the default password
3. Verify Prometheus data source is connected
4. Import or create dashboards for:
   - JVM metrics
   - HTTP request metrics
   - System metrics

## Alternative: Using OpenShift Web Console

If you prefer using the web console:

1. **Login to OpenShift Web Console**
2. **Create/Select Project**
3. **Import YAML**:
   - Go to "+" (Add) → "Import YAML"
   - Copy and paste each YAML file content
   - Click "Create"

4. **Deploy from Docker Hub**:
   - Go to "+" (Add) → "Container Image"
   - Enter: `sbmn97/myapp_v3:prometheus`
   - Set name: `myapp`
   - Expose port: `8080`
   - Add labels: `app=myapp`

## Monitoring Setup Verification

### Check Prometheus Targets
1. Access Prometheus UI
2. Go to Status → Targets
3. Verify your app endpoint is being scraped
4. Should see: `http://myapp-service:8080/actuator/prometheus`

### Test Grafana Connection
1. Access Grafana
2. Go to Connections → Data Sources
3. Verify Prometheus connection is green
4. Test with simple query: `up`

## Troubleshooting

### Common Issues:

1. **Pods not starting**:
   ```bash
   oc describe pod <pod-name>
   oc logs <pod-name>
   ```

2. **Image pull issues**:
   - Verify Docker Hub image exists: `sbmn97/myapp_v3:prometheus`
   - Check image pull secrets if using private registry

3. **Service connectivity**:
   ```bash
   oc get endpoints
   oc describe service <service-name>
   ```

4. **Route not accessible**:
   ```bash
   oc describe route myapp-route
   ```

## Scaling and Management

```bash
# Scale your application
oc scale deployment myapp --replicas=3

# Update application (new image)
oc set image deployment/myapp myapp=sbmn97/myapp_v3:new-version

# Check rollout status
oc rollout status deployment/myapp
```

## Clean Up (if needed)

```bash
# Delete all resources
oc delete -f myapp-deployment.yaml
oc delete -f grafana-deployment.yaml
oc delete -f grafana-datasources.yaml
oc delete -f prometheus-deployment.yaml
oc delete -f prometheus-config.yaml
oc delete -f rbac.yaml
```

---

## Quick Start Summary

For fastest deployment:

1. Install OpenShift CLI
2. Login: `oc login <cluster-url>`
3. Navigate: `cd openshift-monitoring`
4. Deploy: `oc apply -f .`
5. Verify: `oc get pods`
6. Access: `oc get routes`

Your application will be available at the route URL with full Prometheus monitoring enabled!