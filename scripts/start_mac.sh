#!/bin/bash
set -e

REGION="us-east-1"
AZ="us-east-1a"

echo "Allocating Mac dedicated host..."
HOST_ID=$(aws ec2 allocate-hosts \
  --region $REGION \
  --availability-zone $AZ \
  --instance-type mac1.metal \
  --quantity 1 \
  --query 'HostIds[0]' \
  --output text)

echo "Host allocated: $HOST_ID"
echo $HOST_ID > .host_id

echo "Waiting for host to be available..."
aws ec2 wait host-available --region $REGION --host-ids $HOST_ID

echo "Getting latest macOS AMI..."
AMI_ID=$(aws ec2 describe-images \
  --region $REGION \
  --owners amazon \
  --filters "Name=name,Values=amzn-ec2-macos-*" "Name=architecture,Values=x86_64" \
  --query 'sort_by(Images, &CreationDate)[-1].ImageId' \
  --output text)

echo "Launching mac1.metal instance on host $HOST_ID..."
INSTANCE_ID=$(aws ec2 run-instances \
  --region $REGION \
  --image-id $AMI_ID \
  --instance-type mac1.metal \
  --placement "Tenancy=host,HostId=$HOST_ID" \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=iMessage-Mac}]' \
  --query 'Instances[0].InstanceId' \
  --output text)

echo "Instance launched: $INSTANCE_ID"
echo $INSTANCE_ID > .instance_id

echo "Waiting for instance to be running..."
aws ec2 wait instance-running --region $REGION --instance-ids $INSTANCE_ID

PUBLIC_IP=$(aws ec2 describe-instances \
  --region $REGION \
  --instance-ids $INSTANCE_ID \
  --query 'Reservations[0].Instances[0].PublicIpAddress' \
  --output text)

echo ""
echo "=== Mac Instance Ready ==="
echo "Host ID: $HOST_ID"
echo "Instance ID: $INSTANCE_ID"
echo "Public IP: $PUBLIC_IP"
echo ""
echo "Connect via VNC: vnc://$PUBLIC_IP"
echo "Default username: ec2-user"
echo ""
echo "Note: 24-hour minimum billing started"
