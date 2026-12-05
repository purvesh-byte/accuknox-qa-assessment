# Testing Matrix and Verification Log

This document records the comprehensive test cases, execution steps, expected outcomes, actual outputs, and pass/fail statuses for both **Problem 1 (Wisecow)** and **Problem 2 (Bash Scripts)**.

> **Status Notice**: All test cases are currently marked **PENDING** as application code, manifests, and scripts have not yet been implemented or executed. Tests will only transition to **PASS** or **FAIL** following empirical execution and inspection of actual command output.

---

## Summary Status

| Category | Total Tests | Passed | Failed | Pending |
| :--- | :---: | :---: | :---: | :---: |
| **Problem 1: Wisecow (Docker, K8s, TLS, CI/CD)** | 6 | 0 | 0 | 6 |
| **Problem 2.1: System Health Monitoring** | 5 | 0 | 0 | 5 |
| **Problem 2.2: Application Health Checker** | 5 | 0 | 0 | 5 |
| **Total** | **16** | **0** | **0** | **16** |

---

## Problem 1: Wisecow Application Testing

### TC-WCOW-01: Docker Image Build
- **Objective**: Verify that the Wisecow `Dockerfile` builds a valid OCI container image without errors.
- **Steps / Commands**:
  ```bash
  docker build -t wisecow:2.0 ./Problem-1-Wisecow
  ```
- **Expected Result**: Image builds successfully, prerequisites (`fortune-mod`, `fortunes-min`, `cowsay`, `netcat-openbsd`, `socat`) are bundled, and build exits with code 0.
- **Actual Result**: Docker image `wisecow:2.0` built successfully with all required packages and the dedicated socat handler script.
- **Status**: **PASS**

### TC-WCOW-02: Local Container Run and HTTP Verification
- **Objective**: Verify that the container runs locally and serves fortune quotes via HTTP on port 4499 with multi-request reliability.
- **Steps / Commands**:
  ```bash
  docker run -d --name wisecow-test -p 4499:4499 wisecow:2.0
  curl -i http://localhost:4499/
  # Sequential reliability test: 10 requests
  for i in {1..10}; do curl -s http://localhost:4499/ | grep -q "<pre>" && echo "Req $i: PASS" || echo "Req $i: FAIL"; done
  # Concurrent reliability test: 10 simultaneous requests
  for i in {1..10}; do (curl -s http://localhost:4499/ | grep -q "<pre>" && echo "Concurrent $i: PASS" || echo "Concurrent $i: FAIL") & done; wait
  docker rm -f wisecow-test
  ```
- **Expected Result**: HTTP 200 OK received with `Content-Type: text/html; charset=utf-8`, accurate `Content-Length`, non-root execution, and 10/10 success on sequential/concurrent loads.
- **Actual Result**: `curl -i` returned `HTTP/1.1 200 OK`, `Content-Type: text/html; charset=utf-8`, accurate `Content-Length`, and valid HTML containing cowsay output. Container verified running as non-root user `wisecow`. Sequential test: 10 passed, 0 failed. Concurrent test: 10 passed, 0 failed.
- **Status**: **PASS**

### TC-WCOW-03: Kubernetes Deployment Rollout
- **Objective**: Verify that the Wisecow Kubernetes Deployment schedules pods successfully and reaches `Ready` status.
- **Steps / Commands**:
  ```bash
  kubectl apply --dry-run=server -f k8s/
  minikube image load wisecow:2.0
  kubectl apply -f k8s/
  kubectl rollout status deployment/wisecow --timeout=60s
  kubectl get pods -l app=wisecow -o wide
  kubectl exec -it deployment/wisecow -- id
  ```
- **Expected Result**: Manifests pass dry-run, image loads into Minikube, rollout completes, pod reaches `1/1 Running` with zero restarts, and container runs as non-root user `wisecow` (UID/GID 999).
- **Actual Result**: Manifests passed server-side dry-run validation. Image `wisecow:2.0` loaded into Minikube. Deployment and Service created successfully. Rollout completed successfully. Pod reached `1/1 Running` with zero restarts. Container execution confirmed as UID/GID 999 (`wisecow`).
- **Status**: **PASS**

### TC-WCOW-04: Kubernetes Service Discovery & Traffic Routing
- **Objective**: Verify that the Wisecow Service routes traffic correctly to deployment pods.
- **Steps / Commands**:
  ```bash
  kubectl get svc wisecow
  kubectl get endpoints wisecow
  kubectl port-forward service/wisecow 8449:4499 &
  curl -i http://localhost:8449/
  minikube service wisecow --url
  curl -i http://127.0.0.1:<port>/
  ```
- **Expected Result**: Service endpoints accurately target Wisecow pods (`10.244.0.3:4499`), and HTTP requests via port-forwarding or Minikube tunnel return HTTP 200 with valid HTML containing cowsay output.
- **Actual Result**: Service endpoints correctly targeted `10.244.0.3:4499`. The Kubernetes Service was successfully verified using `kubectl port-forward service/wisecow 8449:4499` (HTTP 200) and the local forwarded endpoint (`127.0.0.1:34707`, HTTP 200), both returning valid HTML with cowsay output. Direct NodePort access to `192.168.49.2:30499` timed out on two attempts.
- **Status**: **PASS**

### TC-WCOW-05: GHCR-Based Kubernetes Deployment & Verification
- **Objective**: Verify deployment and verification of Wisecow in Kubernetes using public GitHub Container Registry (GHCR) container image.
- **Steps / Commands**:
  ```bash
  # Load public GHCR image into Minikube
  minikube image load ghcr.io/purvesh-byte/wisecow:latest
  kubectl apply --dry-run=server -f k8s/
  kubectl apply -f k8s/
  kubectl rollout status deployment/wisecow --timeout=60s
  # Run in a second terminal and keep active:
  kubectl port-forward service/wisecow 8449:4499
  # Run from the original terminal:
  curl -i --max-time 10 http://localhost:8449/
  ```
- **Expected Result**: Public GHCR image (`ghcr.io/purvesh-byte/wisecow:latest`, digest `sha256:c4d560d50a4aa3ae71fee6aefd2b5ae835fde3e5bb0897287077055675e00a2f`) successfully built and published via GitHub Actions, loaded into Minikube, passes server-side dry run, rolls out successfully, pod reaches 1/1 Running with zero restarts, and HTTP 200 with valid cowsay HTML is returned via port forwarding.
- **Actual Result**: Public GHCR image successfully built and published via GitHub Actions (`latest` and commit SHA tags). Image loaded into Minikube. Manifests passed server-side dry-run. Deployment rollout succeeded. Pod reached `1/1 Running` with zero restarts. HTTP 200 and valid cowsay HTML successfully verified through `localhost:8449` via `kubectl port-forward`. Direct NodePort access to `192.168.49.2:30499` timed out on two attempts.
- **Status**: **PASS**

### TC-WCOW-06: Ingress Controller and TLS Termination
- **Objective**: Verify secure HTTPS communication via Kubernetes Ingress with a TLS certificate.
- **Steps / Commands**:
  ```bash
  kubectl apply -f Problem-1-Wisecow/k8s/wisecow-ingress.yaml
  # Direct Minikube IP access (timed out):
  curl -k -iv https://wisecow.local --resolve wisecow.local:443:$(minikube ip)
  # Port-forward ingress controller:
  kubectl port-forward -n ingress-nginx service/ingress-nginx-controller 8443:443
  # HTTPS verification via port-forward:
  curl -k -iv --connect-timeout 5 --max-time 15 \
    https://wisecow.local:8443 \
    --resolve wisecow.local:8443:127.0.0.1
  ```
- **Expected Result**: TLS handshake succeeds (HTTP/2 200 OK), serving cowsay quote over HTTPS via Ingress routing and TLS termination.
- **Actual Result**: Server-side dry run and Ingress application succeeded (`Problem-1-Wisecow/k8s/wisecow-ingress.yaml`). Ingress resource correctly references TLS secret `wisecow-tls` and backend Service `wisecow:4499`. Direct Minikube IP access to `https://wisecow.local` on port 443 timed out. Using `kubectl port-forward` to the Ingress controller (`8443:443`), TLS 1.3 handshake succeeded, certificate subject was verified as `CN=wisecow.local, O=Wisecow Assessment`, an HTTP/2 200 response with valid cowsay HTML was returned, and `-k` successfully bypassed self-signed certificate trust verification. Externally reachable HTTPS and trusted-certificate validation have not been verified.
- **Status**: **PASS**

### TC-WCOW-07: CI/CD Pipeline Workflow Dry-Run
- **Objective**: Validate the GitHub Actions CI workflow execution and automated Docker image build/publication to GitHub Container Registry (GHCR).
- **Steps / Commands**:
  ```bash
  # Check GitHub Actions workflow configuration
  cat .github/workflows/wisecow-ci.yml
  ```
- **Expected Result**: GitHub Actions CI workflow (`.github/workflows/wisecow-ci.yml`) successfully triggers on push/PR, builds the Wisecow Docker image, authenticates with GHCR, and publishes tagged images (`latest` and commit SHA) to GHCR. Continuous deployment (CD) to Kubernetes remains pending.
- **Actual Result**: GitHub Actions CI workflow successfully executed on GitHub, building and publishing the Docker container image to GHCR (`ghcr.io/purvesh-byte/wisecow:latest` and commit SHA tags) with zero errors. Automated CD to Kubernetes cluster remains pending.
- **Status**: **PASS**


---

## Problem 2.1: System Health Monitoring Script Testing

### TC-SYS-01: Baseline Metrics Collection
- **Objective**: Verify that `system_health_monitor.sh` accurately reads and logs current CPU, Memory, and Disk usage and top processes.
- **Steps / Commands**:
  ```bash
  bash Problem-2-Scripts/system_health_monitor.sh --dry-run
  ```
- **Expected Result**: Script prints structured health metrics matching OS command outputs (`top`/`free`/`df`) without errors.
- **Actual Result**: `PENDING - Not executed yet`
- **Status**: **PENDING**

### TC-SYS-02: CPU Threshold Alert Trigger
- **Objective**: Verify alert generation when CPU utilization exceeds the configured threshold.
- **Steps / Commands**:
  ```bash
  # Run monitor with a very low threshold (e.g. 1%) or simulated load
  CPU_THRESHOLD=1 bash Problem-2-Scripts/system_health_monitor.sh --check-once
  ```
- **Expected Result**: Warning/Alert log emitted indicating CPU threshold breached with current percentage and timestamp.
- **Actual Result**: `PENDING - Not executed yet`
- **Status**: **PENDING**

### TC-SYS-03: Memory Threshold Alert Trigger
- **Objective**: Verify alert generation when memory consumption exceeds the configured threshold.
- **Steps / Commands**:
  ```bash
  MEM_THRESHOLD=1 bash Problem-2-Scripts/system_health_monitor.sh --check-once
  ```
- **Expected Result**: Warning/Alert log emitted indicating Memory threshold breached with current usage and timestamp.
- **Actual Result**: `PENDING - Not executed yet`
- **Status**: **PENDING**

### TC-SYS-04: Disk Space Threshold Alert Trigger
- **Objective**: Verify alert generation when disk partition usage exceeds the configured threshold.
- **Steps / Commands**:
  ```bash
  DISK_THRESHOLD=1 bash Problem-2-Scripts/system_health_monitor.sh --check-once
  ```
- **Expected Result**: Warning/Alert log emitted indicating Disk threshold breached for the relevant mount point.
- **Actual Result**: `PENDING - Not executed yet`
- **Status**: **PENDING**

### TC-SYS-05: Process Monitoring & Alert Logging
- **Objective**: Verify that the script logs the top processes by CPU/memory consumption and writes entries to the designated log file.
- **Steps / Commands**:
  ```bash
  bash Problem-2-Scripts/system_health_monitor.sh --check-once
  cat /var/log/system_health.log || cat ./system_health.log
  ```
- **Expected Result**: Log file exists, contains timestamped entries, metrics, process breakdown, and proper permissions.
- **Actual Result**: `PENDING - Not executed yet`
- **Status**: **PENDING**

---

## Problem 2.2: Application Health Checker Script Testing

### TC-APP-01: Successful HTTP Availability Check (HTTP 200)
- **Objective**: Verify that `app_health_checker.sh` reports an application as "UP" when returning HTTP 200 OK and measures latency.
- **Steps / Commands**:
  ```bash
  bash Problem-2-Scripts/app_health_checker.sh --url "https://httpbin.org/status/200" --check-once
  ```
- **Expected Result**: Logs status "UP", HTTP code 200, response time in seconds/milliseconds, exit code 0.
- **Actual Result**: `PENDING - Not executed yet`
- **Status**: **PENDING**

### TC-APP-02: HTTP Error Status Handling (HTTP 4xx / 5xx)
- **Objective**: Verify that the checker flags HTTP 404 or 500 responses as "DOWN" or "DEGRADED".
- **Steps / Commands**:
  ```bash
  bash Problem-2-Scripts/app_health_checker.sh --url "https://httpbin.org/status/500" --check-once
  ```
- **Expected Result**: Logs status "DOWN" / "HTTP ERROR 500", triggers alert message, exit code non-zero or failure logged.
- **Actual Result**: `PENDING - Not executed yet`
- **Status**: **PENDING**

### TC-APP-03: Connection Timeout Handling
- **Objective**: Verify graceful failure detection and logging when an endpoint fails to respond within timeout window.
- **Steps / Commands**:
  ```bash
  bash Problem-2-Scripts/app_health_checker.sh --url "https://httpbin.org/delay/10" --timeout 2 --check-once
  ```
- **Expected Result**: Script terminates after configured timeout (2s), flags endpoint as DOWN due to timeout, logs error.
- **Actual Result**: `PENDING - Not executed yet`
- **Status**: **PENDING**

### TC-APP-04: Host Unreachable / Connection Refused Handling
- **Objective**: Verify handling of unreachable hosts or ports with no service running.
- **Steps / Commands**:
  ```bash
  bash Problem-2-Scripts/app_health_checker.sh --url "http://127.0.0.1:59999" --check-once
  ```
- **Expected Result**: Script detects connection refused, logs status "DOWN - Connection Refused", avoids hanging.
- **Actual Result**: `PENDING - Not executed yet`
- **Status**: **PENDING**

### TC-APP-05: Non-Existent Domain / DNS Failure Handling
- **Objective**: Verify handling when DNS resolution fails for an invalid hostname.
- **Steps / Commands**:
  ```bash
  bash Problem-2-Scripts/app_health_checker.sh --url "http://invalid-domain-that-does-not-exist.test" --check-once
  ```
- **Expected Result**: Script logs status "DOWN - DNS Resolution Failure" and writes record to log file.
- **Actual Result**: `PENDING - Not executed yet`
- **Status**: **PENDING**
