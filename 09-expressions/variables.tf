variable "numbers_list" {
  type    = list(number)
  default = [1, 2, 3, 4, 5]
}

variable "numbers_map" {
  type = map(number)

  default = {
    first  = 1
    second = 2
    third  = 3
    fourth = 4
  }
}

variable "objects_list" {
  type = list(object({
    firstname = string
    lastname  = string
  }))

  default = [
    {
      firstname = "fname"
      lastname  = "lname"
    }
  ]
}

variable "users" {
  type = list(object({
    username = string
    role     = string
  }))

  default = [
    {
      username = "uname"
      role     = "role"
    }
  ]
}

variable "user_to_output" {
  type    = string
  default = "user_to_output"
}