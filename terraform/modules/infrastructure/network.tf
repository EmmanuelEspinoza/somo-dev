
/* ------------------------------ VPC Networks ------------------------------ */
# VPC
resource "google_compute_network" "vpc" {
  name                    = "main-vpc"
  description             = "The main VPC network used for hosting the wayak offering."
  auto_create_subnetworks = false

  depends_on = [google_project_service.service]
}

output "vpc_id" {
  value = google_compute_network.vpc.id  
}

output "vpc_name" {
  value = google_compute_network.vpc.name  
}

# Subnets
resource "google_compute_subnetwork" "private_cloud_run_subnet" {
  name          = "private-cloud-run-subnet"
  description   = "The subnet aimed at hosting the cloud run connector and the cloud run service communication."
  ip_cidr_range = var.subnet_ip_range
  region        = var.location
  network       = google_compute_network.vpc.id
  purpose       = "PRIVATE"
}

# Access Connector
resource "google_vpc_access_connector" "connector" {
  name          = "vpcconnector"
  region        = var.location
  ip_cidr_range = var.connector_ip_range
  network       = google_compute_network.vpc.id
  depends_on    = [google_project_service.service]
  min_instances = 2
  max_instances = 3
}

/* ------------------------- Cloud Router and a NAT ------------------------- */
# Reserve a static IP address
resource "google_compute_address" "nat_ip" {
  name   = "nat-external-ip"
  region = var.location
  project = var.project_id
}

# Router
resource "google_compute_router" "router" {
  name    = "router"
  region  = var.location
  network = google_compute_network.vpc.id
}

# NAT
resource "google_compute_router_nat" "nat" {
  name                               = "cloud-run-nat"
  region                             = google_compute_router.router.region
  router                             = google_compute_router.router.name
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
  nat_ip_allocate_option             = "MANUAL_ONLY"
  nat_ips                            = [google_compute_address.nat_ip.self_link]
}

/* ------------------- Load Balancer Supporting Resources ------------------- */
# External IP address
resource "google_compute_global_address" "lb_ip" {
  name = "lb-external-ip"
  project = var.project_id
}

resource "google_compute_target_https_proxy" "cloud_run_https_proxy" {
  name                             = "cloud-run-https-proxy"
  url_map                          = var.url_map_id
  ssl_certificates = [google_compute_ssl_certificate.default.id]
}

resource "google_compute_global_forwarding_rule" "forwarding_rule_https" {
  name                  = "cloud-run-forwarding-rule-https"
  target                = google_compute_target_https_proxy.cloud_run_https_proxy.id
  load_balancing_scheme = "EXTERNAL"
  port_range            = "443"
  ip_address            = google_compute_global_address.lb_ip.id
}
