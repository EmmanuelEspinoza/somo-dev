# resource "google_compute_ha_vpn_gateway" "ha_gateway" {
#   project = var.project
#   region  = var.location
#   name    = "ha-vpn-gateway"
#   network = var.vpc_id
# }

# resource "google_compute_external_vpn_gateway" "external_gateway" {
#   project         = var.project
#   name            = "external-gateway"
#   description     = "An externally managed VPN gateway"
#   redundancy_type = "SINGLE_IP_INTERNALLY_REDUNDANT"

#   interface {
#     id         = 0
#     ip_address = var.on_premise_gateway_ip
#   }
# }

# resource "google_compute_router" "router1" {
#   project = var.project
#   name    = "ha-vpn-router"
#   region  = var.location
#   network = var.vpc_id

#   bgp {
#     asn = 64514
#   }
# }

# resource "google_compute_vpn_tunnel" "tunnel1" {
#   name                            = "ha-vpn-tunnel1"
#   region                          = var.location
#   vpn_gateway                     = google_compute_ha_vpn_gateway.ha_gateway.id
#   peer_external_gateway           = google_compute_external_vpn_gateway.external_gateway.id
#   peer_external_gateway_interface = 0
#   shared_secret                   = var.pre_shared_key
#   router                          = google_compute_router.router1.id
#   vpn_gateway_interface           = 0
# }

# resource "google_compute_router_interface" "router1_interface1" {
#   name       = "router1-interface1"
#   router     = google_compute_router.router1.name
#   region     = var.location
#   ip_range   = "169.254.0.1/30"
#   vpn_tunnel = google_compute_vpn_tunnel.tunnel1.name
# }

# resource "google_compute_router_peer" "router1_peer1" {
#   name                      = "router1-peer1"
#   router                    = google_compute_router.router1.name
#   region                    = var.location
#   peer_ip_address           = "169.254.0.2"
#   peer_asn                  = 64515
#   advertised_route_priority = 100
#   interface                 = google_compute_router_interface.router1_interface1.name
# }


# resource "google_compute_vpn_tunnel" "tunnel2" {
#   name                            = "ha-vpn-tunnel2"
#   region                          = var.location
#   vpn_gateway                     = google_compute_ha_vpn_gateway.ha_gateway.id
#   peer_external_gateway           = google_compute_external_vpn_gateway.external_gateway.id
#   peer_external_gateway_interface = 0
#   shared_secret                   = var.pre_shared_key
#   router                          = google_compute_router.router1.id
#   vpn_gateway_interface           = 1
# }

# resource "google_compute_router_interface" "router1_interface2" {
#   name       = "router1-interface2"
#   router     = google_compute_router.router1.name
#   region     = var.location
#   ip_range   = "169.254.1.1/30"
#   vpn_tunnel = google_compute_vpn_tunnel.tunnel2.name
# }

# resource "google_compute_router_peer" "router1_peer2" {
#   name                      = "router1-peer2"
#   router                    = google_compute_router.router1.name
#   region                    = var.location
#   peer_ip_address           = "169.254.1.2"
#   peer_asn                  = 64515
#   advertised_route_priority = 100
#   interface                 = google_compute_router_interface.router1_interface2.name
# }
