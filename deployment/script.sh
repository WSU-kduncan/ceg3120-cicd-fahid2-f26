#!/bin/bash
docker stop cicd-rabab
docker rm cicd-rabab
docker pull rababaf/cicd:latest
docker run -d --name cicd-rabab -p 80:80 --restart unless-stopped rababaf/cicd:latest
