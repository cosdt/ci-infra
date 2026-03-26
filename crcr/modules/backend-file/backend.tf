terraform {
  backend "s3" {
    bucket         = "tfstate-pyt-crcr-#AWS_REGION-prod"
    key            = "crcr/#AWS_REGION/terraform.tfstate"
    region         = "#AWS_REGION"
    dynamodb_table = "tfstate-lock-pyt-crcr-#AWS_REGION-prod"
  }
}
