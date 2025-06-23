#!/bin/bash

# Extract the region value from ../infra/var.tf
REGION=$(awk -F '"' '/variable "region"/ {getline; getline; print $2}' ./infra/var.tf)

if [ -z "$REGION" ]; then
  echo "Error: Could not extract region from ../infra/var.tf"
  exit 1
fi

# Find the default VPC ID in the region
VPC_ID=$(aws ec2 describe-vpcs \
  --region $REGION \
  --filters "Name=isDefault,Values=true" \
  --query "Vpcs[0].VpcId" \
  --output text)

if [[ "$VPC_ID" == "None" || -z "$VPC_ID" ]]; then
  echo "No default VPC found in $REGION."
  exit 0
fi

echo "Default VPC found: $VPC_ID. Deleting dependent resources..."

# Delete internet gateways
IGW_IDS=$(aws ec2 describe-internet-gateways \
  --region $REGION \
  --filters "Name=attachment.vpc-id,Values=$VPC_ID" \
  --query "InternetGateways[].InternetGatewayId" \
  --output text)

for IGW_ID in $IGW_IDS; do
  echo "Detaching and deleting Internet Gateway: $IGW_ID"
  aws ec2 detach-internet-gateway --region $REGION --internet-gateway-id $IGW_ID --vpc-id $VPC_ID
  aws ec2 delete-internet-gateway --region $REGION --internet-gateway-id $IGW_ID
done

# Delete subnets
SUBNET_IDS=$(aws ec2 describe-subnets \
  --region $REGION \
  --filters "Name=vpc-id,Values=$VPC_ID" \
  --query "Subnets[].SubnetId" \
  --output text)

for SUBNET_ID in $SUBNET_IDS; do
  echo "Deleting Subnet: $SUBNET_ID"
  aws ec2 delete-subnet --region $REGION --subnet-id $SUBNET_ID
done

# Delete route tables (skip the main one)
RTB_IDS=$(aws ec2 describe-route-tables \
  --region $REGION \
  --filters "Name=vpc-id,Values=$VPC_ID" \
  --query "RouteTables[?Associations[?Main==\`false\`]].RouteTableId[]" \
  --output text)

for RTB_ID in $RTB_IDS; do
  echo "Deleting Route Table: $RTB_ID"
  aws ec2 delete-route-table --region $REGION --route-table-id $RTB_ID
done

# Delete non-default security groups
SG_IDS=$(aws ec2 describe-security-groups \
  --region $REGION \
  --filters "Name=vpc-id,Values=$VPC_ID" \
  --query "SecurityGroups[?GroupName!='default'].GroupId" \
  --output text)

for SG_ID in $SG_IDS; do
  echo "Deleting Security Group: $SG_ID"
  aws ec2 delete-security-group --region $REGION --group-id $SG_ID
done

# Delete non-default network ACLs
ACL_IDS=$(aws ec2 describe-network-acls \
  --region $REGION \
  --filters "Name=vpc-id,Values=$VPC_ID" \
  --query "NetworkAcls[?IsDefault==\`false\`].NetworkAclId" \
  --output text)

for ACL_ID in $ACL_IDS; do
  echo "Deleting Network ACL: $ACL_ID"
  aws ec2 delete-network-acl --region $REGION --network-acl-id $ACL_ID
done

# Delete the default VPC
echo "Deleting VPC: $VPC_ID"
aws ec2 delete-vpc --region $REGION --vpc-id $VPC_ID

echo "✅ Default VPC $VPC_ID deleted successfully in region $REGION."
