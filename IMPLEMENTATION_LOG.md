# Implementation Log

This log provides a chronological audit trail of all actions, environment checks, commands executed, configuration decisions, test results, and pending tasks for the **AccuKnox QA Trainee Practical Assessment**.

---

## 1. Prerequisites and Environment Verification

The local environment was inspected on **December 5, 2026** to ensure all required tooling is installed and operational before project work commences.

### 1.1 Tooling & Cluster Verification
| Tool / Component | Expected Requirement | Verified Output / Version | Status |
| :--- | :--- | :--- | :--- |
| **Operating System** | Linux (Ubuntu / WSL2) | `Ubuntu 26.04.1 LTS` (Kernel: Linux WSL2) | **Verified** |
| **Docker Engine** | Docker daemon running | `Docker version 29.9.3, build 5457199` | **Verified** |
| **kubectl** | Kubernetes CLI client | `Client Version: v1.37.3`, `Kustomize Version: v5.8.1` | **Verified** |
| **Minikube** | Local Kubernetes orchestrator | `minikube version: v1.39.0` | **Verified** |
| **Minikube Cluster Node** | Single-node K8s control-plane | Node `minikube` `Ready`, Kubernetes `v1.37.0` | **Verified** |
| **Minikube Host Status** | Host, kubelet, apiserver running | Host: Running, Kubelet: Running, Apiserver: Running | **Verified** |
| **Cluster Pods** | Core system pods in Running state | All `kube-system` pods (`coredns`, `etcd`, `kindnet`, `kube-apiserver`, `kube-controller-manager`, `kube-proxy`, `kube-scheduler`, `storage-provisioner`) `1/1 Running` | **Verified** |

### 1.2 Actual Verification Commands & Outputs

#### Command: Docker Version
```bash
docker --version
```
**Output:**
```
Docker version 29.9.3, build 5457199
```
*Explanation:* Confirms the Docker daemon and CLI client are installed and capable of building and running OCI container images.

#### Command: kubectl Client Version
```bash
kubectl version --client
```
**Output:**
```
Client Version: v1.37.3
Kustomize Version: v5.8.1
```
*Explanation:* Confirms `kubectl` CLI is available for orchestrating deployments and interacting with the Kubernetes API server.

#### Command: Minikube Status
```bash
minikube status
```
**Output:**
```
minikube
type: Control Plane
host: Running
kubelet: Running
apiserver: Running
kubeconfig: Configured
```
*Explanation:* Validates that the local Kubernetes cluster is running under the Docker driver and `kubeconfig` is properly targeted.

#### Command: Kubernetes Nodes Check
```bash
kubectl get nodes
```
**Output:**
```
NAME       STATUS   ROLES           AGE     VERSION
minikube   Ready    control-plane   3m47s   v1.37.0
```
*Explanation:* Validates that the control plane node is in `Ready` status and prepared to accept scheduled workloads.

#### Command: Kubernetes System Pods Check
```bash
kubectl get pods -A
```
**Output:**
```
NAMESPACE     NAME                               READY   STATUS    RESTARTS   AGE
kube-system   coredns-559f6c778d-pn2h2           1/1     Running   0          3m37s
kube-system   etcd-minikube                      1/1     Running   0          3m44s
kube-system   kindnet-hdftn                      1/1     Running   0          3m37s
kube-system   kube-apiserver-minikube            1/1     Running   0          3m44s
kube-system   kube-controller-manager-minikube   1/1     Running   0          3m44s
kube-system   kube-proxy-zjqll                   1/1     Running   0          3m37s
kube-system   kube-scheduler-minikube            1/1     Running   0          3m44s
kube-system   storage-provisioner                1/1     Running   0          3m41s
```
*Explanation:* Confirms core Kubernetes networking, DNS resolution, persistence, and control plane services are healthy.


### Phase 1: Problem 1 - Wisecow Repository Cloning & Inspection
- **Timestamp**: 2026-12-05 15:48
- **Action**: Cloned `https://github.com/nyrahul/wisecow` into `/home/kpurv6/projects/accuknox-assessment/Problem-1-Wisecow`.
- **Findings**:
  - Inspected repository files: `wisecow.sh`, `README.md`, `LICENSE`.
### Phase 1: Problem 1 - Dockerfile Authoring
- **Timestamp**: 2026-12-05 16:02
- **Action**: Created `Problem-1-Wisecow/Dockerfile` and `Problem-1-Wisecow/.dockerignore`.
- **Findings**:
  - `wisecow.sh` relies on `fortune`, `cowsay`, and OpenBSD netcat (`nc -lN`).
### Phase 1: Problem 1 - Dockerfile Permission Correction
- **Timestamp**: 2026-12-05 16:15
- **Action**: Updated `Problem-1-Wisecow/Dockerfile` to explicitly `chown wisecow:wisecow /app`.
- **Findings**:
  - `WORKDIR /app` creates the `/app` directory while running as root before `USER wisecow` takes effect.
  - Adding `chown wisecow:wisecow /app` guarantees that the non-root `wisecow` user owns the directory and can successfully create the named pipe (`mkfifo response`) at runtime.
- **Files Created / Modified**:
  - `Problem-1-Wisecow/Dockerfile` (Modified)
  - `IMPLEMENTATION_LOG.md` (Updated)

### Phase 1: Problem 1 - Container Runtime Issue Fix (`fortunes-min`)
- **Timestamp**: 2026-12-05 16:25
- **Observed Error**: `fortune -f` returned `No fortunes found` inside Ubuntu 24.04 containers because `fortune-mod` alone does not bundle the actual quotation data files (`/usr/share/games/fortunes/`).
- **Confirmed Cause**: On Ubuntu 24.04 (Noble Numbat), `fortune-mod` provides the binary executable, but quote databases are packaged separately in `fortunes-min` or `fortunes`. Without `fortunes-min`, calling `fortune` results in a fatal error or empty output when Wisecow attempts to generate wisdom quotes.
- **Fix Applied**: Updated `Problem-1-Wisecow/Dockerfile` to install `fortunes-min` alongside `fortune-mod`, `cowsay`, and `netcat-openbsd`.
- **Testing Status**: Container rebuild and runtime verification remain **PENDING** until empirically executed.
- **Files Created / Modified**:
  - `Problem-1-Wisecow/Dockerfile` (Modified)
  - `IMPLEMENTATION_LOG.md` (Updated)

### Phase 1: Problem 1 - Docker Build & Runtime Verification
- **Timestamp**: 2026-12-05 16:30
- **Action**: Built and empirically tested Docker image `wisecow:1.0`.
- **Verified Facts**:
  1. Docker image `wisecow:1.0` built successfully.
### Phase 1: Problem 1 - Socat Multi-Request Handler Verification (`wisecow:2.0`)
- **Timestamp**: 2026-12-05 17:00
- **Action**: Built and tested Docker image `wisecow:2.0` utilizing `socat` and `wisecow-handler.sh`.
- **Verified Facts**:
  1. Docker image `wisecow:2.0` built successfully (`socat`, `fortune-mod`, `fortunes-min`, `cowsay`, `netcat-openbsd`, Bash).
  2. `curl -i http://localhost:4499/` returned `HTTP/1.1 200 OK`, with proper `Content-Type: text/html; charset=utf-8`, accurate `Content-Length`, and valid HTML containing cowsay output.
  3. Container verified to run securely as non-root user `wisecow`.
  4. Sequential reliability test (10 requests): 10 passed, 0 failed.
  5. Concurrent reliability test (10 simultaneous requests): 10 passed, 0 failed.
  6. Addressed earlier intermittent connection resets associated with the original netcat/FIFO single-shot listener by implementing a robust `socat` per-connection forking handler (`wisecow-handler.sh`).
### Phase 1: Problem 1 - Kubernetes Manifests Authoring
- **Timestamp**: 2026-12-05 17:15
- **Action**: Created `k8s/deployment.yaml` and `k8s/service.yaml`.
- **Verified Facts**:
  - `k8s/deployment.yaml` configures the `wisecow` workload using image `wisecow:2.0`, resource limits/requests, HTTP probes, and hardened security settings (`runAsNonRoot: true`, `runAsUser: 999`, `readOnlyRootFilesystem: true`, capabilities dropped, seccomp profile).
### Phase 1: Problem 1 - Kubernetes Deployment & Verification
- **Timestamp**: 2026-12-05 17:30
- **Action**: Applied Kubernetes manifests and empirically verified Wisecow deployment on Minikube.
- **Verified Facts**:
  1. Kubernetes manifests passed server-side dry-run validation (`kubectl apply --dry-run=server`).
  2. Docker image `wisecow:2.0` was loaded into Minikube cluster (`minikube image load wisecow:2.0`).
  3. Deployment `wisecow` and NodePort Service `wisecow` were successfully created.
  4. Deployment rollout completed successfully (`kubectl rollout status deployment/wisecow`).
  5. Pod `wisecow-85f6f49c44-x9w9g` reached `1/1 Running`, with zero restarts.
  6. Deployment reached `1/1 Available`.
  7. Container execution verified as UID/GID 999 (`wisecow`) via `kubectl exec`.
  8. Service endpoint resolved to `10.244.0.3:4499`.
  9. `kubectl port-forward service/wisecow 8449:4499` followed by `curl -i` returned HTTP 200 with `Content-Type: text/html; charset=utf-8`, accurate `Content-Length`, and valid HTML containing cowsay output.
  10. `minikube service wisecow --url` provided local forwarding URL `http://127.0.0.1:34707`. Curl returned HTTP 200 with valid cowsay output.
  11. Direct access to the Minikube IP `192.168.49.2` on NodePort `30499` timed out on two attempts. The Kubernetes Service was successfully verified using `kubectl port-forward` and the local forwarded endpoint.
- **Files Created / Modified**:
  - `IMPLEMENTATION_LOG.md` (Updated)
  - `TESTING.md` (Updated)


  - `k8s/service.yaml` exposes the application via `NodePort` on port `4499` mapping to node port `30499`.
- **Testing Status**: Deployment to Minikube is **PENDING**.
- **Files Created / Modified**:
  - `k8s/deployment.yaml` (Created)
  - `k8s/service.yaml` (Created)
  - `IMPLEMENTATION_LOG.md` (Updated)


- **Files Created / Modified**:
  - `Problem-1-Wisecow/Dockerfile` (Modified)
  - `Problem-1-Wisecow/wisecow-handler.sh` (Created)
  - `IMPLEMENTATION_LOG.md` (Updated)
  - `TESTING.md` (Updated)


### Phase 1: Problem 1 - Socat Multi-Request Handler Integration
- **Timestamp**: 2026-12-05 16:45
- **Action**: Created `Problem-1-Wisecow/wisecow-handler.sh` and updated `Problem-1-Wisecow/Dockerfile` to use `socat` with forking execution.
- **Rationale**: Replaces single-connection `netcat` + FIFO design with a robust `socat` daemon (`TCP-LISTEN:4499,reuseaddr,fork`) executing `wisecow-handler.sh` per connection. This eliminates connection resets during rapid sequential or concurrent requests while keeping the original `wisecow.sh` unmodified.
- **Testing Status**: Runtime verification tests are **PENDING**.
- **Files Created / Modified**:
  - `Problem-1-Wisecow/wisecow-handler.sh` (Created)
  - `Problem-1-Wisecow/Dockerfile` (Modified)
  - `IMPLEMENTATION_LOG.md` (Updated)


  2. Dockerfile successfully installed `fortune-mod`, `fortunes-min`, `cowsay`, `netcat-openbsd`, and Bash.
  3. `fortune` tested via `docker run --rm --entrypoint fortune wisecow:1.0` successfully returned a quotation.
  4. `fortune -f` confirmed fortune databases exist (`fortunes`, `riddles`, `literature`).
  5. Container `wisecow-test` started successfully with port mapping `4499:4499`.
  6. `curl -i --max-time 10 http://localhost:4499/` returned HTTP/1.1 200 and generated cowsay response.
- **Files Created / Modified**:
  - `IMPLEMENTATION_LOG.md` (Updated)
  - `TESTING.md` (Updated)




  - Ubuntu 24.04 places `fortune` and `cowsay` inside `/usr/games`, requiring `PATH` update.
  - Non-root user `wisecow` created to run the application securely.
- **Files Created / Modified**:
  - `Problem-1-Wisecow/Dockerfile` (Created)
  - `Problem-1-Wisecow/.dockerignore` (Created)
  - `IMPLEMENTATION_LOG.md` (Updated)


  - Identified runtime: Bash shell script (`wisecow.sh`).
  - Identified dependencies: `fortune-mod`, `cowsay`, `netcat-openbsd`.
  - Identified port & protocol: TCP port `4499`, HTTP/1.1 protocol.
- **Files Created / Modified**:
  - `Problem-1-Wisecow/` (Cloned repository files)
  - `IMPLEMENTATION_LOG.md` (Updated with inspection findings)


---

## 2. Chronological Implementation History

### Phase 0: Workspace Discovery & Baseline Documentation Setup
- **Timestamp**: 2026-12-05 15:45
- **Action**: Inspected workspace `/home/kpurv6/projects/accuknox-assessment`.
- **Findings**:
  - Found empty directory `Problem-2-Scripts/`.
  - Found empty directory `screenshots/`.
  - Found empty placeholder files `IMPLEMENTATION_LOG.md` and `TESTING.md` (0 bytes).
  - No git repository initialized in current directory yet.
- **Files Created / Modified**:
  - `AGENTS.md` (Created): Defined strict operational guidelines and assessment objectives.
  - `IMPLEMENTATION_LOG.md` (Populated): Initialized environmental baseline, verified command logs, and task tracking.
  - `TESTING.md` (Populated): Initialized test plan matrix with IDs, test cases, and PENDING status.
  - `README.md` (Created): Root repository overview, architecture, prerequisites, and instructions.

---

## 3. Errors Encountered & Remediation

| Issue Encountered | Root Cause | Remediation Applied | Status |
| :--- | :--- | :--- | :--- |
| `fatal: not a git repository` on `git status` | Git repository has not been initialized in the workspace root yet | Identified during initial inspection; git initialization will be handled as part of repository setup phase | Documented / Pending Git Init |

---

## 4. Evidence & Screenshots

All screenshots of terminal outputs, browser views, and Kubernetes dashboard/status will be archived in the `screenshots/` directory and cross-referenced below.

| Evidence ID | Description | File Path | Status |
| :--- | :--- | :--- | :--- |
| `EVD-01` | Minikube cluster and node ready status | `screenshots/01_minikube_cluster_status.png` | **PENDING** |
| `EVD-02` | Docker Wisecow build and local execution | `screenshots/02_docker_build_and_run.png` | **PENDING** |
| `EVD-03` | Kubernetes Wisecow Deployment and Service running | `screenshots/03_k8s_deployment_pods.png` | **PENDING** |
| `EVD-04` | Wisecow TLS / Ingress verification (HTTPS curl / browser) | `screenshots/04_wisecow_tls_ingress.png` | **PENDING** |
| `EVD-05` | GitHub Actions CI/CD pipeline execution | `screenshots/05_github_actions_run.png` | **PENDING** |
| `EVD-06` | System Health Monitoring script execution and alert output | `screenshots/06_system_health_monitor.png` | **PENDING** |
| `EVD-07` | Application Health Checker script execution and status codes | `screenshots/07_app_health_checker.png` | **PENDING** |

---

## 5. Pending Tasks Breakdown

### Problem 1 – Wisecow Containerization & Kubernetes Deployment
- [ ] **Task 1.1**: Inspect Wisecow source code (`wisecow.sh`) and dependencies (`fortune-mod`, `cowsay`, `netcat`). (PENDING)
- [ ] **Task 1.2**: Author `Dockerfile` optimized for Wisecow with non-root security principles. (PENDING)
- [ ] **Task 1.3**: Build and test Docker image locally; verify HTTP responses on port 4499. (PENDING)
- [ ] **Task 1.4**: Author Kubernetes Deployment manifest (`wisecow-deployment.yaml`) with probes, resource limits, and labels. (PENDING)
- [ ] **Task 1.5**: Author Kubernetes Service manifest (`wisecow-service.yaml`) exposing the workload. (PENDING)
- [ ] **Task 1.6**: Configure TLS ingress security using Ingress Controller (e.g. Minikube ingress addon) and TLS secret / self-signed certificate. (PENDING)
- [ ] **Task 1.7**: Deploy manifests to Minikube and verify end-to-end functionality via HTTPS. (PENDING)
- [ ] **Task 1.8**: Create GitHub Actions workflow (`.github/workflows/ci-cd.yaml`) for automated container build, push to container registry (Docker Hub / GHCR), and continuous deployment. (PENDING)

### Problem 2 – Linux Automation Bash Scripts
- [ ] **Task 2.1**: Implement `Problem-2-Scripts/system_health_monitor.sh` with CPU, memory, disk, and process threshold checks, logging, and alerts. (PENDING)
- [ ] **Task 2.2**: Implement `Problem-2-Scripts/app_health_checker.sh` with HTTP status evaluation, response timing, connection handling, and logging. (PENDING)
- [ ] **Task 2.3**: Execute and validate test scenarios for both bash scripts against live endpoints and threshold stress scenarios. (PENDING)
