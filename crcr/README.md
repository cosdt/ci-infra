# CRCR - Cross Repo CI Relay

CRCR (Cross Repo CI Relay) is the infrastructure that enables PyTorch's main repository to automatically trigger CI workflows in downstream out-of-tree backend repositories, ensuring upstream changes don't break external implementations.

When a developer creates or updates a PR in `pytorch/pytorch`, the system:

1. Receives webhook events via a GitHub App
2. Verifies the webhook signature (`X-Hub-Signature-256`)
3. Reads the allowlist YAML to determine eligible downstream repos
4. Dispatches `repository_dispatch` events to those repos
5. Downstream repos pull PyTorch code, build, test, and optionally report results back

Core components:

- **GitHub App** - Authentication hub and event bridge under the pytorch organization
- **AWS Lambda** - Webhook receiver and event dispatcher (Python 3.10)
- **ElastiCache (Redis)** - Caches the allowlist to reduce GitHub API calls
- **Secrets Manager** - Stores the GitHub App private key and webhook secret
- **VPC** - Network isolation for Lambda and Redis

For more details, see the RFC: https://github.com/pytorch/rfcs/pull/90

## Directory Structure

```Text
crcr/
├── Makefile                        # Root build orchestration (terrafile, plan, apply, clean)
├── Terrafile                       # Module & asset dependency specification (YAML)
├── requirements.txt                # Python dependencies (PyYAML)
├── scripts/
│   └── terrafile_lambdas.py        # Downloads Terraform modules and Lambda ZIP assets
├── modules/
│   ├── backend-file/               # S3 backend configuration templates
│   │   ├── backend-state.tf
│   │   └── backend.tf
│   └── backend-state/              # Symlink to ../../modules/backend-state
└── aws/
    └── 391835788720/               # AWS Account ID
        └── us-east-1/              # AWS Region
            ├── Makefile            # Region-level init/plan/apply/destroy
            ├── main.tf             # Terraform & provider version constraints
            ├── provider.tf         # AWS provider configuration
            ├── variables.tf        # Input variables
            ├── locals.tf           # Computed values (secret ARN, AZs, tags)
            ├── outputs.tf          # Outputs (webhook URL, Redis endpoint)
            ├── vpc.tf              # VPC and subnets
            ├── iam.tf              # Lambda execution role and policies
            ├── elasticache.tf      # Redis replication group
            └── webhook.tf          # Lambda function and public function URL
```

Directories generated at runtime (gitignored):
- `tf-modules/` - Downloaded Terraform modules
- `assets/` - Downloaded Lambda ZIP files
- `venv/` - Python virtual environment

## Prerequisites

### 1. Create S3 Bucket & DynamoDB Table

Terraform remote state requires an S3 bucket and a DynamoDB table for state locking. These must be created **before** running `terraform init`.

- **S3 Bucket**: `tfstate-pyt-crcr-prod` - stores the Terraform state file
- **DynamoDB Table**: `tfstate-lock-pyt-crcr-prod` - provides state locking to prevent concurrent modifications

### 2. Create Secrets Manager Secret

The Lambda function reads the GitHub App private key from AWS Secrets Manager at runtime. Create the secret before deploying.

## Configuration Variables

| Variable | Default | Description |
|---|---|---|
| `github_app_id` | N/A | GitHub App ID for the CRCR relay |
| `secret_name` | N/A | Secrets Manager secret name holding GitHub App credentials |
| `upstream_repo` | `pytorch/pytorch` | GitHub upstream repository in `owner/repo` format |
| `allowlist_url` | `https://github.com/pytorch/pytorch/blob/main/.github/allowlist.yml` | GitHub URL to the relay allowlist YAML |
| `allowlist_ttl` | `1200` | Allowlist cache TTL in Redis (seconds) |
| `environment` | `crcr-prod` | Environment name for resource tagging and naming |
| `vpc_cidr_block` | `10.0.0.0/16` | CIDR block for the VPC |
| `availability_zone_suffixes` | `["a", "b"]` | Availability zone letter suffixes |

## Deployment

### Local Deployment

```bash
pushd ci-infra/crcr

# Preview changes
make plan

# Apply with required variables
make apply TERRAFORM_EXTRAS="-auto-approve -lock-timeout=15m -var github_app_id=123456 -var secret_name=secret"
```

> **Note**: When running locally, the regional Makefile uses `AWS_PROFILE` for authentication (skipped in GitHub Actions where IAM role assumption is used instead).

### GitHub Actions Deployment

The production deployment is handled via the `crcr-deploy-prod.yml` workflow (`workflow_dispatch` trigger). To deploy:

1. **Configure GitHub Secrets** in the repository settings:
   - `CRCR_GITHUB_APP_ID` - GitHub App ID
   - `CRCR_SECRET_NAME` - Secrets Manager secret name

2. **Trigger the workflow** manually from workflow_dispatch:

3. The workflow will:
   - Check out the code
   - Install Terraform 1.5.7
   - Assume the AWS IAM role via OIDC (`id-token: write`)
   - Run `make apply` with `-auto-approve -lock-timeout=15m`

Concurrency is controlled by the group `terraform-make-apply-crcr` (no in-progress cancellation) to prevent parallel deployments.

## Feature Roadmap

CRCR follows a four-level progression system. Each level adds more integration between upstream PyTorch and downstream repos.

| Level | Name | Status | Description |
|---|---|---|---|
| **L1** | Events Only | **Current** | Webhook events are forwarded to downstream repos. No feedback to upstream PRs. Downstream repos receive `repository_dispatch` and run CI independently. |
| **L2** | HUD Visibility | Planned | Downstream CI results are written to ClickHouse and displayed on a dedicated HUD page (`hud.pytorch.org/oot/[org]/[repo]`). Upstream PRs still show no check status. |
| **L3** | Label-Triggered PR Checks | Planned | A non-blocking Check Run appears on upstream PRs when a `ciflow/oot/<name>` label is added. This is the recommended long-term target for most downstream repos. |
| **L4** | Always-On Blocking Checks | Planned | Blocking Check Run auto-triggered for every PR. Reserved for critical accelerators only. Merge is blocked on failure. |
