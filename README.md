# CargoGrid

Stand-in CargoGrid app (FastAPI backend + Nuxt 3 frontend) used to demonstrate a CI/CD pipeline on AWS for B8IT122 Cloud Infrastructure & Virtualisation.


| Branch | Pipeline |
|---|---|
| `dev` | [![CI dev](https://github.com/20074470/CargoGrid/actions/workflows/ci.yml/badge.svg?branch=dev&event=push)](https://github.com/20074470/CargoGrid/actions/workflows/ci.yml?query=branch%3Adev) |
| `staging`  | [![CI staging](https://github.com/20074470/CargoGrid/actions/workflows/ci.yml/badge.svg?branch=staging&event=push)](https://github.com/20074470/CargoGrid/actions/workflows/ci.yml?query=branch%3Astaging) |
| `main` | [![CI main](https://github.com/20074470/CargoGrid/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/20074470/CargoGrid/actions/workflows/ci.yml?query=branch%3Amain) |


## Pipeline
1. **CI** on every push and PR: ruff + pytest, Vitest + Nuxt build (path-filtered per service)
2. **Build**: Docker images to ECR tagged with the commit SHA. They are built once and promoted by re-tagging
3. **Deploy** (push to `staging`): CodeDeploy rolling one instance at a time with auto-rollback on failed health check
4. **Verify**: smoke test + Newman API tests against staging

## Branching
`feature/*` `fix/*` `chore/*` → `dev` → `staging` → `main` (`hotfix/*` → `main`, then back-merge to `dev`).
All long-lived branches need a PR, 1 approval and passing checks.

## Repository layout

| Path | Contents |
|---|---|
| `backend/` | FastAPI service: `app/` code, `tests/` (pytest), Dockerfile |
| `frontend/` | Nuxt 3 app: `app.vue`, `components/`, `tests/` (Vitest), multi-stage Dockerfile |
| `deploy/` | CodeDeploy bundle: `appspec.yml` and the `stop`, `start` and `validate` hook scripts |
| `infra/iam/` | IAM trust and permission policies for the GitHub OIDC, EC2 and CodeDeploy roles |
| `infra/ec2/` | EC2 user-data that installs Docker and the CodeDeploy agent |
| `scripts/` | `build-or-promote.sh` builds an image or re-tags an existing one |
| `tests/api/` | Postman collection run by Newman against staging |
| `.github/workflows/` | `ci.yml` has the full CI/CD pipeline |


