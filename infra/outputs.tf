#########
# Output Configuration


# Output for IAM user script URL
output "script_url" {
  value = "https://${aws_s3_object.script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.script.key}"
}

# Output for VM creation script URL
output "vm_script_url" {
  value = "https://${aws_s3_object.vm_script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.vm_script.key}"
}

# Local env file with both URLs
resource "local_file" "variables" {
  content = <<-EOF
    #!/bin/bash
    export SCRIPT_URL="https://${aws_s3_object.script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.script.key}"
    export SCRIPT_URL_VM="https://${aws_s3_object.vm_script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.vm_script.key}"
  EOF

  filename = "${path.module}/outputs/variables.env"
}
