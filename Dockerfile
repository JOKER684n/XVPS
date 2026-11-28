FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC
ENV SSH_USER=SONG
ENV SSH_PASSWORD=SONGMD@2016

# =====================================
# SYSTEM UPDATE & BASIC TOOLS
# =====================================

RUN apt-get update && apt-get install -y --no-install-recommends \
    software-properties-common \
    ca-certificates \
    curl \
    wget \
    git \
    vim \
    nano \
    sudo \
    net-tools \
    iproute2 \
    iputils-ping \
    dnsutils \
    unzip \
    zip \
    tar \
    xz-utils \
    tzdata \
    ffmpeg \
    openssh-server \
    build-essential \
    pkg-config \
    libffi-dev \
    libssl-dev \
    && add-apt-repository ppa:deadsnakes/ppa -y \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
    python3.11 \
    python3.11-dev \
    python3.11-distutils \
    && rm -rf /var/lib/apt/lists/*

# =====================================
# PYTHON 3.11
# =====================================

RUN curl -fsSL https://bootstrap.pypa.io/get-pip.py | python3.11 \
    && python3.11 -m pip install --no-cache-dir --upgrade \
    pip setuptools wheel

# =====================================
# NODE.JS 22
# =====================================

RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y nodejs \
    && npm install -g npm@latest \
    && npm cache clean --force

# =====================================
# PYTHON PACKAGES
# =====================================

RUN python3.11 -m pip install --no-cache-dir \
    requests \
    aiohttp \
    aiosqlite \
    aiocron \
    telethon \
    mutagen \
    emoji \
    pytz \
    gtts \
    qrcode \
    fake_useragent \
    user_agent \
    hijri_converter \
    gpytranslate \
    watchdog \
    google-genai \
    mtranslate \
    g4f

# =====================================
# SSH CONFIGURATION
# =====================================

RUN mkdir -p /var/run/sshd \
    && ssh-keygen -A \
    && sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config \
    && sed -i 's/^#*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config \
    && sed -i 's/^#*PubkeyAuthentication.*/PubkeyAuthentication yes/' /etc/ssh/sshd_config \
    && echo "AllowUsers SONG" >> /etc/ssh/sshd_config \
    && echo "ClientAliveInterval 60" >> /etc/ssh/sshd_config \
    && echo "ClientAliveCountMax 3" >> /etc/ssh/sshd_config

# =====================================
# CREATE USER
# =====================================

RUN useradd -m -s /bin/bash SONG \
    && usermod -aG sudo SONG \
    && echo "SONG ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/SONG \
    && chmod 0440 /etc/sudoers.d/SONG

# =====================================
# WORKSPACE
# =====================================

RUN mkdir -p /home/SONG/projects \
    && chown -R SONG:SONG /home/SONG

WORKDIR /home/SONG

# =====================================
# CLONE PROJECT
# =====================================

RUN git clone https://github.com/2mrxe2/pro /opt/pro \
    || echo "Project clone skipped"

# =====================================
# ENVIRONMENT
# =====================================

ENV HOME=/home/SONG
ENV PYTHONUNBUFFERED=1

EXPOSE 22

# =====================================
# START SSH SERVER
# =====================================

CMD ["/bin/bash", "-c", "echo \"SONG:${SSH_PASSWORD}\" | chpasswd && exec /usr/sbin/sshd -D -e"]
