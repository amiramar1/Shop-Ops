terraform {
  backend "s3" {
    bucket         = "shopops-tf-state-758981"
    key            = "shopops/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "shopops-terraform-locks"
  }
}
