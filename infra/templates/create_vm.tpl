#!/bin/bash

# Check if the region argument is provided
if [ -z "$1" ]; then
  echo "Usage: $0 <region>"
  exit 1
fi

REGION=$1
KEY_PAIR_NAME=$(mktemp MyKeyPair-XXXXXXXXXXX)

USER_DATA=$(base64 << EOF
#!/bin/bash
apt-get update -y
EOF
)

# Fetch the first public subnet (MapPublicIpOnLaunch == true)
SUBNET_ID=$(aws ec2 describe-subnets --region "$REGION" \
  --query 'Subnets[?MapPublicIpOnLaunch==`true`].[SubnetId]' \
  --output text | head -n 1)

# Get existing security group ID by name "allow_ssh"
SECURITY_GROUP=$(aws ec2 describe-security-groups \
  --filters Name=group-name,Values=allow_ssh \
  --region "$REGION" \
  --query 'SecurityGroups[0].GroupId' \
  --output text)

IMAGE_ID=$(aws ec2 describe-images --filters 'Name=name,Values=ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*' 'Name=owner-id,Values=099720109477' --query 'Images | sort_by(@, &CreationDate)[-1].ImageId' --region $REGION --output text)

# Creating key pair and saving it locally with a unique name
aws ec2 create-key-pair --key-name $KEY_PAIR_NAME --query 'KeyMaterial' --region $REGION --output text > ${KEY_PAIR_NAME}.pem
chmod 400 ${KEY_PAIR_NAME}.pem
cat ${KEY_PAIR_NAME}.pem

# Launch instance without IAM role first
INSTANCE_ID=$(aws ec2 run-instances \
  --image-id $IMAGE_ID \
  --instance-type t2.micro \
  --key-name $KEY_PAIR_NAME \
  --security-group-ids $SECURITY_GROUP \
  --subnet-id $SUBNET_ID \
  --count 1 \
  --region $REGION \
  --associate-public-ip-address \
  --user-data "$USER_DATA" \
  --query 'Instances[0].InstanceId' --output text)

# Add a Name tag to the EC2 instance
aws ec2 create-tags \
  --resources "$INSTANCE_ID" \
  --tags Key=Name,Value=i-am-bad-guy \
  --region "$REGION"

# Attach existing IAM instance profile with administrative permissions
sleep 5
aws ec2 associate-iam-instance-profile \
  --instance-id "$INSTANCE_ID" \
  --iam-instance-profile Name=EC2AdminProfile \
  --region "$REGION"

aws ec2 wait instance-running --instance-ids $INSTANCE_ID --region $REGION

PUBLIC_IP=$(aws ec2 describe-instances --instance-ids $INSTANCE_ID --region $REGION --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)

echo "[+] EC2 Instance 'i-am-bad-guy' created in $REGION with Public IP Address: $PUBLIC_IP"
