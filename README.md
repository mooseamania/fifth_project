# iMessage Sender on AWS Mac

Send iMessages via AWS mac1.metal instance with web GUI.

## Setup

### 1. Start Mac Instance
```bash
cd scripts
chmod +x start_mac.sh stop_mac.sh
./start_mac.sh
```

This allocates a dedicated host and launches mac1.metal (~$1.10/hour, 24hr minimum).

### 2. Configure iMessage on Mac
1. Connect via VNC to the public IP shown
2. Sign in with your Apple ID
3. Enable iMessage in Messages app
4. Install SSM agent (if not present):
```bash
sudo yum install -y amazon-ssm-agent
sudo systemctl enable amazon-ssm-agent
sudo systemctl start amazon-ssm-agent
```

### 3. Deploy Lambda & API Gateway
```bash
cd lambda
zip function.zip send_imessage.py
aws lambda create-function \
  --function-name SendiMessage \
  --runtime python3.11 \
  --role arn:aws:iam::ACCOUNT_ID:role/lambda-ssm-role \
  --handler send_imessage.lambda_handler \
  --zip-file fileb://function.zip \
  --environment Variables={INSTANCE_ID=YOUR_INSTANCE_ID}
```

Create API Gateway HTTP API pointing to this Lambda.

### 4. Deploy Web GUI
```bash
cd web
# Update API_URL in index.html with your API Gateway URL
aws s3 mb s3://imessage-sender-gui
aws s3 cp index.html s3://imessage-sender-gui/ --acl public-read
aws s3 website s3://imessage-sender-gui --index-document index.html
```

### 5. Stop Mac Instance (after 24 hours)
```bash
cd scripts
./stop_mac.sh
```

## Usage

Access the web GUI at your S3 bucket URL and send iMessages.

## Cost
- ~$26 per 24-hour period when running
- $0 when stopped (but must run for 24hr minimum each allocation)
