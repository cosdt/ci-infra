# cross-repo-ci-relay Terraform

This directory contains the Terraform for the dedicated cross repo CI relay
deployment in AWS account `769187320733` and region `us-east-1`.

The structure mirrors the `ali` layout so the relay can be managed as an
independent project instead of being mixed into `ali`.

## Layout

- `aws/769187320733/us-east-1`: deployable Terraform environment
- `modules/backend-file`: backend templates rendered into the environment directory
- `modules/backend-state`: project-local backend bootstrap module for S3 and DynamoDB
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

## Terraform workflow

```bash
cd aws/769187320733/us-east-1
make init
make plan TF_VAR_clickhouse_url=http://clickhouse.example:8123
make apply TF_VAR_clickhouse_url=http://clickhouse.example:8123
```

Required runtime values are exposed as Terraform variables in the environment
directory. The Secrets Manager ARN is derived from the current account and
region using the configured secret name.

## Optional remote backend

If you want S3 state and DynamoDB locking, everything needed now lives inside
this project directory.

Bootstrap the backend resources:

```bash
cd aws/769187320733/us-east-1
make backend-state AWS_EXPORT_PROFILE=jiahaochen
```

If you already have local state and want to move it into S3:

```bash
cd aws/769187320733/us-east-1
make migrate-state AWS_EXPORT_PROFILE=jiahaochen
```

After `backend.tf` has been generated, `make init`, `make plan`, and `make apply`
will use the remote backend automatically. To go back to local state, run:

```bash
cd aws/769187320733/us-east-1
make clean
```

If DynamoDB locking gets stuck, you can clear a stale lock explicitly:

```bash
cd aws/769187320733/us-east-1
make force-unlock AWS_EXPORT_PROFILE=jiahaochen LOCK_ID=<lock-id>
```

The remote backend naming is region-specific, so moving from Singapore to
Virginia uses a separate S3 bucket, DynamoDB lock table, and state key instead
of reusing the old `ap-southeast-1` state.
