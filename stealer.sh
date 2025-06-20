#!/bin/bash

sudo apt update
sudo apt install -y jq
sudo apt install -y unzip curl
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

#!/bin/bash

REGION="us-east-2"

echo "🔍 Listing DynamoDB tables in region: $REGION..."

TABLES=$(aws dynamodb list-tables --region "$REGION" --query "TableNames[]" --output text 2>/dev/null)

if [ $? -ne 0 ]; then
  echo "❌ AWS CLI call failed. Is AWS CLI installed? Is the IAM role attached?"
  exit 1
fi

if [ -z "$TABLES" ]; then
  echo "⚠️  No DynamoDB tables found in region: $REGION"
  exit 0
fi

echo -e "\n✅ Found tables:"
for TABLE in $TABLES; do
  echo " - $TABLE"
done

echo -e "\n📦 Querying up to 10 items from each table:\n"

for TABLE in $TABLES; do
  echo "🔸 Table: $TABLE"
  aws dynamodb scan \
    --region "$REGION" \
    --table-name "$TABLE" \
    --limit 10 \
    --output json \
    | jq '.Items'
  echo -e "\n-----------------------------\n"
done
