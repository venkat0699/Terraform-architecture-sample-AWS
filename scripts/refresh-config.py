import boto3
import json
import psycopg2
import os

def get_db_credentials(secret_name):
    client = boto3.client('secretsmanager')
    response = client.get_secret_value(SecretId=secret_name)
    
    secret_string = response['SecretString']
    secret = json.loads(secret_string)
    
    return secret  # Expecting keys: host, username, password, dbname, port

def lambda_handler(event, context):
    s3 = boto3.client('s3')
    
    # Parse bucket and object key from event
    record = event['Records'][0]
    bucket = record['s3']['bucket']['name']
    key = record['s3']['object']['key']

    # Download file from S3
    response = s3.get_object(Bucket=bucket, Key=key)
    file_content = response['Body'].read().decode('utf-8')
    config = json.loads(file_content)
    
    # Get DB creds from Secrets Manager
    secret_name = os.environ['SECRET_NAME']  # set this as Lambda environment variable
    creds = get_db_credentials(secret_name)
    
    conn = psycopg2.connect(
        host=creds['host'],
        port=creds.get('port', 5432),  # use default if not provided
        user=creds['username'],
        password=creds['password'],
        dbname=creds['dbname']
    )

    cursor = conn.cursor()
    
    items = config["refresh-config"]["actions"][0]["update"][0]["items"]
    for item in items:
        # First, get the refresh_config_id
        cursor.execute(
            """
            SELECT refresh_config_id 
            FROM ddp_cfg.dashboard_refresh_configuration
            WHERE retailer = %s AND channel = %s AND data_version = %s
            """,
            (item["retailer"], item["channel"], item["data_version"])
        )
        result = cursor.fetchone()
        if result:
            refresh_config_id = result[0]
            
            # Get the template_version if it exists, otherwise use None
            template_version = item.get("template_version", None)
            
            # Now call the stored procedure with the correct parameters
            cursor.execute(
                """
                CALL ddp_cfg.sp_update_dashboard_refresh_configuration(%s, %s, %s, %s, %s, %s, %s, %s)
                """,
                (
                    refresh_config_id,         # old_refresh_config_id
                    item["data_version"],      # old_data_version
                    item["retailer"],          # old_retailer
                    item["channel"],           # old_channel
                    item["is_refresh_paused"], # new_is_refresh_paused
                    item["refresh_paused_date"], # new_refresh_paused_date
                    item["comment"],           # new_comment
                    template_version           # new_template_version
                )
            )
        else:
            print(f"No matching record found for retailer={item['retailer']}, channel={item['channel']}, data_version={item['data_version']}")
    
    conn.commit()
    cursor.close()
    conn.close()
    
    return {
        'statusCode': 200,
        'body': 'Success'
    }
