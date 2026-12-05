# AccuKnox QA Trainee Practical Assessment

Welcome to the AccuKnox QA Trainee Practical Assessment project repository. This project is structured, documented, and maintained using senior DevOps best practices, with beginner-friendly explanations and rigorous verification standards.

---

## Table of Contents
- [Overview](#overview)
- [Assessment Objectives](#assessment-objectives)
  - [Problem 1: Wisecow Application Deployment & CI/CD](#problem-1-wisecow-application-deployment--cicd)
  - [Problem 2: Bash Automation Scripts](#problem-2-bash-automation-scripts)
- [Verified Environment & Prerequisites](#verified-environment--prerequisites)
- [Repository Structure](#repository-structure)
- [Setup and Execution Instructions](#setup-and-execution-instructions)
- [Testing & Quality Assurance](#testing--quality-assurance)
- [Documentation & Audit Trail](#documentation--audit-trail)

---

## Overview

This repository demonstrates the end-to-end containerization, orchestration, automation, and testing of real-world infrastructure components:
1. Containerizing and deploying an HTTP application (`wisecow`) into a secure Kubernetes environment with TLS termination and automated GitHub Actions CI/CD.
2. Developing robust, production-grade Linux Bash scripts for proactive system health monitoring and application availability auditing.

All tasks are backed by empirical command executions, structured test cases, and a living implementation audit log.

---

## Assessment Objectives

### Problem 1: Wisecow Application Deployment & CI/CD
- **Application**: [nyrahul/wisecow](https://github.com/nyrahul/wisecow) – A lightweight web service written in Bash utilizing `fortune`, `cowsay`, and `netcat` to serve wisdom quotes on port 4499.
- **Containerization**: Develop a secure, minimal `Dockerfile` packaging all runtime dependencies.
- **Kubernetes Orchestration**:
  - `wisecow-deployment.yaml`: Defines container specifications, replica count, resource limits, and health probes.
  - `wisecow-service.yaml`: Configures internal networking and routing to the pods.
  - `wisecow-ingress.yaml`: Secures external ingress traffic with TLS certificates.
- **Continuous Integration & Continuous Deployment (CI/CD)**: GitHub Actions workflow automating build, linting, image publishing to Docker Hub / GHCR, and deployment synchronization.
- **Security**: Application access secured via TLS/HTTPS.

### Problem 2: Bash Automation Scripts
- **Objective 1: System Health Monitoring (`Problem-2-Scripts/system_health_monitor.sh`)**:
  - Monitors CPU, memory, and disk usage against configurable thresholds.
  - Alerts on top resource-consuming processes.
  - Emits timestamped alerts and structured logs.
- **Objective 2: Application Health Checker (`Problem-2-Scripts/app_health_checker.sh`)**:
  - Periodically or on-demand tests HTTP/HTTPS endpoints.
  - Validates HTTP response codes (2xx vs. 4xx/5xx).
  - Measures response latency and network timeouts.
  - Handles failure modes (DNS failures, connection drops, unreachable hosts).

---

## Verified Environment & Prerequisites

The solution is verified and tested against the following local environment:
- **Host OS**: Ubuntu 26.04.1 LTS on WSL2 (x86_64 Linux kernel)
- **Container Engine**: Docker Community Engine `v29.9.3`
- **Kubernetes CLI**: `kubectl` `v1.37.3` (Kustomize `v5.8.1`)
- **Kubernetes Cluster**: `minikube` `v1.39.0` (Kubernetes `v1.37.0` single-node control-plane)
- **Minikube Driver**: Docker
- **Cluster State**: Node `minikube` is `Ready`; core pods in `kube-system` are `Running`
- **Shell**: Bash (`/bin/bash`)

---

## Repository Structure

```text
/home/kpurv6/projects/accuknox-assessment/
├── .github/
│   └── workflows/
│       └── ci-cd.yaml              # CI/CD pipeline for Wisecow (PENDING)
├── wisecow/                        # Problem 1: Wisecow containerization (PENDING)
│   ├── Dockerfile                  # Wisecow container build file (PENDING)
│   └── wisecow.sh                  # Wisecow application source (PENDING)
├── k8s/                            # Problem 1: Kubernetes manifests (PENDING)
│   ├── wisecow-deployment.yaml     # Workload deployment manifest (PENDING)
│   ├── wisecow-service.yaml        # Service definition (PENDING)
│   └── wisecow-ingress.yaml        # TLS Ingress definition (PENDING)
├── Problem-2-Scripts/              # Problem 2: Linux Bash Automation Scripts
│   ├── system_health_monitor.sh    # System health monitor script (PENDING)
│   └── app_health_checker.sh       # Application health checker script (PENDING)
├── screenshots/                    # Execution logs & verification screenshots
├── AGENTS.md                       # Operational rules for AI agents & contributors
├── IMPLEMENTATION_LOG.md           # Living chronological log of commands and outputs
├── TESTING.md                      # Comprehensive test matrix and verification statuses
└── README.md                       # Main assessment documentation
```

---

## Setup and Execution Instructions

> **Note**: Application code and script implementations are currently **PENDING**. Below is the roadmap for upcoming setup steps.

### Problem 1: Wisecow Roadmap
1. **Containerize**:
   - Clone Wisecow source code or write `Dockerfile` encapsulating `fortune`, `cowsay`, and `netcat`.
   - Build image: `docker build -t wisecow:latest ./wisecow`
   - Test locally: `docker run -d -p 4499:4499 wisecow:latest`
2. **Kubernetes Deployment**:
   - Apply manifests: `kubectl apply -f k8s/`
   - Validate rollout: `kubectl rollout status deployment/wisecow-deployment`
3. **TLS Security Configuration**:
   - Enable Minikube ingress: `minikube addons enable ingress`
   - Generate self-signed TLS certificate & create TLS secret: `kubectl create secret tls wisecow-tls --cert=... --key=...`
   - Apply Ingress rules and verify HTTPS access: `curl -k https://wisecow.local`
4. **CI/CD Automation**:
   - Configure GitHub repository secrets (`DOCKER_USERNAME`, `DOCKER_TOKEN`).
   - Trigger GitHub Actions workflow upon commit / pull request.

### Problem 2: Bash Scripts Roadmap
1. **System Health Monitoring**:
   - Execute: `bash Problem-2-Scripts/system_health_monitor.sh`
   - Configure alert thresholds via environment variables (`CPU_THRESHOLD`, `MEM_THRESHOLD`, `DISK_THRESHOLD`).
2. **Application Health Checker**:
   - Execute: `bash Problem-2-Scripts/app_health_checker.sh --url "https://target-service" --timeout 5`

---

## Testing & Quality Assurance

All test cases, validation commands, expected results, and execution statuses are tracked in detail in [TESTING.md](./TESTING.md).

- **Total Test Cases**: 16
- **Current Status**: All marked as `PENDING` awaiting authorized script and application code implementation.
- **Passing Criteria**: Tests only transition to `PASS` after actual command execution with zero exit code and verified terminal/log outputs.

---

## Documentation & Audit Trail

- **[IMPLEMENTATION_LOG.md](./IMPLEMENTATION_LOG.md)**: Contains the chronological log of every command run, environment inspection details, errors encountered, solutions applied, and evidence references.
- **[AGENTS.md](./AGENTS.md)**: Governs project rules, ensuring future work does not hallucinate results, bypass testing, or overwrite files without explicit authorization.
