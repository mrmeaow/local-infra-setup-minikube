# Step-by-Step Setup

1. Install Docker, kubectl, helm
2. Run cluster:  
   ./cluster/minikube/start.sh
3. Deploy stack:  
   make up
4. Open:  
   - MinIO: http://localhost:9101  
   - Mailpit: http://localhost:8025  
   - SigNoz: http://localhost:3333  
   - PostgreSQL: 5432  
   - MongoDB: 27017  
