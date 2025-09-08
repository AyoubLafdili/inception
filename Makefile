COMPOSE_PATH = srcs/docker-compose.yml

all: run

run: build
	@ docker compose -f $(COMPOSE_PATH) up

build:
	@ docker compose -f $(COMPOSE_PATH) build

clean:
	@ docker compose -f $(COMPOSE_PATH) down -v 
	@ docker rmi -f `docker images -aq`

fclean:
	@ docker system prune -f