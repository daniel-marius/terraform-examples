variable "db_username" {
  type        = string
  description = "The master username for the RDS instance."
}

variable "db_password" {
  type        = string
  sensitive   = true
  description = "The master password for the RDS instance."

  validation {
    condition = (
      length(regexall("[a-zA-Z]+", var.db_password)) > 0
      && length(regexall("[0-9]+", var.db_password)) > 0
      && length(regexall("^[a-zA-Z0-9+_?-]{8,}$", var.db_password)) > 0
    )
    error_message = "The database password must contain at least 8 characters, including letters and digits, and may contain only letters, digits, +, _, ?, and -."
  }
}
