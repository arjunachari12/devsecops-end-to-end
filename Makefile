.PHONY: semgrep gitleaks snyk checkov conftest tfinit tffmt tfvalidate

semgrep:
	semgrep --config .semgrep.yml

gitleaks:
	gitleaks detect --source .

snyk:
	snyk test --file=app/requirements.txt

checkov:
	checkov -d terraform/

conftest:
	conftest test k8s/deployment.yaml -p policies/conftest

tfinit:
	cd terraform && terraform init

tffmt:
	cd terraform && terraform fmt -check -recursive

tfvalidate:
	cd terraform && terraform validate
