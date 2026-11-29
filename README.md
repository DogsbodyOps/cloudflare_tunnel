# cloudflare-tunnel

OpenTofu configuration for a Cloudflare Zero Trust tunnel (`home-pi-tunnel`) that exposes internal home-lab services through Cloudflare. State is stored remotely in a Backblaze B2 bucket via its S3-compatible API.

## Layout

```
├── tofu/
│   ├── main.tf                  # Cloudflare provider + zero-trust-tunnel module
│   ├── variables.tf             # Inputs (account, tunnel name, zone, routes)
│   ├── outputs.tf               # tunnel_id
│   ├── backend.tf               # B2 (S3) remote state backend
│   └── envs/
│       └── home-pi-tunnel.tfvars  # Per-environment values
└── pipelines/
    └── azure-pipelines.yml      # CI/CD pipeline
```

The tunnel itself comes from the
[`zero-trust-tunnel`](https://github.com/DogsbodyOps/tf-templates/tree/v1.1.1/cloudflare/modules/zero-trust-tunnel)
module in `DogsbodyOps/tf-templates`, pinned at `v1.1.1`.

## Prerequisites

- [OpenTofu](https://opentofu.org/) installed (`tofu`)
- A Cloudflare API token with permission to manage Zero Trust tunnels and DNS for the zone
- A Backblaze B2 application key with read/write access to the state bucket

## Authentication

Export credentials before running any command. Nothing secret belongs in the repo.

```bash
# Cloudflare provider
export CLOUDFLARE_API_TOKEN=<token>

# B2 state backend (S3-compatible)
export AWS_ACCESS_KEY_ID=<B2 keyID>
export AWS_SECRET_ACCESS_KEY=<B2 applicationKey>
```

## Usage

Run from `tofu/`:

```bash
cd tofu
tofu init
tofu plan  -var-file=envs/home-pi-tunnel.tfvars
tofu apply -var-file=envs/home-pi-tunnel.tfvars
```

### Migrating existing local state to B2

If you have a local `terraform.tfstate` from before the backend was added:

```bash
tofu init -migrate-state    # answer "yes" to copy state to B2
```

Do not pass `-backend-config`. The backend is defined in `backend.tf`. Once the migration is confirmed, delete the local state file.

## Configuration

| Variable      | Type           | Description                                                  |
| ------------- | -------------- | ------------------------------------------------------------ |
| `account_id`  | `string`       | Cloudflare account ID                                        |
| `tunnel_name` | `string`       | Human-readable tunnel name                                   |
| `zone_name`   | `string`       | Zone (root domain) the hostnames live in                     |
| `routes`      | `list(object)` | Ingress routes: `hostname`, optional `path`, `service`, and optional `origin_request` settings |

Example route:

```hcl
routes = [
  {
    hostname = "tv.example.com"
    service  = "https://tv.lan.example.com:443"
  },
]
```

See [tofu/variables.tf](tofu/variables.tf) for the full `origin_request` options (TLS verification, timeouts, Access, proxy, and so on).

### Outputs

- `tunnel_id`: ID of the created tunnel, needed when running `cloudflared` on the host.

## Remote state

| Setting  | Value                                  |
| -------- | -------------------------------------- |
| Bucket   | `backblaze-backend`                    |
| Key      | `home-pi-tunnel/terraform.tfstate`     |
| Endpoint | `s3.eu-central-003.backblazeb2.com`    |

The S3 backend's AWS-specific checks (credential validation, account ID, metadata API) are skipped because B2 isn't AWS.

## Notes

- State files, plan files and `.terraform/` are git-ignored. Commit `.terraform.lock.hcl`.
- `tofu/envs/*.tfvars` are committed deliberately. They hold non-secret values only.
