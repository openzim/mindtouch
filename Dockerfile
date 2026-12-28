FROM node:22-alpine AS zimui

WORKDIR /src
COPY . /src
RUN cd zimui && yarn install --frozen-lockfile
RUN cd zimui && yarn build

FROM python:3.13-bookworm
LABEL org.opencontainers.image.source=https://github.com/openzim/mindtouch

# Install necessary packages
RUN apt-get update \
     && apt-get install -y --no-install-recommends \
     wget \
     unzip \
     ffmpeg \
     aria2 \
     && rm -rf /var/lib/apt/lists/* \
     && python -m pip install --no-cache-dir -U \
     pip

RUN mkdir -p /output
WORKDIR /output

# Copy pyproject.toml and its dependencies
COPY README.md /src/
COPY scraper/pyproject.toml scraper/openzim.toml /src/scraper/
COPY scraper/src/mindtouch2zim/__about__.py /src/scraper/src/mindtouch2zim/__about__.py

# Install Python dependencies
RUN pip install --no-cache-dir /src/scraper

# Copy code
COPY scraper/src /src/scraper/src

# Copy zimui build output
COPY --from=zimui /src/scraper/src/mindtouch2zim/zimui /src/scraper/src/mindtouch2zim/zimui

# Copy associated artifacts
COPY *.md LICENSE /src/

# Install + cleanup
RUN pip install --no-cache-dir /src/scraper \
 && rm -rf /src/scraper

ENV MINDTOUCH_OUTPUT=/output \
    MINDTOUCH_TMP=/tmp \
    MINDTOUCH_CONTACT_INFO=https://www.kiwix.org

CMD ["mindtouch2zim", "--help"]
