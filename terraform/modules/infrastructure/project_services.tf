resource "google_project_service" "service" {
  for_each = toset([
    "aiplatform.googleapis.com",    # Vertex AI
    "run.googleapis.com",           # Cloud Run
    "vpcaccess.googleapis.com",     # VPC Access
    "compute.googleapis.com",       # Compute Engine
    "orgpolicy.googleapis.com",     # Organisation Policy
    "secretmanager.googleapis.com", # Secrets Manager
    "monitoring.googleapis.com",    # Project Monitoring
  ])
  service = each.key
  project = var.project_id

  disable_on_destroy = false
}
