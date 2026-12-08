# CEG3120 - Course Work

This repository contains Projects 6 and 7 for CEG 3120 at Wright State University. The projects are based on Continuous Integration and Continuous Deployment.

## Project 6 - Continuous Integration

[README-CI.md](README-CI.md)

The first project with CI emphasizes creating docker images, automating the process and pushing them images to Dockerhub using Github Actions. THe project also uses semantic versioning of git tags to automate the Github actions once a tag is triggered.

## Project 7 - Continuous Deployment

[README-CD.md](README-CD.md)

This project focuses on automating the deployment of Docker containers on an AWS EC2 instance using a bash script and Github Webhooks integration on the already created CI pipeline.

## Contents

- `web-content/` - HTML/CSS files for the website.
- `Dockerfile` - For building the Docker image.
- `.github/workflows/` - GitHub Actions containing workflow.
- `deployment/` - Folder containing bash script, hook definitions and the respective webhook services.
- `images/` - Screenshots and diagrams for both the projects.
