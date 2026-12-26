output "passwords" {
  # Sensitive hides the output in normal CLI output, not in Terraform state.
  sensitive = true
  value = {
    for user, user_login in aws_iam_user_login_profile.users : user => user_login.password
  }
}

output "policies" {
  value = local.role_policies_list
}

output "users" {
  value = local.users_from_yaml
}