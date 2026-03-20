resource "aws_dynamodb_table" "terraform_state_lock" {
  #checkov:skip=CKV_AWS_28:This lock table does not require PITR.
  count = data.external.terraform_state_lock_table_exists.result.exists == "true" ? 0 : 1

  name           = local.terraform_state_lock_table_name
  read_capacity  = 1
  write_capacity = 1
  hash_key       = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}
