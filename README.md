# gcp-devops-portfolio
Personal Portofolio for gcp-devops-portfolio

Terraform & Infrastructure as Code (IaC)

Infrastructure as Code (IaC)
Managing and provisioning servers, databases, and networks through configuration files instead of manual setup in a cloud console. Because infrastructure is written as code, it can be version-controlled in Git, reviewed through pull requests, and reused to spin up identical environments (dev, staging, prod) without configuration drift.

Provider
A plugin that allows Terraform to communicate with a specific cloud platform or service API (such as GCP, AWS, Azure, or GitHub). It translates Terraform configuration syntax into real API calls for the target platform.

Resource
The core building block in a Terraform configuration. A resource represents a single, real-world piece of infrastructure—such as a Compute Engine VM, Cloud Storage bucket, VPC network, or DNS record—and defines its desired state.

Core Workflow (init / plan / apply / destroy)

terraform init: Initializes the working directory, downloads required provider plugins, and configures the backend.

terraform plan: Runs a dry check by comparing configuration files against live infrastructure, previewing what will be created, modified, or destroyed.

terraform apply: Executes the planned changes and provisions or updates the actual cloud resources.

terraform destroy: Tears down all infrastructure managed by the configuration, avoiding unnecessary cloud charges from unused environments.

State File (terraform.tfstate)
Terraform's source of truth for deployed infrastructure. It maps the resource blocks in .tf files to the actual resource IDs running in the cloud so Terraform knows what already exists and only applies incremental changes.

