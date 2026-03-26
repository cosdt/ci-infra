terraform {
  backend "s3" {
    bucket         = "tfstate-pyt-cross-repo-ci-relay-prod"
    key            = "crcr/#AWS_REGION/terraform.tfstate"
    region         = "#AWS_REGION"
    dynamodb_table = "tfstate-lock-pyt-cross-repo-ci-relay-prod"
  }
}
