#!/bin/bash

# Script to run Lyra Docker container

echo "🚀 Starting Lyra Docker container..."

# Check if the image exists
if ! docker images | grep -q lyra; then
    echo "❌ Lyra Docker image not found. Please run ./setup.sh first."
    exit 1
fi

# Start the container with GPU support
docker-compose up -d

echo "✅ Lyra container is now running!"
echo ""
echo "To enter the container, run:"
echo "  docker-compose exec lyra /bin/bash"
echo ""
echo "Enter container now? [y/N]"
read -r response
case "$response" in
    [yY][eE][sS]|[yY])
        echo ""
        echo "Entering Lyra container..."
        docker-compose exec lyra /bin/bash
        ;;
    *)
        echo ""
        echo "To stop the container later, run:"
        echo "  docker-compose down"
        echo ""
        echo "Container logs:"
        echo "  docker-compose logs -f lyra"
        ;;
esac