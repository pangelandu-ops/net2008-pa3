
FROM python:3.12-slim

WORKDIR /app

COPY logsum.py .

RUN mkdir -p /out && chown -R nobody:nogroup /app /out

USER nobody

ENTRYPOINT ["python", "/app/logsum.py"]
