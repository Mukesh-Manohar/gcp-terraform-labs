provider "google" {
  project = "alert-groove-516811-t2"
  region  = "us-central1"
}

# Reuse yesterday's network module
module "network" {
  source       = "../02-modules/modules/network"
  network_name = "mig-vpc"
  subnet_cidr  = "10.20.0.0/24"
  region       = "us-central1"
}

# Allow Google health checks + web traffic to VMs tagged "web"
resource "google_compute_firewall" "allow_http_hc" {
  name          = "mig-vpc-allow-http-hc"
  network       = module.network.network_name
  source_ranges = ["130.211.0.0/22", "35.191.0.0/16", "0.0.0.0/0"]
  target_tags   = ["web"]
  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
}

# 1. Instance template – the VM recipe
resource "google_compute_instance_template" "web" {
  name_prefix  = "web-template-"
  machine_type = "e2-micro"
  tags         = ["web"]

  disk {
    source_image = "debian-cloud/debian-12"
    auto_delete  = true
    boot         = true
  }

  network_interface {
    subnetwork = module.network.subnet_name
    access_config {}   # gives a public IP so apt can install nginx
  }

  metadata_startup_script = <<-EOT
    #!/bin/bash
    apt-get update
    apt-get install -y nginx
    echo "Hello from $(hostname)" > /var/www/html/index.html
  EOT

  lifecycle {
    create_before_destroy = true
  }
}

# 2. Health check – is nginx answering on port 80?
resource "google_compute_health_check" "http" {
  name                = "web-hc"
  check_interval_sec  = 10
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 3
  http_health_check {
    port = 80
  }
}

# 3. Regional MIG – keeps VMs running across zones
resource "google_compute_region_instance_group_manager" "web" {
  name               = "web-mig"
  region             = "us-central1"
  base_instance_name = "web"
  named_port {
    name = "http"
    port = 80
  }
  version {
    instance_template = google_compute_instance_template.web.id
  }

  auto_healing_policies {
    health_check      = google_compute_health_check.http.id
    initial_delay_sec = 120   # give nginx time to install
  }
}

# 4. Autoscaler – 2 to 4 VMs, target 60% CPU
resource "google_compute_region_autoscaler" "web" {
  name   = "web-autoscaler"
  region = "us-central1"
  target = google_compute_region_instance_group_manager.web.id

  autoscaling_policy {
    min_replicas    = 2
    max_replicas    = 4
    cooldown_period = 60
    cpu_utilization {
      target = 0.6
    }
  }
}