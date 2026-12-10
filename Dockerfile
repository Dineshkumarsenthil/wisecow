FROM ubuntu:22.04

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      cowsay fortune-mod fortunes-min netcat-openbsd && \
    rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/games:${PATH}"

RUN useradd -m app
WORKDIR /app
COPY wisecow.sh .
RUN chmod +x wisecow.sh && chown -R app:app /app
USER app

EXPOSE 4499
CMD ["./wisecow.sh"]