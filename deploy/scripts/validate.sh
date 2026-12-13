#!/bin/bash
# a non-zero exit fails the deployment and triggers rollback
for i in $(seq 1 30); do
if curl -fsS http://localhost:8000/health && curl -fsS -o /dev/null http://localhost/; then
    echo "Health checks passed"
    exit 0
fi
sleep 2
done
echo "Health checks failed"
exit 1