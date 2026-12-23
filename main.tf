terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "2.9.1"
    }
  }
}

variable "content" {
  type    = string
  default = "default value"
}

resource "local_file" "v1" {
  filename = "${path.module}/cm-${terraform.workspace}.yaml"
  content  = var.content
}

output "workspace_used" {
  value = terraform.workspace
}

output "value_used" {
  value = var.content
}
