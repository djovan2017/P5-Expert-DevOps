variable "ssh_allowed_cidr" {
  description = "Adresse IPv4 publique autorisee a se connecter en SSH"
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.ssh_allowed_cidr)) &&
      endswith(var.ssh_allowed_cidr, "/32")
    )
    error_message = "Une adresse IPv4 au format CIDR /32 est obligatoire."
  }
}