Terraform interview Q&A
1. What is state locking?

State locking makes sure two people or pipelines can't write to the same state at the same time, so they don't overwrite each other's changes. With a GCS backend it is automatic: a .tflock file is created in the bucket while a command such as plan or apply runs, and anyone else gets "Error acquiring the state lock". The file is removed when the command finishes.

If a crash or network drop leaves the lock behind, I first confirm nobody is running Terraform (check Who and Created), then run terraform force-unlock <lock-id>.

Tried it: with one apply waiting at "Enter a value", a second plan was blocked. Local state only locks on my own machine.

2. What is drift?

Drift is when real infrastructure no longer matches the Terraform code, for example when someone changes a firewall rule or bucket in the console. terraform plan refreshes from GCP and shows the difference.

I find out why it changed. If the change was wrong, I run terraform apply to revert it. If it was intended, I update the code to match. terraform plan -refresh-only shows the drift without proposing to revert it.

3. What is terraform import?

It brings a resource created outside Terraform (for example in the console) under Terraform management by adding it to state. Without it, apply would try to create the resource again and fail because the name already exists.

Since Terraform 1.5 I can write an import block and run terraform plan -generate-config-out=generated.tf to generate the resource block. The resource block must exist in code. After importing, plan should show no changes.

4. count vs for_each

count identifies copies by number. Removing a middle item shifts the later numbers, so Terraform can destroy and recreate them. for_each identifies copies by key, so removing one leaves the others untouched.

I use for_each for distinct items like dev, sit and uat, and count for identical copies or on/off (count = var.enabled ? 1 : 0).

5. What is a data source?

It reads something that already exists, such as a shared VPC, the latest image or a secret, so I can reference it without managing it. It never creates, changes or destroys anything.

Data source vs import: a data source only reads; import takes over management.

6. What is terraform apply -replace?

terraform apply -replace="google_compute_instance.vm" destroys and recreates one resource even though its code hasn't changed, for example a VM whose startup script failed. It replaces the deprecated terraform taint, and shows the plan before anything happens.

7. Why remote state?

The team and CI/CD share one state instead of separate laptop copies, so existing resources aren't created again. It also gives locking, IAM access control and recovery through bucket versioning (when turned on). State can contain secrets, so it stays off laptops and out of Git.