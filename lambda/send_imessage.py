import json
import boto3
import os

ec2 = boto3.client('ec2')
ssm = boto3.client('ssm')

def lambda_handler(event, context):
    body = json.loads(event['body'])
    phone = body['phone']
    message = body['message']
    instance_id = os.environ['INSTANCE_ID']
    
    # Send command to Mac to send iMessage
    response = ssm.send_command(
        InstanceIds=[instance_id],
        DocumentName='AWS-RunShellScript',
        Parameters={
            'commands': [
                f'osascript -e \'tell application "Messages" to send "{message}" to buddy "{phone}"\''
            ]
        }
    )
    
    return {
        'statusCode': 200,
        'headers': {'Access-Control-Allow-Origin': '*'},
        'body': json.dumps({'status': 'sent', 'commandId': response['Command']['CommandId']})
    }
