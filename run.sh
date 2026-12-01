#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if [[ "${1:-}" == "destroy" ]]; then
    terraform -chdir=infra init
    terraform -chdir=infra destroy -auto-approve
    exit 0
fi

mkdir -p evidence

echo "Building Docker image"
docker build -t net2008-pa3:1.0 ./app

echo "Creating infrastructure"
terraform -chdir=infra init
terraform -chdir=infra apply -auto-approve -no-color | tee evidence/terraform_apply.txt

STUDENT_ID=$(terraform -chdir=infra output -raw student_id_last4)
REPORT_URL=$(terraform -chdir=infra output -raw report_url)

echo "Checking application container"
test "$(docker wait pa3-app)" = "0"

echo "Running Ansible"
ansible-playbook -i ansible/inventory.ini ansible/site.yml \
    -e "student_id_last4=$STUDENT_ID"

echo "Testing Ansible idempotency"
ANSIBLE_NOCOLOR=1 ansible-playbook -i ansible/inventory.ini ansible/site.yml \
    -e "student_id_last4=$STUDENT_ID" | tee evidence/ansible_run2.txt

grep -Eq 'changed=0[[:space:]]' evidence/ansible_run2.txt

echo "Checking report"
python3 tools/check_report.py "$REPORT_URL" | tee evidence/check_report.txt

curl -fsS "$REPORT_URL/summary.json" > evidence/summary.json

echo "Pipeline completed successfully"
echo "Report available at $REPORT_URL"
