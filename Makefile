.PHONY: build test lint install clean

build:
	go build -o bin/clock-pp-cli ./cmd/clock-pp-cli

test:
	go test ./...

lint:
	golangci-lint run

install:
	go install ./cmd/clock-pp-cli

clean:
	rm -rf bin/

build-mcp:
	go build -o bin/clock-pp-mcp ./cmd/clock-pp-mcp

install-mcp:
	go install ./cmd/clock-pp-mcp

build-all: build build-mcp
