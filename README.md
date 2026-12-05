## Project layout

- `src/` contains the Python application.
- `terraform/` contains the Terraform root module that provisions the app's
  AWS network, EC2 instance, IAM role, and DynamoDB table.
  - `main.tf` defines infrastructure resources.
  - `providers.tf` configures the AWS provider.
  - `versions.tf` pins Terraform and provider compatibility.
  - `variables.tf` declares configurable inputs.
  - `outputs.tf` exposes useful values after deployment.
  - `.terraform.lock.hcl` records the selected provider version and checksums.

## Deploy to AWS

The cloud learning setup runs the FastAPI app on a small EC2 instance and stores
messages in DynamoDB. The API port is restricted to a client CIDR you supply;
there is no SSH ingress rule.

Configure AWS credentials using the standard AWS CLI credential chain and
install Terraform before proceeding. Find your public IPv4 address and use it
with a `/32` mask (for example, `203.0.113.10/32`). From the Terraform module
directory, initialize and review the plan before applying:

```sh
cd terraform
terraform init
terraform fmt -check
terraform validate
terraform plan -var="allowed_ingress_cidr=YOUR_PUBLIC_IP/32"
terraform apply -var="allowed_ingress_cidr=YOUR_PUBLIC_IP/32"
```

Use your **public** IPv4 address, not a local/private address such as
`192.168.x.x`; you can check it with `curl -4 https://checkip.amazonaws.com`.

Terraform prints the API URL and instance ID after deployment. The instance
bootstraps Python 3.13 and the application; first startup can take several
minutes. Test a write with:

```sh
curl -X POST "$(terraform output -raw api_url)?message=hello"
```

The EC2 role grants the app only `dynamodb:PutItem` on its table. The role also
allows Systems Manager access for troubleshooting, without opening SSH.

The default backend stores state locally in `terraform/terraform.tfstate`.
State files and variable files are ignored by Git because they can contain
sensitive data. Keep the state file safe and do not lose it before cleanup. For
team or production use, configure a secure remote backend with access controls,
encryption, and state locking before applying.

Destroy the learning environment as soon as you are finished to avoid ongoing
charges:

```sh
cd terraform
terraform destroy -var="allowed_ingress_cidr=YOUR_PUBLIC_IP/32"
```

This deployment uses plain HTTP and has no authentication. Do not widen the
allowed CIDR or use it for sensitive or production traffic.

## Run locally

Start the local environment, including DynamoDB Local, the `app-storage` table,
and the API:

```sh
make local
```

In another terminal, send a test request:

```sh
curl -X POST 'http://localhost:8001/message?message=hello'
```