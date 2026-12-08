#Project 7 - CD

##Overview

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
