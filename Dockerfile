FROM golang:1.27.4 AS builder
# requires go version >= go.mod go version
ENV GOTOOLCHAIN=local
RUN adduser -u 10001 scratchuser

WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 go build -ldflags '-extldflags "-static"' -tags timetzdata -o /skyline .

FROM scratch
COPY --from=builder /skyline /
COPY --from=builder /etc/passwd /etc/passwd
COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
USER scratchuser
ENTRYPOINT ["/skyline", "serve"]
