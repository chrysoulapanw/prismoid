#!/bin/bash


# Check if the region argument is provided
if [ -z "$1" ]; then
  echo "Usage: $0 <region>"
  exit 1
fi

# Set the AWS region from the first argument
REGION=$1

# Generate a unique key pair name using mktemp
KEY_PAIR_NAME=$(mktemp MyKeyPair-XXXXXXXXXXX)

USER_DATA=$(base64 << EOF
#!/bin/bash
apt-get update -y
EOF
)


# Fetching AWS resource identifiers
SUBNET_ID=$(aws ec2 describe-subnets --query 'Subnets[0].SubnetId' --output text --region $REGION)
SECURITY_GROUP=$(aws ec2 describe-security-groups --query 'SecurityGroups[0].GroupId' --output text --region $REGION)
IMAGE_ID=$(aws ec2 describe-images --filters 'Name=name,Values=ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*' 'Name=owner-id,Values=099720109477' --query 'Images | sort_by(@, &CreationDate)[-1].ImageId' --region $REGION --output text)

# Creating key pair and saving it locally with a unique name
aws ec2 create-key-pair --key-name $KEY_PAIR_NAME --query 'KeyMaterial' --region $REGION --output text > ${KEY_PAIR_NAME}.pem
chmod 400 ${KEY_PAIR_NAME}.pem
cat ${KEY_PAIR_NAME}.pem

INSTANCE_ID=$(aws ec2 run-instances --image-id $IMAGE_ID --instance-type t2.micro --key-name $KEY_PAIR_NAME --security-group-ids $SECURITY_GROUP --subnet-id $SUBNET_ID --count 1 --region $REGION --associate-public-ip-address --user-data "$USER_DATA" --query 'Instances[0].InstanceId' --output text)

# Wait for the instance to be in a running state
aws ec2 wait instance-running --instance-ids $INSTANCE_ID --region $REGION

# Retrieve and print the public IP address
PUBLIC_IP=$(aws ec2 describe-instances --instance-ids $INSTANCE_ID --region $REGION --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)

echo "[+] EC2 Instance created in $REGION with Public IP Address: $PUBLIC_IP"
