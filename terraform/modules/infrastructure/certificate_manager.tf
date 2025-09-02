resource "google_compute_ssl_certificate" "default" {
  name_prefix = "regional-certificate-${substr(sha256(file(var.certificate_path)), 0, 8)}"
  description = "Regional project certificate"
  certificate = file(var.certificate_path)
  private_key = file(var.certificate_key_path)

  lifecycle {
    create_before_destroy = true
  }
}