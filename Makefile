.PHONY: up down reset status logs ports help

help:
	@echo "Local Infrastructure Management"
	@echo ""
	@echo "Usage:"
	@echo "  make up       - Deploy all services (MongoDB, PostgreSQL, Redis, MinIO, Mailpit, SigNoz)"
	@echo "  make down     - Stop and uninstall all services"
	@echo "  make reset    - Complete reset (delete namespace and all data)"
	@echo "  make status   - Check pod and service status with health checks"
	@echo "  make logs S=<service> - View logs for a service (mongo, postgres, redis, minio, mailpit, signoz)"
	@echo "  make ports    - Re-establish port-forwards"
	@echo ""
	@echo "Services will be available at:"
	@echo "  - MongoDB:      mongodb://localhost:27017"
	@echo "  - PostgreSQL:   postgresql://devuser:devpass@localhost:5432/devdb"
	@echo "  - Redis:        redis://localhost:6379"
	@echo "  - MinIO API:    http://localhost:9100"
	@echo "  - MinIO Console: http://localhost:9090 (user: root, pass: secretkey)"
	@echo "  - Mailpit UI:   http://localhost:8025"
	@echo "  - Mailpit SMTP: localhost:1025"
	@echo "  - SigNoz:       http://localhost:3301"

up:
	./scripts/up.sh

down:
	./scripts/down.sh

reset:
	./scripts/reset.sh

status:
	./scripts/status.sh

logs:
	@if [ -z "$(S)" ]; then \
		echo "Usage: make logs S=<service>"; \
		echo "Available services: mongo, postgres, redis, minio, mailpit, signoz"; \
	else \
		./scripts/logs.sh $(S); \
	fi

ports:
	./scripts/port-forward.sh
