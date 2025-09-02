output "vpc_access_connector_id" {
  value = google_vpc_access_connector.connector.id
}

output "all_users_ingress_tag_value_id" {
  value = google_tags_tag_value.all_users_ingress_tag_value.id
}