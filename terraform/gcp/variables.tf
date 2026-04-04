variable "gcp_key_file" {
    description = "Path to JSON file auth keys"
    type = string
    default = "multi-cloud-testing-490708-25bd5088197a.json"
}

variable "gcp_project_id" {
    description = "GCP Project ID"
    type = string
}

variable "gcp_region" {
    description = "Deployed region"
    type = string
    default = "us-east1" # S. Carolina for the free tier
}

variable "instance_name" {
    type = string
    default = "gcp-vm"
}

variable "ssh_user" {
    type = string
    default = "june_admin"
}

variable "public_key_path" {
    type = string
    default = "gcp_ssh_key.pub"
}