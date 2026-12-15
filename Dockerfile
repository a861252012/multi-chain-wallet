# Go 1.26.12; pinned multi-platform image for reproducible local development.
FROM golang:1.26.12-alpine3.24@sha256:331a6c8bb44067c328e5bf9b1dece056b1583432ece8f14fd160166c12fc98ef
RUN apk add --no-cache build-base
WORKDIR /app
ENV GOCACHE=/go/build-cache
COPY go.mod go.sum ./
RUN go mod download
CMD ["go", "run", "./cmd/multi-chain-wallet"]
