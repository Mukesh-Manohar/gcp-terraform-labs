provider "google" {
  project = "alert-groove-516811-t2"
  region  = "us-central1"
}

module "network" {
  source       = "../02-modules/modules/network"
  network_name = "nat-vpc"
  subnet_cidr  = "10.40.0.0/24"
  region       = "us-central1"
}

resource "google_compute_instance" "private_vm" {
  name         = "tf-private-vm"
  machine_type = "e2-micro"
  zone         = "us-central1-a"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    subnetwork = module.network.subnet_name
  }
}

resource "google_compute_router" "router" {
  name    = "nat-router"
  region  = "us-central1"
  network = module.network.network_name
}

resource "google_compute_router_nat" "nat" {
  name                               = "nat-gateway"
  router                             = google_compute_router.router.name
  region                             = google_compute_router.router.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}