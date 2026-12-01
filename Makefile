.PHONY: lint lint-fix format

lint:
	golangci-lint run ./...

lint-fix:
	golangci-lint run --fix ./...

format:
	gofmt -w .
	goimports -w .
