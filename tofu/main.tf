provider "cloudflare" {
}

module "tunnel" {
  source = "git::https://github.com/DogsbodyOps/tf-templates.git//cloudflare/modules/zero-trust-tunnel?ref=v1.1.1"

  account_id = var.account_id
  name       = var.tunnel_name
  zone_name  = var.zone_name
  routes     = var.routes
}