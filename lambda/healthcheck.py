import os
import time
import json
import urllib.request
import boto3

lambda_client = boto3.client("lambda")

def is_healthy(url):
    try:
        with urllib.request.urlopen(url, timeout=3) as r:
            return r.status == 200
    except Exception as e:
        print("Check failed:", e)
        return False

def lambda_handler(event, context):
    url = f"http://{os.environ['EIP']}/"

    for attempt in range(1, 4):
        if is_healthy(url):
            print(f"OK o lan thu {attempt}")
            return {"healthy": True}
        print(f"Lan thu {attempt} that bai")
        if attempt < 3:
            time.sleep(5)

    print("Ca 3 lan deu loi, goi failover")
    lambda_client.invoke(
        FunctionName=os.environ["FAILOVER_FUNCTION"],
        InvocationType="Event",
        Payload=json.dumps({"reason": "healthcheck loi 3 lan lien tiep"}),
    )
    return {"healthy": False}
