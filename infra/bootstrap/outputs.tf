output "state_bucket" {
  description = "GitHub variable TF_STATE_BUCKET"
  value       = aws_s3_bucket.state.bucket
}

output "region" {
  description = "GitHub variable AWS_REGION"
  value       = var.region
}

output "plan_role_arn" {
  description = "GitHub variable AWS_PLAN_ROLE_ARN"
  value       = aws_iam_role.plan.arn
}

output "apply_role_arn" {
  description = "GitHub variable AWS_APPLY_ROLE_ARN"
  value       = aws_iam_role.apply.arn
}

output "node_instance_profile" {
  description = "GitHub variable NODE_INSTANCE_PROFILE"
  value       = aws_iam_instance_profile.node.name
}

output "gh_commands" {
  description = "Run these to store the outputs as repository variables (not secrets: ARNs are not sensitive)."
  value       = <<-EOT
    gh variable set AWS_REGION --body "${var.region}"
    gh variable set TF_STATE_BUCKET --body "${aws_s3_bucket.state.bucket}"
    gh variable set AWS_PLAN_ROLE_ARN --body "${aws_iam_role.plan.arn}"
    gh variable set AWS_APPLY_ROLE_ARN --body "${aws_iam_role.apply.arn}"
    gh variable set NODE_INSTANCE_PROFILE --body "${aws_iam_instance_profile.node.name}"
  EOT
}
