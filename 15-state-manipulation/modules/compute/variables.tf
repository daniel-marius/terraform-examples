variable "ami_id" {
  type        = string
  description = "The ID of the AMI to use for the EC2 instance."
  default     = "ami-id"
}

variable "instance_type" {
  type    = string
  default = "t2.micro"
}