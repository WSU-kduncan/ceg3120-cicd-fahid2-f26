# Project 7 - CD

## Overview

The mission of this project is to automate the deployment by using a bash script and webhook workflow to remove and automatically build and upload a new docker container on the AWS EC2 instance. In project 6, the process of building and pushing images to dockerhub was automated but in this particular project, the process was made on the go whenever an image was made available. 

### CD Diagram

![CD Diagram](images/workflow.draw.io.webp)

This diagram demonstrates how pushing a new version tag triggers the Github Actiosn which in turn builds and pushes a new image to Dockerhub. Github also sends a payload to the webhook listener listenning on our EC2 instance on Port 9000. After validating the payload with the secret and upon completion of the workflow by the Github actions, it executes the bash script to put up a new container.

### WHat isn't working

My automated deployment is working. However, I was not able to include the negative test due to time constraint and my public ip was different from the IP allowed for testing in my security group. 

##Part 1 - Script a Refresh

### EC2 Instance
 Configuration Details

- Instance Name: FAHID-instance
- AMI: Amazon Linux 2023
- AMI ID: ami-0fef201115eefe936
- Architecture: x86_64
- Instance Type: t3.micro
- CPU: 2 vCPUs
- RAM: 1 GiB
- Volume Size: 8 GiB
- Recommended Volume Size: 30 GB
- Elastic IP: 3.225.123.224
- Security Group: FAHID-sg

Elastic Ip was assigned so github is abel to send webhook payloads to a consistent Ip address.

### Security Group Config

- Type: SSH
- Port: 22
- Source: 76.35.54.62/32

- Type: SSH
- Port: 22
- Source: 130.108.0.0/16

- Type: HTTP
- Port: 80
- Source: 0.0.0.0/0

- Type: Custom TCP
- Port: 9000
- Source: GitHub webhook IP ranges

- Type: Custom TCP
- Port: 9000
- Source: 76.35.54.62/32

I got the webhook ip ranges from `https://api.github.com/meta` as provided in the project materials


Additionally, the IP ranges that were added to port 9000 are as follows:


- 192.30.252.0/22
- 185.199.108.0/22
- 140.82.112.0/20
- 143.55.64.0/20
- 9.234.106.48/28
- 9.234.98.160/28
- 9.234.98.176/28

Port 22 allows to SSH into the instance from WSU and home. Port 80 i sthe web allowing anyone on the web to access the website. However, 9000 is only internal and is restricted to Github webhook ip range for testing purposes.

![Security Group Inbound Rules](images/inboundruleswebhook.png)


### Docker

To install docker on Amzn Linux 2023

```bash

sudo dnf install -y docker

```

The package manager installs the required dependencies

To start and enable it

```bash
sudo systemctl start docker
sudo systemctl enable docker
```
without sudo 

```bash
sudo usermod -aG docker ec2-user
```

verify installation: 

```bash
docker --version
docker ps
```
![Docker Installation](images/dockerps.webp)


### Testing EC2 instance

```bash
docker pull rababaf/cicd:latest
```

This command was used to pull the latest image from my dockerhub repo

```bash
docker run -d --name cicd-rabab -p 80:80 rababaf/cicd:latest
```

This command i used to create and run the container. To define it the `--name` flag assigns a name to the container and `-p 80:80` maps port 80 of instance to port 80 of container.

```bash
docker ps
curl http://localhost
```

I used the command above to verify the container was running.

![Docker Container Running](images/dockerpsrunning.png)

The website is accessible through the elastic ip and the current version of the website is 1.1 which was changed in later section.

http://3.225.123.224

![Website Running](images/websiterunning.png)


### Scripting 

Created bash script `script.sh` which ocntains the following functionality:

- Stops the existing contyainer
- Removes the existing container
- Pulls the latest docker image from hub
- Runs a new container

The container also runs in detached mode with `--restart unless-stopped`.

I made the script executable using 

```bash
chmod +x script.sh
```

```bash
docker ps
```
to check the container before the new image was pulled which contains the id associated. 

![Container Before Refresh](images/containerbefore.png)

This screenshot shows the container ID associated before executing the script. 


![Container After Refresh](images/containerafter.png)

This screenshot above shows the container ID after executing the script.


```bash
docker inspect --format '{{.HostConfig.RestartPolicy.Name}}' cicd-rabab
```

This command above was used to verify the script. 

![Restart Policy](images/restrartpolicy.png)



##Part 2 - Listen

### Install Webhook

I used adnanh's webhook to configure a listener on my instance. I downloaded the webhook with the following command:


```bash
wget https://github.com/adnanh/webhook/releases/download/2.8.3/webhook-linux-amd64.tar.gz
```

Then i extracted it using:

```bash
tar -xzf webhook-linux-amd64.tar.gz
```

After extracting it, I moved it to `/usr/local/bin` so the webhook command can be executed from any directory.


```bash
sudo mv webhook-linux-amd64/webhook /usr/local/bin/
```

To verify install:

```bash
webhook -version
which webhook
```

### Hook

I created a file called `hooks.json` in the home directory of my ec2 Instance. The hook id I named it to be `deploywebhook` and the command being executed is `/home/ec2-user/script.sh`

I also generated the secret using 

```bash
openssl rand -hex 32
```

The hook definition contains as follows:
 
- Parameter: X-Hub-Signature-256
- Required Value: Valid HMAC SHA-256 signature

- Parameter: action
- Required Value: completed

- Parameter: workflow_run.conclusion
- Required Value: success

- Parameter: workflow_run.name
- Required Value: Docker Project CI


I used an `and` condition in this regar as all four trigger rules must be fulfilled before the bash script is to be executed. This ensures that that after the specific workflow is complete, and the signature is valid, then the executable would run.

```bash
webhook -hooks hooks.json -verbose
```


![Webhook Definition Loaded](images/webhookload.png)

This above shows that the webhook was successfully loaded.

[Link to Hook Definition](deployment/hooks.json)


