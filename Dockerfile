FROM debian:bullseye as builder
RUN apt-get update && apt-get install -y nginx apache2-utils curl unzip

# Download Loki binary
RUN curl -L -o /loki.zip https://github.com/grafana/loki/releases/download/v3.5.4/loki-linux-amd64.zip && \
    unzip /loki.zip -d / && \
    mv /loki-linux-amd64 /loki-bin && \
    chmod +x /loki-bin && \
    mkdir -p /etc/loki && \
    curl -L -o /etc/loki/local-config.yaml https://raw.githubusercontent.com/grafana/loki/v3.5.4/cmd/loki/loki-docker-config.yaml

FROM debian:bullseye

RUN apt-get update && apt-get install -y nginx apache2-utils

COPY --from=builder /etc/loki/local-config.yaml /etc/loki/local-config.yaml
COPY --from=builder /loki-bin /loki-bin
COPY --from=builder /etc/nginx /etc/nginx
COPY nginx.conf /etc/nginx/nginx.conf
COPY entrypoint.sh /entrypoint.sh
COPY loki.yaml /etc/loki/local-config.yaml

RUN chmod +x /entrypoint.sh

EXPOSE 8443

ENTRYPOINT ["/entrypoint.sh"]