#!/bin/bash

# Step 1: Check if there are any running or stopped containers
containers=$(docker ps -qa)
if [ -n "$containers" ]; then
    echo "Stopping all running containers..."
    docker stop $containers
    
    echo "Removing all stopped containers..."
    docker rm $containers
else
    echo "No containers to stop or remove."
fi

# Step 2: Build the Docker image
echo "Building the Docker image 'javawebapp'..."
docker build -t javawebapp .

# Step 3: Run the Docker container
echo "Running the Docker container from the 'javawebapp' image..."
docker run -d -p 8086:8080 javawebapp

# Final step: Confirm completion
echo "Docker container is running on port 8085."
