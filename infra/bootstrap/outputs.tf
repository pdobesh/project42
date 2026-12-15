output "state_bucket" {
  description = "GitHub secret TF_STATE_BUCKET (contains the account ID)"
  value       = aws_s3_bucket.state.bucket
}

output "region" {
  description = "GitHub variable AWS_REGION"
  value       = var.region
}

output "plan_role_arn" {
  description = "GitHub secret AWS_PLAN_ROLE_ARN (contains the account ID)"
  value       = aws_iam_role.plan.arn
}

output "apply_role_arn" {
  description = "GitHub secret AWS_APPLY_ROLE_ARN of the environment infra (contains the account ID)"
  value       = aws_iam_role.apply.arn
}

output "node_instance_profile" {
  description = "GitHub variable NODE_INSTANCE_PROFILE"
  value       = aws_iam_instance_profile.node.name
}

output "gh_commands" {
  description = "Run these to store the outputs in GitHub. Values with the account ID go to secrets, which the public logs mask."
  value       = <<-EOT
    gh secret set TF_STATE_BUCKET --body "${aws_s3_bucket.state.bucket}"
    gh secret set AWS_PLAN_ROLE_ARN --body "${aws_iam_role.plan.arn}"
    gh secret set AWS_APPLY_ROLE_ARN --env ${var.github_environment} --body "${aws_iam_role.apply.arn}"
    gh variable set AWS_REGION --body "${var.region}"
    gh variable set NODE_INSTANCE_PROFILE --body "${aws_iam_instance_profile.node.name}"
    gh variable set AWS_ENABLED --body "true"
  EOT
}
