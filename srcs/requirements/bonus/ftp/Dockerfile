FROM  debian:oldstable

RUN << EOF
    apt update && \
    apt install -y vsftpd 
    mkdir -p /var/run/vsftpd/empty
EOF

COPY conf/* /etc/
COPY --chmod=744 tools/* /usr/local/bin/

ENTRYPOINT ["/usr/local/bin/startup.sh"]