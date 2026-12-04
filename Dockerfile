# Use python-slim to have a smaller image
FROM python:3.13-slim
# Disable pyc files, stdout buffers, the pip cache and set jemalloc
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    LD_PRELOAD=libjemalloc.so.2
# Set working directory
WORKDIR /app
# Downloads the latest package index, get libjemalloc2, then delete the index
RUN apt-get update \
    && apt-get install --yes --no-install-recommends libjemalloc2 \
    && rm -rf /var/lib/apt/lists/*
# Install Rosetta's requirements
COPY requirements.txt .
RUN pip install -r requirements.txt
# Copy anything from build context to the work directory
COPY . .
# Create and set user in the Docker container
RUN useradd --create-home --shell /usr/sbin/nologin appuser \
    && chown -R appuser:appuser /app
USER appuser
#Run the bot
CMD ["python", "-O", "bot.py", "-r"]