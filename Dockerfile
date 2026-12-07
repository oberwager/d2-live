FROM golang:1.27-alpine@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280 AS builder

ARG VERSION=dev
WORKDIR /build

COPY go.mod go.sum* ./
RUN go mod download || true

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build -buildvcs=false -trimpath \
    -ldflags "-w -s -extldflags '-static' -X 'main.Version=${VERSION}'" \
    -o d2-live .

FROM scratch

COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
COPY --from=builder /build/d2-live /d2-live

USER 65534:65534

EXPOSE 8090

ENTRYPOINT ["/d2-live"]
