variable "name" {
  description = "The name of the EC2 instance"
  type        = string
  default     = "workshop"
}

variable "instance_type" {
  description = "The EC2 instance type"
  type        = string
  default     = "m8g.2xlarge"
}

variable "key_name" {
  description = "The name of the SSH key pair to use"
  type        = string
  default     = "workshop"
}

variable "root_volume_size" {
  description = "The size of the root volume in GB"
  type        = number
  default     = 100
}

variable "root_volume_type" {
  description = "The type of the root volume"
  type        = string
  default     = "gp3"
}
