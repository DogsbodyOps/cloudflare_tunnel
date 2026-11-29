# You will need to export these variables to auth with B2:
# export AWS_ACCESS_KEY_ID=<keyID>
# export AWS_SECRET_ACCESS_KEY=<applicationKey>

terraform {
  backend "s3" {
    bucket                      = "backblaze-backend"
    key                         = "home-pi-tunnel/terraform.tfstate"
    region                      = "eu-central-003"
    endpoints = {
      s3 = "s3.eu-central-003.backblazeb2.com"
    }
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }
}
