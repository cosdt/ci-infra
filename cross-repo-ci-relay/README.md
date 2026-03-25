# cross-repo-ci-relay Terraform

This directory contains the Terraform for the dedicated cross repo CI relay
deployment in AWS account `769187320733` and region `us-east-1`.

## Layout

- `aws/769187320733/us-east-1`: deployable Terraform environment
- `modules/backend-file`: backend templates rendered into the environment directory
- `modules/backend-state`: retained for parity with `ali` and optional backend bootstrap operations
- `modules/utils`: shared provider snippet for consistency with `ali`
- `assets/`: Lambda deployment zips copied from the application repo

## Local test-infra workflow

If you have a local `test-infra` checkout, you can build the Lambda packages there
and link them into this Terraform project instead of copying zips by hand:

```bash
cd aws/769187320733/us-east-1
TEST_INFRA_DIR=/Users/a1-6/Desktop/test-infra make link-test-infra
```

That target will:

- run `make prepare` in `test-infra/aws/lambda/cross_repo_ci_relay`
- create symlinks from this project's `assets/` directory to the generated zips

If you want to remove the symlinks later:

```bash
cd aws/769187320733/us-east-1
make unlink-test-infra
```

If you prefer a fully copied artifact flow, you can still do it manually:

```bash
cd /Users/a1-6/Desktop/test-infra/aws/lambda/cross_repo_ci_relay
make prepare
cp webhook/deployment.zip /Users/a1-6/Desktop/ci-infra/cross-repo-ci-relay/assets/cross_repo_ci_webhook/deployment.zip
cp result/deployment.zip /Users/a1-6/Desktop/ci-infra/cross-repo-ci-relay/assets/cross_repo_ci_result/deployment.zip
```

## GitHub release assets

This project can also download the Lambda zip files directly from a GitHub
release instead of building them locally. The download config follows the same
`Terrafile` + `terrafile_lambdas.py` pattern used by `ali`.

```bash
cd /Users/a1-6/Desktop/ci-infra/cross-repo-ci-relay
make download-release-assets
```

The Terrafile pins the GitHub repository and asset names. The downloaded files are written to:

- `assets/cross_repo_ci_webhook/deployment.zip`
- `assets/cross_repo_ci_result/deployment.zip`

The Terrafile currently follows the latest GitHub release for these assets.

## Terraform workflow

```bash
cd aws/769187320733/us-east-1
make plan TF_VAR_clickhouse_url=http://clickhouse.example:8123
make apply TF_VAR_clickhouse_url=http://clickhouse.example:8123
```

Required runtime values are exposed as Terraform variables in the environment
directory. The backend bucket and lock table are assumed to already exist for
normal CI and day-to-day deploys, matching the steady-state `ali` workflow.
The `modules/backend-state` files are still kept in the repo for structural
consistency and optional manual backend bootstrap work. The Secrets Manager ARN
is derived from the current account and region using the configured secret name.

## Redis configuration

- `TF_VAR_shared_redis_replication_group_id`: optional shared ElastiCache replication group ID to auto-discover `REDIS_ENDPOINT`
- `TF_VAR_shared_network_lambda_name`: optional existing Lambda name to reuse its VPC subnet and security group config
- `TF_VAR_redis_endpoint`: manual Redis hostname override
- `TF_VAR_redis_login`: optional Redis login override in `username:password` format

Recommended setup for a shared Redis is:

- set `TF_VAR_shared_redis_replication_group_id`
- set `TF_VAR_shared_network_lambda_name`
- leave `TF_VAR_redis_login` empty unless you know the shared Redis requires it

If `TF_VAR_redis_endpoint` is empty, Terraform will first try the shared
replication group. If neither is set, the application falls back to `REDIS_URL`
from Secrets Manager for backward compatibility.

If `TF_VAR_lambda_subnet_ids` and `TF_VAR_lambda_security_group_ids` are left
empty, Terraform will reuse the VPC config of `TF_VAR_shared_network_lambda_name`.
You can still override them manually for private ElastiCache instances by
setting:

- `TF_VAR_lambda_subnet_ids='["subnet-aaa","subnet-bbb"]'`
- `TF_VAR_lambda_security_group_ids='["sg-aaa"]'`

Example reusing a shared Redis and shared Lambda VPC setup:

```bash
cd aws/769187320733/us-east-1
TF_VAR_clickhouse_url=http://clickhouse.example:8123 \
TF_VAR_shared_redis_replication_group_id=shared-cache-rep-group \
TF_VAR_shared_network_lambda_name=shared-network-lambda \
make plan
```

Example using a manual Redis override:

```bash
cd aws/769187320733/us-east-1
TF_VAR_clickhouse_url=http://clickhouse.example:8123 \
TF_VAR_redis_endpoint=my-cache.xxxxxx.use1.cache.amazonaws.com \
TF_VAR_redis_login='relay-user:relay-password' \
TF_VAR_lambda_subnet_ids='["subnet-aaa","subnet-bbb"]' \
TF_VAR_lambda_security_group_ids='["sg-aaa"]' \
make plan
```

If you cannot access the shared AWS account's ElastiCache locally, replace
the shared lookup inputs with your own Redis instance and optional manual VPC
configuration.
