#!/bin/bash
set -ex  # Abort program in case of errors

# Set user name
AWS_USER="${user_name}"

# Generate a secure random password (16 characters, including symbols)
AWS_PASSWORD=$(tr -dc 'A-Za-z0-9!@#$%&_+=' < /dev/urandom | head -c 16)

echo "Starting user creation"

# Create IAM user
aws iam create-user --user-name "$AWS_USER"

# Create login profile with generated password
aws iam create-login-profile --user-name "$AWS_USER" --password "$AWS_PASSWORD"

# Attach AdministratorAccess policy
aws iam attach-user-policy --user-name "$AWS_USER" --policy-arn 'arn:aws:iam::aws:policy/AdministratorAccess'

# Get AWS account ID
ID=$(aws sts get-caller-identity --query Account --output text)

# Display login information
echo "SIGNIN URL:"
echo "https://$ID.signin.aws.amazon.com/console/"
echo "User: $AWS_USER"
echo "Password: $AWS_PASSWORD"
