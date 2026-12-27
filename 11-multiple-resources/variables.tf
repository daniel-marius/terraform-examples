variable "subnet_config" {
  type = map(object({
    cidr_block = string
  }))

  default = {
    subnet_1 = {
      cidr_block = "10.0.1.0/24"
    }
  }

  # Ensure that all provided CIDR blocks are valid.
  validation {
    condition = alltrue([
      for config in values(var.subnet_config) :
      can(cidrnetmask(config.cidr_block))
    ])

    error_message = "At least one of the provided CIDR blocks is not valid."
  }
}

variable "ec2_instance_config_list" {
  type = list(object({
    instance_type = string
    ami           = string
    subnet_name   = optional(string, "default")
  }))

  default = []

  # Ensure that only t2.micro is used.
  validation {
    condition = alltrue([
      for config in var.ec2_instance_config_list :
      contains(["t2.micro"], config.instance_type)
    ])

    error_message = "Only t2.micro instances are allowed."
  }

  # Ensure that only ubuntu and nginx images are used.
  validation {
    condition = alltrue([
      for config in var.ec2_instance_config_list :
      contains(["nginx", "ubuntu"], config.ami)
    ])

    error_message = <<-EOT
      At least one of the provided "ami" values is not supported.
      Supported "ami" values: "ubuntu", "nginx".
    EOT
  }
}

variable "ec2_instance_config_map" {
  type = map(object({
    instance_type = string
    ami           = string
    subnet_name   = optional(string, "default")
  }))

  default = {
    default = {
      instance_type = "t2.micro"
      ami           = "ubuntu"
    }
  }

  # Ensure that only t2.micro is used.
  validation {
    condition = alltrue([
      for config in values(var.ec2_instance_config_map) :
      contains(["t2.micro"], config.instance_type)
    ])

    error_message = "Only t2.micro instances are allowed."
  }

  # Ensure that only ubuntu and nginx images are used.
  validation {
    condition = alltrue([
      for config in values(var.ec2_instance_config_map) :
      contains(["nginx", "ubuntu"], config.ami)
    ])

    error_message = <<-EOT
      At least one of the provided "ami" values is not supported.
      Supported "ami" values: "ubuntu", "nginx".
    EOT
  }
}