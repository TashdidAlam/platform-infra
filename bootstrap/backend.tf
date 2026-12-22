# The bucket name contains the account ID, so it is passed at init:
# terraform init -backend-config="bucket=<state-bucket>"
terraform {
  backend "s3" {
    key          = "bootstrap/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}
