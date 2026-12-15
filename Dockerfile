FROM alpine:3.20

RUN apk add --no-cache bash gawk jq curl coreutils tini

WORKDIR /app
COPY watch.sh /app/watch.sh
RUN chmod +x /app/watch.sh

# tini runs as PID 1 and reaps orphans; watch.sh is a bash pipeline that spawns
# curl/jq children, and anything reparented to PID 1 would stay a zombie.
ENTRYPOINT ["/sbin/tini", "--", "/app/watch.sh"]
