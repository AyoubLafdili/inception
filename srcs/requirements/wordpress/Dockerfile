FROM debian:oldstable

RUN << EOF 
    apt update
    apt install -y curl \
    mariadb-client \
    php8.2-fpm \
    php-mysql
    curl -o /usr/local/bin/wp \
    https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
    rm /etc/php/8.2/fpm/pool.d/*
    touch /run/php-fpm.pid
    chown www-data:www-data /run/php-fpm.pid
    chmod +x /usr/local/bin/wp
EOF

COPY --chmod=744 tools/* /usr/local/bin/

USER www-data

ENTRYPOINT ["/usr/local/bin/setup.sh"]