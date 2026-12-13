# project42 — GitOps with a passport

A small Python service delivered to k3s on AWS by Flux. The image is deployed by
digest and carries an SBOM and build provenance. A rollback is `git revert`.

| Path | What |
|---|---|
| `app/` | Service (`/health`, `/metrics`, `/work`, drill hooks), pytest, Dockerfile |
| `infra/bootstrap/` | One-time: S3 state bucket, GitHub OIDC, IAM roles for CI, budget alert |
| `infra/` | *(phase 4)* EC2 node with k3s + Flux in `user_data` |
| `deploy/` | *(phase 3, 5)* kustomize for the app, admission policy, Flux |
| `.github/workflows/` | *(phase 2+)* app pipeline, digest verification, Terraform plan/apply |

## The service

```powershell
cd app
python -m venv ..\.venv
..\.venv\Scripts\pip install --require-hashes -r requirements.txt
..\.venv\Scripts\pip install -r requirements-dev.txt
..\.venv\Scripts\python -m pytest
```

| Env var | Default | Meaning |
|---|---|---|
| `PORT` | `8080` | Listen port |
| `APP_VERSION` | `dev` | Shown by `/health` and `app_info`; set to the git SHA at build time |
| `DRILL_HOOKS` | `off` | Exactly `on` enables `/debug/alloc` and the health flag file |
| `HEALTH_FAIL_FILE` | `/tmp/health-fail` | If it exists (and hooks are on), `/health` returns 503 |

The container runs as UID 10001 and needs only `/tmp` writable (an `emptyDir` in Kubernetes).

## Bootstrap (owner, once)

Prerequisites: an AWS account, admin credentials in your local shell, a **public**
GitHub repository for this code.

```powershell
cd infra\bootstrap
copy terraform.tfvars.example terraform.tfvars   # fill in owner, repo, e-mail
terraform init
terraform apply
terraform output -raw gh_commands                # run the printed gh commands
```

Then in GitHub: *Settings → Environments → New environment* `infra`:
- **Required reviewers:** yourself.
- **Deployment branches and tags:** selected branches, only `main`.

Only jobs in that environment can assume the apply role, so these two settings are what
protects AWS write access. The apply role cannot write IAM and may launch only the
instance types in `allowed_instance_types`.

Do not rename the GitHub account or repository without updating the OIDC trust: the
roles trust the name `owner/repo`, and a freed name can be registered by someone else.

## Deploying a new image (owner)

Every push to `main` that changes `app/` publishes an image and prints its digest in the
`publish` job summary. To deploy it:

```powershell
python tools/bump_digest.py sha256:<digest> --verify
git switch -c deploy-<short>; git commit -am "Deploy <short>"; git push -u origin deploy-<short>
gh pr create --fill
```

`--verify` runs `gh attestation verify` for the provenance and SBOM attestations and
accepts only images signed by `app.yml` on `main`. The `verify-digest` check repeats that
on the pull request. After the merge, Flux deploys the digest. A rollback is
`git revert` of that merge commit, through a pull request like any other change.

Pods in namespaces labelled `policy/digest-only=true` (namespace `app`) are rejected by
`deploy/policy/` unless every image is pinned with `@sha256:`.

## Security review

`.claude/agents/public-repo-security.md` is a read-only Claude Code subagent for this
public repository. Run it before every push and after any change to workflows, `infra/`,
`deploy/` or the Dockerfile: in Claude Code, ask it to *use the public-repo-security agent*.

The bootstrap state stays local and gitignored. Keep `terraform.tfstate` somewhere safe,
or re-import if lost.
