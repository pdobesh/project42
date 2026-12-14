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

output "node_subnet_id" {
  description = "GitHub variable NODE_SUBNET_ID"
  value       = aws_subnet.public.id
}

output "node_security_group_id" {
  description = "GitHub variable NODE_SECURITY_GROUP_ID"
  value       = aws_security_group.node.id
}

output "gh_commands" {
  description = "Run these to store the outputs as repository variables (not secrets: ARNs are not sensitive)."
  value       = <<-EOT
    gh variable set AWS_REGION --body "${var.region}"
    gh variable set TF_STATE_BUCKET --body "${aws_s3_bucket.state.bucket}"
    gh variable set AWS_PLAN_ROLE_ARN --body "${aws_iam_role.plan.arn}"
    gh variable set AWS_APPLY_ROLE_ARN --body "${aws_iam_role.apply.arn}"
    gh variable set NODE_INSTANCE_PROFILE --body "${aws_iam_instance_profile.node.name}"
    gh variable set NODE_SUBNET_ID --body "${aws_subnet.public.id}"
    gh variable set NODE_SECURITY_GROUP_ID --body "${aws_security_group.node.id}"
  EOT
}
