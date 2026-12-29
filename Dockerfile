# Build the Binary 

# FROM, WORKDIR, RUN, COPY, RUN, EXPOSE, CMD

FROM golang:alpine AS builder
WORKDIR /app
RUN apk add --no-cache git ca-certificates
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -o /app/gatus .

FROM scratch
WORKDIR /app
COPY --from=builder --chown=65532:65532 /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=builder --chown=65532:65532 /app/gatus /app/gatus
COPY --from=builder --chown=65532:65532 /app/config.yaml /config/config.yaml
ENV GATUS_CONFIG_PATH=/config/config.yaml
USER 65532:65532
EXPOSE 8080
CMD ["/app/gatus"]


