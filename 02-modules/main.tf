provider "google" {
  project = "alert-groove-516811-t2"
  region  = "us-central1"
}

module "network" {
  source       = "./modules/network"
  network_name = "lab-vpc"
  subnet_cidr  = "10.10.0.0/24"
  region       = "us-central1"
}

output "vpc" { value = module.network.network_name }