# Static Web Server

This project provisions one Ubuntu EC2 instance on AWS and configures it to
serve the included static page with Nginx.

## Prerequisites

- AWS credentials configured for Terraform
- Terraform installed
- Ansible installed
- The SSH key pair at `~/.ssh/id_ed25519` and `~/.ssh/id_ed25519.pub`

Terraform registers the existing public key with AWS; it does not create or
replace local SSH keys.

## Provision the server

From `terraform/`, initialize and apply the configuration:

```sh
terraform init
terraform apply
```

Terraform outputs the instance's public IP. Replace the documentation-only
placeholder address in `inventory.ini` with that IP before running Ansible.

## Configure Nginx

From this directory, run:

```sh
ansible-playbook nginx.yml
```

The project Ansible configuration disables SSH host-key checking for this
training environment. This playbook installs and enables Nginx and configures
the default site to fall back to `index.html` for React client-side routes.

To deploy the included sample page and verify the HTTP response, also run:

```sh
ansible-playbook site.yml
```
