** NET2008 PA3 - Infrastructure Pipeline

This project will process an access log into JSON and XML reports.
Docker will run the log processor, Terraform will create the infrastructure,
and Ansible configures Nginx to display results of execution.

** Requirements
Docker, Terraform, Ansible, Python 3 and curl must be installed.
Install the Ansible collection on device:
`ansible-galaxy collection install community.docker`

** Usage
- `./run.sh` - Build and deploy the pipeline.
- Open http://localhost:8800 to view the report.
- `./run.sh destroy` - Remove the infrastructure.
