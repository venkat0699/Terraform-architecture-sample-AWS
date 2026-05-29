import json
import boto3
import psycopg2
import os
import logging

# Set up logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

s3 = boto3.client('s3')

def get_db_credentials(secret_name, region_name):
    """
    Retrieve database credentials from AWS Secrets Manager.
    """
    try:
        # Create a Secrets Manager client
        client = boto3.client('secretsmanager', region_name=region_name)
        
        # Retrieve the secret value
        get_secret_value_response = client.get_secret_value(SecretId=secret_name)
        
        # Parse and return the secret
        secret = get_secret_value_response['SecretString']
        return json.loads(secret)
    except Exception as e:
        logger.error(f"Error retrieving secret {secret_name}: {str(e)}")
        raise

def lambda_handler(event, context):
    try:
        # Get bucket and key from event
        bucket = event['Records'][0]['s3']['bucket']['name']
        key = event['Records'][0]['s3']['object']['key']
        
        logger.info(f"Processing file {key} from bucket {bucket}")
        
        # Read file from S3
        try:
            response = s3.get_object(Bucket=bucket, Key=key)
            json_content = response['Body'].read().decode('utf-8')
            logger.info("Successfully read file content from S3")
        except Exception as e:
            logger.error(f"Error reading from S3: {str(e)}")
            raise
        
        # Parse JSON
        try:
            config = json.loads(json_content)
            logger.info("Successfully parsed JSON content")
            
            # Extract actions from the ETL config
            actions = config.get("etl-config", {}).get("actions", [])
            
            if not actions or len(actions) == 0:
                logger.warning("No actions found in the configuration")
                return {
                    'statusCode': 200,
                    'body': 'No actions to process'
                }
                
            action_group = actions[0]  # Get the first action group
            logger.info(f"Found action types: {list(action_group.keys())}")
        except Exception as e:
            logger.error(f"Error parsing JSON structure: {str(e)}")
            raise
        
        # Retrieve database credentials from Secrets Manager
        secret_name = os.environ['SECRET_NAME']  # Set this environment variable in Lambda
        region_name = os.environ['AWS_REGION']   # Set this environment variable in Lambda
        db_credentials = get_db_credentials(secret_name, region_name)
        
        # Connect to PostgreSQL
        conn = None
        cursor = None
        try:
            conn = psycopg2.connect(
                host=db_credentials['host'],
                port=db_credentials.get('port', 5432),
                user=db_credentials['username'],
                password=db_credentials['password'],
                dbname=db_credentials['dbname']
            )
            logger.info("Successfully connected to database")
            
            cursor = conn.cursor()
            
            # Process INSERT operations
            insert_count = 0
            for insert_block in action_group.get("insert", []):
                for item in insert_block.get("items", []):
                    try:
                        # Extract values for insertion
                        values = [
                            item.get("data_version"),
                            item.get("retailer"),
                            item.get("channel"),
                            item.get("source_type"),
                            item.get("source_datasource"),
                            item.get("source_database"),
                            item.get("source_table_name"),
                            item.get("source_version"),
                            item.get("source_column_csv"),
                            item.get("source_filters"),
                            item.get("is_active"),
                            item.get("initial_etl_date"),
                            item.get("latest_etl_date"),
                            item.get("comment"),
                            item.get("template_version")
                        ]
                        
                        logger.info(f"Inserting values: {values}")
                            
                        query = """
                        CALL ddp_cfg.sp_insert_etl_configuration(
                            %s::varchar, %s::varchar, %s::varchar, %s::varchar,
                            %s::varchar, %s::varchar, %s::varchar, %s::varchar,
                            %s::varchar, %s::varchar, %s::boolean, %s::date,
                            %s::date, %s::varchar, %s::varchar
                        )
                        """
                        cursor.execute(query, values)
                        insert_count += 1
                        logger.info("Record inserted successfully")
                    except Exception as e:
                        logger.error(f"Error inserting record: {str(e)}")
                        conn.rollback()
                        raise
            
            logger.info(f"Completed {insert_count} insert operations")
            
            # Process UPDATE operations
            update_count = 0
            for update_block in action_group.get("update", []):
                for item in update_block.get("items", []):
                    try:
                        # Extract old values
                        old_data = item.get("old", {})
                        old_values = [
                            old_data.get("data_version"),
                            old_data.get("retailer"),
                            old_data.get("channel"),
                            old_data.get("source_type"),
                            old_data.get("source_datasource"),
                            old_data.get("source_database"),
                            old_data.get("source_table_name"),
                            old_data.get("source_version"),
                            old_data.get("source_column_csv"),
                            old_data.get("source_filters"),
                            old_data.get("is_active"),
                            old_data.get("initial_etl_date"),
                            old_data.get("latest_etl_date"),
                            old_data.get("comment"),
                            old_data.get("template_version")
                        ]
                        
                        # Extract new values
                        new_data = item.get("new", {})
                        new_values = [
                            new_data.get("data_version"),
                            new_data.get("retailer"),
                            new_data.get("channel"),
                            new_data.get("source_type"),
                            new_data.get("source_datasource"),
                            new_data.get("source_database"),
                            new_data.get("source_table_name"),
                            new_data.get("source_version"),
                            new_data.get("source_column_csv"),
                            new_data.get("source_filters"),
                            new_data.get("is_active"),
                            new_data.get("initial_etl_date"),
                            new_data.get("latest_etl_date"),
                            new_data.get("comment"),
                            new_data.get("template_version")
                        ]
                        
                        logger.info(f"Updating record with old values: {old_values}")
                        logger.info(f"Updating record with new values: {new_values}")
                        
                        # Combine all values for the stored procedure
                        all_values = old_values + new_values
                        
                        query = """
                        CALL ddp_cfg.sp_update_etl_configuration(
                            %s::varchar, %s::varchar, %s::varchar, %s::varchar,
                            %s::varchar, %s::varchar, %s::varchar, %s::varchar,
                            %s::varchar, %s::varchar, %
::contentReference[oaicite:0]{index=0}
