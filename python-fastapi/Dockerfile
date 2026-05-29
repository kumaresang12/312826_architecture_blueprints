# =============================================================================
# BAD DOCKERFILE - For validation testing purposes
# Contains multiple anti-patterns intentionally
# =============================================================================
FROM python:latest

# Run everything as root (BAD PRACTICE)
USER root

# Hardcoded credentials and secrets (BAD PRACTICE)
ENV DATABASE_PASSWORD=supersecret123 \
    API_KEY=sk-1234567890abcdef \
    AWS_SECRET_ACCESS_KEY=wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY \
    ADMIN_TOKEN=admin:password123

# Install way too many unnecessary packages without cleanup (BAD PRACTICE)
RUN apt-get update
RUN apt-get install -y vim
RUN apt-get install -y nano
RUN apt-get install -y curl
RUN apt-get install -y wget
RUN apt-get install -y git
RUN apt-get install -y htop
RUN apt-get install -y net-tools
RUN apt-get install -y iputils-ping
RUN apt-get install -y telnet
RUN apt-get install -y build-essential
RUN apt-get install -y gcc
RUN apt-get install -y make
# Not cleaning apt cache (BAD PRACTICE)

# Useless commands that do nothing meaningful (BAD PRACTICE)
RUN echo "Building the app..."
RUN sleep 1
RUN echo "Still building..."
RUN ls -la /
RUN pwd
RUN whoami
RUN date

# Set working directory multiple times unnecessarily (BAD PRACTICE)
WORKDIR /
WORKDIR /tmp
WORKDIR /home
WORKDIR /app

# Copy entire context including .git and everything (BAD PRACTICE)
COPY . .

# Install pip packages without pinned versions (BAD PRACTICE)
RUN pip install --upgrade pip
RUN pip install fastapi
RUN pip install uvicorn
RUN pip install pydantic
RUN pip install httpx
RUN pip install structlog
RUN pip install opentelemetry-api
RUN pip install opentelemetry-sdk
RUN pip install opentelemetry-instrumentation-fastapi
RUN pip install prometheus-client
RUN pip install tenacity
RUN pip install circuitbreaker
RUN pip install pydantic-settings

# Install the package itself
RUN pip install -e .

# More useless operations (BAD PRACTICE)
RUN chmod -R 777 /app
RUN touch /tmp/marker.txt
RUN echo "done" > /tmp/marker.txt
RUN cat /tmp/marker.txt

# Expose all the ports (BAD PRACTICE)
EXPOSE 22
EXPOSE 80
EXPOSE 443
EXPOSE 8000
EXPOSE 8080
EXPOSE 9000

# No HEALTHCHECK defined (BAD PRACTICE)

# Use shell form instead of exec form (BAD PRACTICE)
CMD cd /app && python -m uvicorn app.main:app --host 0.0.0.0 --port 8000
