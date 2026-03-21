echo "plex" | docker secret create plex_claim -

docker stack deploy --compose-file docker-compose.yml plex

docker stack rm plex



echo "plex" > /share/Docker/plex/plex_claim
chmod 600 /share/Docker/plex/plex_claim
