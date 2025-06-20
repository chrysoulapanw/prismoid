resource "aws_dynamodb_table" "score_table" {
  name           = "arkanoid_scores"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "user"

  attribute {
    name = "user"
    type = "S"
  }
}
