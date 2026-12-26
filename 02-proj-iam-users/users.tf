locals {
  users_from_yaml = yamldecode(file("${path.module}/user-roles.yaml"))
  # Map each user to the roles they may assume in the trust policies.
  users_map = {
    for user_config in local.users_from_yaml.users : user_config.username => user_config.roles
  }
}

# IAM users are persistent identities; role permissions are not attached to them directly.
resource "aws_iam_user" "users" {
  # checkov:skip=CKV_AWS_273:This example specifically teaches IAM users; production human access should use Identity Center.
  # checkov:skip=CKV2_AWS_22:This example specifically demonstrates console login profiles.
  for_each = toset(local.users_from_yaml.users[*].username)
  name     = each.value
}

resource "aws_iam_user_login_profile" "users" {
  for_each                = aws_iam_user.users
  user                    = each.value.name
  password_length         = 20
  password_reset_required = true

  # These creation-only settings cannot be read back from AWS after import.
  lifecycle {
    ignore_changes = [
      password_length,
      password_reset_required,
      pgp_key
    ]
  }
}