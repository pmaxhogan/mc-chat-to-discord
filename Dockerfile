FROM alpine:3.20

RUN apk add --no-cache bash gawk jq curl coreutils

WORKDIR /app
COPY watch.sh /app/watch.sh
RUN chmod +x /app/watch.sh

ENTRYPOINT ["/app/watch.sh"]
