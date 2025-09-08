FROM debian:oldstable

RUN apt update && \
    apt install -y nginx

COPY src/* /var/www/html/

EXPOSE 80

ENTRYPOINT ["nginx"]