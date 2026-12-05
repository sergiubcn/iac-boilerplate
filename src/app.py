import os
from functools import lru_cache
from uuid import uuid4

import boto3
from fastapi import FastAPI

app = FastAPI()

DYNAMODB_TABLE = os.getenv("DYNAMODB_TABLE", "app-storage")
AWS_REGION = os.getenv("AWS_REGION", "eu-north-1")
DYNAMODB_ENDPOINT_URL = os.getenv("DYNAMODB_ENDPOINT_URL")


@lru_cache
def get_table():
    return boto3.resource(
        "dynamodb",
        region_name=AWS_REGION,
        endpoint_url=DYNAMODB_ENDPOINT_URL,
    ).Table(DYNAMODB_TABLE)


@app.post("/message")
def write_message(message: str):
    item_id = uuid4().int % 10**38
    get_table().put_item(Item={"id": item_id, "value": message})
    return {"id": item_id, "message": message}