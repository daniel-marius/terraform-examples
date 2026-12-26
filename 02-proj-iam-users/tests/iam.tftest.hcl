mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

run "users_and_role_trust" {
  command = apply

  assert {
    condition     = toset(keys(aws_iam_user.users)) == toset(["john", "jane", "alice"])
    error_message = "The YAML users must become IAM users."
  }

  assert {
    condition = toset(one(one(data.aws_iam_policy_document.assume_role_policy["readonly"].statement).principals).identifiers) == toset([
      "arn:aws:iam::123456789012:user/alice",
      "arn:aws:iam::123456789012:user/john",
    ])
    error_message = "The readonly role must trust only its assigned users."
  }

  assert {
    condition = toset(one(one(data.aws_iam_policy_document.assume_role_policy["admin"].statement).principals).identifiers) == toset([
      "arn:aws:iam::123456789012:user/jane",
    ])
    error_message = "The admin role must trust only its assigned users."
  }

  assert {
    condition     = data.aws_iam_policy.managed_policies["AdministratorAccess"].arn == "arn:aws:iam::aws:policy/AdministratorAccess" && length(aws_iam_role_policy_attachment.role_policy_attachments) == 6
    error_message = "AWS managed policies must have valid ARNs and be attached to their roles."
  }
}