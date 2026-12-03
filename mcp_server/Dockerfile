FROM python:3.12-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY server.py .

ENV PORT=8080
ENV FASTMCP_STATELESS_HTTP=true
ENV FASTMCP_JSON_RESPONSE=true
EXPOSE 8080
CMD ["python", "server.py"]
