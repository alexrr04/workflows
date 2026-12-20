# Fixture for the opentofu-validate self-test: uses only the built-in provider, so no download is needed.
variable "example" {
  type = string
}

resource "terraform_data" "example" {
  input = var.example
}
