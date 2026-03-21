echo "pihole" | docker secret create pihole_webpassword -

docker stack deploy --compose-file docker-compose.yml pihole

docker stack rm pihole



echo "pihole" > /share/Docker/pihole/pihole_webpassword
chmod 600 /share/Docker/pihole/pihole_webpassword
