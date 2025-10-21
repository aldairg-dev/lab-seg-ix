FROM tleemcjr/metasploitable2

USER root

RUN set -eux; \
    export DEBIAN_FRONTEND=noninteractive; \
    apt-get update -y; \
    apt-get install -y --no-install-recommends \
        python \
        python-setuptools \
        wget \
        net-tools \
        procps \
        openssh-server \
        apache2 \
        vsftpd \
        samba \
        telnetd \
        nfs-kernel-server \
        rpcbind \
        mysql-server \
        postgresql || true; \
    wget https://bootstrap.pypa.io/pip/2.7/get-pip.py -O /tmp/get-pip.py || true; \
    python /tmp/get-pip.py || true; \
    pip install supervisor || easy_install supervisor || true; \
    mkdir -p /var/run/sshd /var/log/supervisor /var/log/apache2; \
    echo 'root:toor' | chpasswd; \
    sed -i 's/PermitRootLogin .*/PermitRootLogin yes/' /etc/ssh/sshd_config 2>/dev/null || true; \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config 2>/dev/null || true; \
    service ssh stop 2>/dev/null || true

# Copiar supervisord config y script de inicio
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 22 21 23 25 80 110 139 143 445 3306 5432 2049 111 6667 8009 8080

CMD ["/start.sh"]
