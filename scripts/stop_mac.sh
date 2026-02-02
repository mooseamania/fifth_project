#!/bin/bash
set -e

REGION="us-east-1"

if [ ! -f .instance_id ]; then
  echo "No instance found"
  exit 1
fi

INSTANCE_ID=$(cat .instance_id)
HOST_ID=$(cat .host_id)

echo "Terminating instance $INSTANCE_ID..."
aws ec2 terminate-instances --region $REGION --instance-ids $INSTANCE_ID

echo "Waiting for instance to terminate..."
aws ec2 wait instance-terminated --region $REGION --instance-ids $INSTANCE_ID

echo "Releasing host $HOST_ID..."
aws ec2 release-hosts --region $REGION --host-ids $HOST_ID

rm .instance_id .host_id

echo "Mac instance and host released"
echo "Note: You were billed for minimum 24 hours"
