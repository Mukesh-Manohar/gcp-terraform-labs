provider "google" {
  project = "alert-groove-516811-t2"
  region  = "us-central1"
}

module "network" {
  source       = "../02-modules/modules/network"
  network_name = "gke-vpc"
  subnet_cidr  = "10.30.0.0/24"
  region       = "us-central1"
}
resource "google_container_cluster" "primary" {
  name     = "lab-gke"
  location = "us-central1-a"

  network    = module.network.network_name
  subnetwork = module.network.subnet_name

  remove_default_node_pool = true
  initial_node_count       = 1
  deletion_protection       = false
  ip_allocation_policy {}
  }

resource "google_container_node_pool" "primary_nodes" {
    name = "lab-pool"
    location = "us-central1-a"
    cluster = google_container_cluster.primary.name
    node_count = 1
    node_config {
        machine_type = "e2-medium"
        disk_size_gb = 30
            oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]
    }
}

output "cluster_name" {
  value = google_container_cluster.primary.name
}