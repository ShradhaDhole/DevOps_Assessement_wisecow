FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends fortune-mod fortunes-min cowsay netcat-openbsd \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --uid 10001 --create-home wisecow

# cowsay and fortune are installed in /usr/games
ENV PATH="/usr/games:${PATH}"

WORKDIR /app
COPY --chown=10001:10001 --chmod=755 wisecow.sh .
# the script creates a named pipe in its working directory
RUN chown 10001:10001 /app

USER 10001
EXPOSE 4499
CMD ["./wisecow.sh"]