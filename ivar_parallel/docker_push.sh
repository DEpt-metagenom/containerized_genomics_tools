TOOL=ivar_parallel
DOCKER_USER=deptmetagenom
VERSION="1.0"
DOCKER_IMAGE=${DOCKER_USER}/${TOOL}:${VERSION}

# optional to clean up previous docker images:
# sudo docker rm -vf $(sudo docker ps -aq)
# sudo docker rmi -f $(sudo docker images -aq)
# sudo docker system prune -a

sudo docker build --network host -t ${TOOL} .

sudo docker tag ${TOOL} ${DOCKER_IMAGE}
sudo docker push ${DOCKER_IMAGE}