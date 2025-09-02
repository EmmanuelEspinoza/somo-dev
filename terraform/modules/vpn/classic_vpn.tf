
resource "google_compute_vpn_gateway" "vpn_gateway" {
  name    = "${var.vpn_name}-gw"
  network = var.vpc_id
  region  = var.location
  project = var.project

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_address" "vpn_static_ip" {
  name   = "${var.vpn_name}-${var.project}-static-ip"
  region = var.location
  project = var.project
}


resource "google_compute_vpn_tunnel" "vpn_tunnel" {
  name               = "${var.vpn_name}-tunnel"
  region             = var.location
  target_vpn_gateway = google_compute_vpn_gateway.vpn_gateway.id
  peer_ip            = var.peer_vpn_ip
  shared_secret      = var.shared_secret
  ike_version        = 2

  local_traffic_selector  = ["0.0.0.0/0"]
  remote_traffic_selector = ["0.0.0.0/0"]

  depends_on = [
    google_compute_vpn_gateway.vpn_gateway,
    google_compute_forwarding_rule.fr_esp,
    google_compute_forwarding_rule.fr_udp_500,
    google_compute_forwarding_rule.fr_udp_4500
  ]
}

resource "google_compute_forwarding_rule" "fr_esp" {
  name        = "vpn-fr-esp-${google_compute_vpn_gateway.vpn_gateway.name}"
  region      = var.location
  project     = var.project
  ip_address  = google_compute_address.vpn_static_ip.id
  ip_protocol = "ESP"
  target      = google_compute_vpn_gateway.vpn_gateway.id
}

resource "google_compute_forwarding_rule" "fr_udp_500" {
  name        = "vpn-fr-udp500-${google_compute_vpn_gateway.vpn_gateway.name}"
  region      = var.location
  project     = var.project
  ip_address  = google_compute_address.vpn_static_ip.id
  ip_protocol = "UDP"
  port_range  = "500"
  target      = google_compute_vpn_gateway.vpn_gateway.id
}

resource "google_compute_forwarding_rule" "fr_udp_4500" {
  name        = "vpn-fr-udp4500-${google_compute_vpn_gateway.vpn_gateway.name}"
  region      = var.location
  project     = var.project
  ip_address  = google_compute_address.vpn_static_ip.id
  ip_protocol = "UDP"
  port_range  = "4500"
  target      = google_compute_vpn_gateway.vpn_gateway.id
}

resource "google_compute_route" "vpn_route" {
  name                = "${var.vpn_name}-egress-route"
  network             = var.vpc_id
  project             = var.project
  dest_range          = var.peer_subnet_range
  priority            = 200
  next_hop_vpn_tunnel = google_compute_vpn_tunnel.vpn_tunnel.id
}

resource "google_compute_route" "vpn_route_2" {
  name                = "${var.vpn_name}-egress-route-two"
  network             = var.vpc_id
  project             = var.project
  dest_range          = var.peer_subnet_range_two
  priority            = 200
  next_hop_vpn_tunnel = google_compute_vpn_tunnel.vpn_tunnel.id
}

