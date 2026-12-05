# oci-playground

Grabs an Always Free ARM VM (A1.Flex, 2 OCPU / 12 GB, Ubuntu 22.04) in OCI ap-mumbai-1 whenever capacity frees up.

## How it works

- GitHub Actions workflow [grab-arm.yml](.github/workflows/grab-arm.yml) runs every 5 minutes.
- It checks a capacity report for `VM.Standard.A1.Flex` in `AP-MUMBAI-1-AD-1`.
- If capacity is available, it runs `terraform apply` to create the VM, emails a notification, and disables itself.
- Skips and disables itself if an A1 instance already exists (prevents duplicates).

## Setup

Required repo secrets: `OCI_CLI_USER`, `OCI_CLI_TENANCY`, `OCI_CLI_FINGERPRINT`, `OCI_CLI_KEY_CONTENT`, `SSH_PUBLIC_KEY` (optional: `MAIL_USERNAME`, `MAIL_PASSWORD` for email notifications).

Networking (VCN + subnet) already exists and is referenced by OCID in `main.tf`; only the instance is managed by Terraform.

## Local use

```bash
terraform plan -var 'tenancy_ocid=<tenancy_ocid>' \
  -var 'compartment_ocid=<compartment_ocid>' \
  -var 'ssh_public_key=<key>'
```

Or run `./auto_deploy.sh` to poll all ADs and apply locally when capacity appears.

After the VM is created, get its public IP from the OCI Console (or the `public_ip` Terraform output) and SSH in:

```bash
ssh ubuntu@<public_ip>
```
