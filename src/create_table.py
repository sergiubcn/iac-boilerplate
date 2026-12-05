import time

import boto3
from botocore.exceptions import EndpointConnectionError, HTTPClientError

TABLE_NAME = "app-storage"

client = boto3.client(
    "dynamodb",
    region_name="eu-north-1",
    endpoint_url="http://localhost:8000",
)


def call_with_connection_retries(operation, **kwargs):
    for attempt in range(5):
        try:
            return operation(**kwargs)
        except (EndpointConnectionError, HTTPClientError):
            if attempt == 4:
                raise
            time.sleep(1)


try:
    call_with_connection_retries(client.describe_table, TableName=TABLE_NAME)
except client.exceptions.ResourceNotFoundException:
    try:
        call_with_connection_retries(
            client.create_table,
            TableName=TABLE_NAME,
            KeySchema=[{"AttributeName": "id", "KeyType": "HASH"}],
            AttributeDefinitions=[{"AttributeName": "id", "AttributeType": "N"}],
            ProvisionedThroughput={"ReadCapacityUnits": 1, "WriteCapacityUnits": 1},
        )
    except client.exceptions.ResourceInUseException:
        pass

call_with_connection_retries(
    client.get_waiter("table_exists").wait,
    TableName=TABLE_NAME,
)
