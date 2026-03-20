terraform {
  backend "s3" {
    bucket         = "tfstate-pyt-cross-repo-ci-relay-#AWS_REGION-prod"
    key            = "cross-repo-ci-relay/#AWS_REGION/terraform.tfstate"
    region         = "#AWS_REGION"
    dynamodb_table = "tfstate-lock-pyt-cross-repo-ci-relay-#AWS_REGION-prod"
  }
}
