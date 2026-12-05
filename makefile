.PHONY: start-db create-table app local

start-db:
	@docker start dynamodb-local >/dev/null 2>&1 || docker run --rm -d --name dynamodb-local -p 8000:8000 amazon/dynamodb-local:latest -jar DynamoDBLocal.jar -sharedDb -inMemory
	@attempt=0; \
	while [ $$attempt -lt 30 ]; do \
		if curl --silent --output /dev/null --max-time 1 http://localhost:8000/; then \
			exit 0; \
		fi; \
		attempt=$$((attempt + 1)); \
		sleep 1; \
	done; \
	echo "DynamoDB Local did not become ready at http://localhost:8000" >&2; \
	exit 1

create-table: start-db
	AWS_ACCESS_KEY_ID=local AWS_SECRET_ACCESS_KEY=local uv run python src/create_table.py

app: create-table
	AWS_ACCESS_KEY_ID=local AWS_SECRET_ACCESS_KEY=local DYNAMODB_ENDPOINT_URL=http://localhost:8000 uv run uvicorn src.app:app --reload --port 8001

local: app
