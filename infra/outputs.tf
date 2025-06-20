#########
# Output Configuration

#output "script_url" {
#  value = "https://${aws_s3_object.script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.script.key}"
#}

## Output for VM creation script URL
#output "vm_script_url" {
#  value = "https://${aws_s3_object.vm_script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.vm_script.key}"
#}

# Local env file with both URLs
#resource "local_file" "variables" {
#  content = <<-EOF
#    #!/bin/bash
#    export SCRIPT_URL="https://${aws_s3_object.script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.script.key}"
#    export SCRIPT_URL_VM="https://${aws_s3_object.vm_script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.vm_script.key}"
#  EOF

#  filename = "${path.module}/outputs/variables.env"
#}


#########
# Output Configuration

# Output for general script URL
output "script_url" {
  value       = "https://${aws_s3_object.script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.script.key}"
  description = "Public URL to access the main script stored in S3"
}

# Output for VM creation script URL
output "vm_script_url" {
  value       = "https://${aws_s3_object.vm_script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.vm_script.key}"
  description = "Public URL to access the VM creation script stored in S3"
}

# Output for API Gateway URL with instructions
output "api_gateway_url" {
  value = <<EOT
API Gateway URL:
Please replace your APi GW URL in app/src/main/resources/templates/landing.html (line 83 const API_URL = ) with this address (/score shall stay in URL). This can be done just by running ./replace_url.sh script from root directory:

${aws_apigatewayv2_api.api.api_endpoint}
EOT

  description = "API endpoint for submitting game scores"
}

# Local .env file with only the script URLs
resource "local_file" "variables" {
  content = <<-EOF
    #!/bin/bash
    export SCRIPT_URL="https://${aws_s3_object.script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.script.key}"
    export SCRIPT_URL_VM="https://${aws_s3_object.vm_script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.vm_script.key}"
  EOF

  filename = "${path.module}/outputs/variables.env"
}

resource "local_file" "api_url_env" {
  content  = "API_URL=${aws_apigatewayv2_api.api.api_endpoint}"
  filename = "${path.module}/outputs/url.env"
}

