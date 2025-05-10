#########
# Output Configuration

output "script_url" {
  value = "https://${aws_s3_object.script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.script.key}"
}

resource "local_file" "variables" {
  content = <<-EOF
    #!/bin/bash
    export SCRIPT_URL="https://${aws_s3_object.script.bucket}.s3.${data.aws_region.current.name}.amazonaws.com/${aws_s3_object.script.key}"
  EOF
  filename = "${path.module}/outputs/variables.env"
}