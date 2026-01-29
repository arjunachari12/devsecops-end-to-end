# DevSecOps E2E Training Repository

Overview
--------
This repository demonstrates a production-grade (but teaching-friendly) end-to-end DevSecOps pipeline deploying a simple Python Flask app to Azure Kubernetes Service (AKS). It's built for classroom exercises covering: secret scanning, static analysis, dependency scanning, IaC security, policy-as-code (OPA/Conftest), and Kubernetes security (Kyverno).

Repository structure
--------------------
/
├── app/
│   ├── main.py           - Flask app (contains intentional insecure patterns & hardcoded secret)
│   ├── requirements.txt  - Intentionally-outdated dependencies
│   └── Dockerfile
├── terraform/            - Terraform to provision AKS (module-based)
│   ├── modules/aks/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── k8s/                  - Kubernetes manifests (intentionally insecure for demos)
│   ├── deployment.yaml
│   ├── service.yaml
│   └── namespace.yaml
├── policies/             - Policy-as-code
│   ├── conftest/deny_latest.rego
│   ├── opa/aks_security.rego
│   └── kyverno/*.yaml
├── .github/
│   ├── workflows/devsecops-pipeline.yml
│   └── dependabot.yml
├── .semgrep.yml
├── .gitleaks.toml
└── README.md

Architecture (ASCII)
---------------------
  +-----------+     push CI      +---------------------------+     -> ACR (container registry)
  | Developer | ---------------> | GitHub Actions (pipeline) | --- build & push image --->
  +-----------+                 +---------------------------+                             
                                         |  scans (gitleaks, semgrep, codeql, snyk)
                                         |  IaC checks (terraform fmt/validate, checkov, conftest)
                                         |  docker build + push
                                         v
                                   +----------------+
                                   | Azure / AKS    | <-- Deploy manifests + apply Kyverno
                                   +----------------+

Security tools & purpose
-------------------------
- Gitleaks: secret detection (finds the intentionally-hardcoded `API_KEY` in `app/main.py`).
- Semgrep: code pattern detection (detects `eval()` usage and `yaml.load()` patterns in Python).
- CodeQL: deep static analysis for Python vulnerabilities.
- Dependabot: automated dependency update PRs for vulnerable/outdated packages.
- Snyk: open-source dependency scanning (checks `requirements.txt`).
- Checkov: scans Terraform for security misconfigurations.
- Conftest (OPA): policy checks for Kubernetes manifests (e.g., deny `:latest`).
- Kyverno: runtime/cluster policy enforcement (resource requests/limits, non-root, no privileged).

Intentional vulnerabilities & how they're detected
--------------------------------------------------
1. Hardcoded secret
   - Location: `app/main.py` (variable `API_KEY = "supersecret123!"`)
   - Detection: Gitleaks will flag the secret based on `.gitleaks.toml` rules.
   - Fix: Remove secret from repo; use GitHub Secrets, Azure Key Vault, or an external secret store.

2. Insecure dependency
   - Location: `app/requirements.txt` uses outdated versions (e.g., `Flask==1.1.1`, `pyyaml==3.13`, `requests==2.19.1`).
   - Detection: Snyk and Dependabot will report known CVEs and open PRs.
   - Fix: Upgrade to versions with patches; pin minimal secure versions; apply dependency scanning fixes.

3. Insecure code pattern
   - Location: `app/main.py` uses `eval(user_input)` when `name` query param is provided.
   - Detection: Semgrep and CodeQL will flag the use of `eval` on untrusted input.
   - Fix: Remove eval; parse/validate inputs safely; use whitelisting or safer alternatives.

4. Kubernetes manifest issues
   - Location: `k8s/deployment.yaml` uses `:latest`, lacks resource requests/limits, and sets `privileged: true`.
   - Detection: Conftest (Rego), Kyverno and cluster policy checks will detect and/or block these.
   - Fix: Pin image tags, set resources, disable privileged access and enforce non-root users.

How to run tools locally (quick commands)
-----------------------------------------
- Gitleaks: `gitleaks detect --source .`
- Semgrep: `semgrep --config .semgrep.yml` or `semgrep --config auto` for default rules
- CodeQL: `codeql database create db && codeql database analyze db --format=sarif-latest`
- Snyk: `snyk test --file=app/requirements.txt`
- Terraform fmt & validate:
  - `cd terraform; terraform init; terraform fmt -check -recursive; terraform validate`
- Checkov: `checkov -d terraform/`
- Conftest: `conftest test k8s/deployment.yaml -p policies/conftest`
- Kyverno (cluster): `kubectl apply -f policies/kyverno/` (requires cluster access)

Teaching flow (recommended order) 🔁
-----------------------------------
1. Inspect the code and `requirements.txt` to spot obvious issues.
2. Run Gitleaks to find the hardcoded secret (demo secret commit → show Gitleaks output).
3. Run Semgrep and CodeQL — show `eval` detection and explain RCE risk.
4. Run Snyk and Dependabot — show dependency vulnerabilities and PR workflow.
5. Run Terraform fmt/validate and Checkov — show IaC misconfig checks. Optionally, the CI pipeline can run `terraform apply` to provision AKS and an optional ACR for the end-to-end demo (requires `AZURE_CREDENTIALS` configured in GitHub Secrets).
6. Run Conftest (OPA) against `k8s/deployment.yaml` — show deny of `:latest`.
7. Start a disposable AKS cluster (or use a sandbox), deploy, then apply Kyverno policies to enforce runtime constraints.
8. Demonstrate fixes: remove hardcoded secret, fix eval usage, pin images and add resources.

Notes & Best practices
----------------------
- Store all credentials/secrets in GitHub Secrets or a central secret manager (Azure Key Vault).
- Use IaC scanning (Checkov / Conftest) in CI before applying Terraform changes.
- Enforce admission policies (Kyverno/OPA) at the cluster level to ensure runtime safety.
- Keep the pipeline fail-fast so students see the earliest point of failure.

Contributing & Extending the lab
---------------------------------
- Add more Semgrep rules for custom patterns.
- Add additional OPA policies for Terraform.
- Plug in policy-as-code testing into PR branches to enforce gating.
- Replace demo AKS module with a more production-ready module (private clusters, node pools, network policies).

License & Attribution
----------------------
This repo is intended for training and is provided under MIT-style terms (add license file if needed).
