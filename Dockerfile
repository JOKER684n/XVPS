FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-server sudo ca-certificates tzdata \
    curl wget git nano htop zip unzip python3 python3-pip \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /run/sshd \
    && sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config \
    && sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config

ENV SSH_USER=SONG_DEV
ENV SSH_PASSWORD=SONG-BguHCx1KIcfD8IXK-63

EXPOSE 22

CMD ["/bin/bash", "-c", "id \"$SSH_USER\" >/dev/null 2>&1 || useradd -m -s /bin/bash -G sudo \"$SSH_USER\"; echo \"$SSH_USER ALL=(ALL) NOPASSWD:ALL\" > /etc/sudoers.d/$SSH_USER; chmod 0440 /etc/sudoers.d/$SSH_USER; echo \"$SSH_USER:$SSH_PASSWORD\" | chpasswd; exec /usr/sbin/sshd -D"]
