SHELL=/bin/bash -o pipefail
PROHOME := $(realpath ../../..)
AWS_EXPORT_PROFILE ?= default
ifdef AWS_ACCESS_KEY_ID
AWS_EXPORT_CREDENTIALS = true
else
AWS_EXPORT_CREDENTIALS = eval "$$(aws configure export-credentials --profile $(AWS_EXPORT_PROFILE) --format env)" && unset AWS_PROFILE
endif
LOCK_TIMEOUT ?= 15m

REGION := $(notdir $(CURDIR))
ACCOUNT := $(notdir $(patsubst %/,%,$(dir $(CURDIR))))

ifneq ($(GITHUB_ACTIONS),true)
ifndef AWS_ACCESS_KEY_ID
export AWS_PROFILE ?= $(AWS_EXPORT_PROFILE)
endif
endif

.PHONY: all
all:
	echo "Please specify a target"
	exit 1

dyn_locals.tf:
	echo -e "locals {\n  # tflint-ignore: terraform_unused_declarations\n  aws_region = \"$(REGION)\"\n  # tflint-ignore: terraform_unused_declarations\n  aws_account_id = \"$(ACCOUNT)\"\n}\n" >dyn_locals.tf

backend.tf: backend-state.tf
	sed "s/#AWS_REGION/$(REGION)/g" <$(PROHOME)/modules/backend-file/backend.tf >backend.tf
	$(RM) terraform.tfstate

backend-state.tf: dyn_locals.tf
	sed "s/#AWS_REGION/$(REGION)/g" <$(PROHOME)/modules/backend-file/backend-state.tf >backend-state.tf
	$(AWS_EXPORT_CREDENTIALS) && tofu get -update
	$(AWS_EXPORT_CREDENTIALS) && tofu init -backend=false
	$(AWS_EXPORT_CREDENTIALS) && tofu plan -input=false -out=backend.plan -detailed-exitcode -target=module.backend-state -lock-timeout=$(LOCK_TIMEOUT) ; \
		ext_code=$$? ; \
		if [ $$ext_code -eq 2 ] ; then \
			echo "Backend state does not exist, creating" ; \
			tofu apply ${TERRAFORM_EXTRAS} backend.plan ; \
		elif [ $$ext_code -eq 0 ] ; then \
			echo "Backend state already exists" ; \
		else \
			echo "Unexpected exit code $$ext_code" ; \
			exit 1 ; \
		fi

.PHONY: init
init: dyn_locals.tf
	@if [ -f backend.tf ]; then \
		$(AWS_EXPORT_CREDENTIALS) && tofu init; \
	else \
		$(AWS_EXPORT_CREDENTIALS) && tofu init -backend=false; \
	fi

.PHONY: clean
clean:
	$(RM) -rf .terraform
	$(RM) .terraform.lock.hcl
	$(RM) backend-state.tf
	$(RM) backend.plan
	$(RM) backend.tf
	$(RM) dyn_locals.tf
	$(RM) terraform.tfstate
	$(RM) terraform.tfstate.backup

.PHONY: backend-state
backend-state:
	$(RM) backend.tf
	$(RM) backend-state.tf
	$(RM) backend.plan
	$(MAKE) backend.tf
	$(RM) backend-state.tf
	$(RM) backend.plan

.PHONY: migrate-state
migrate-state: backend-state
	$(AWS_EXPORT_CREDENTIALS) && tofu init -migrate-state -force-copy

.PHONY: detach-backend-state
detach-backend-state: init
	-$(AWS_EXPORT_CREDENTIALS) && tofu state rm module.backend-state.aws_s3_bucket_public_access_block.access_terraform_state[0]
	-$(AWS_EXPORT_CREDENTIALS) && tofu state rm module.backend-state.aws_s3_bucket_versioning.terraform_state[0]
	-$(AWS_EXPORT_CREDENTIALS) && tofu state rm module.backend-state.aws_s3_bucket.terraform_state[0]

.PHONY: plan
plan: init
	$(AWS_EXPORT_CREDENTIALS) && tofu plan -lock-timeout=$(LOCK_TIMEOUT) $(TERRAFORM_EXTRAS)

.PHONY: apply
apply: init
	$(AWS_EXPORT_CREDENTIALS) && tofu apply -lock-timeout=$(LOCK_TIMEOUT) ${TERRAFORM_EXTRAS}

.PHONY: apply-auto-approve
apply-auto-approve: init
	$(AWS_EXPORT_CREDENTIALS) && tofu apply -auto-approve -lock-timeout=$(LOCK_TIMEOUT) ${TERRAFORM_EXTRAS}

.PHONY: force-unlock
force-unlock:
	@if [ -z "$(LOCK_ID)" ]; then echo "LOCK_ID is required, for example: make force-unlock LOCK_ID=<lock-id>" && exit 1; fi
	$(AWS_EXPORT_CREDENTIALS) && tofu force-unlock -force $(LOCK_ID)

.PHONY: destroy
destroy: init
	echo "To make sure you want to run this, go to the Makefile and comment out the destroy target" ; exit 1

.PHONY: tflint
tflint: init
	$(AWS_EXPORT_CREDENTIALS) && tflint --init
	$(AWS_EXPORT_CREDENTIALS) && tflint --call-module-type=all --color --minimum-failure-severity=warning --recursive

.PHONY: link-test-infra
link-test-infra:
	@if [ -z "$${TEST_INFRA_DIR}" ]; then echo -e "\033[31mError: TEST_INFRA_DIR must be set to the path to your local test-infra repo\033[0m" && exit 1; fi
	@if [ ! -d "$${TEST_INFRA_DIR}/aws/lambda/cross_repo_ci_relay" ]; then echo -e "\033[31mError: expected Lambda source at $${TEST_INFRA_DIR}/aws/lambda/cross_repo_ci_relay\033[0m" && exit 1; fi
	cd "$${TEST_INFRA_DIR}/aws/lambda/cross_repo_ci_relay" && make prepare
	rm -f $(PROHOME)/assets/cross_repo_ci_webhook/deployment.zip
	rm -f $(PROHOME)/assets/cross_repo_ci_result/deployment.zip
	ln -s "$${TEST_INFRA_DIR}/aws/lambda/cross_repo_ci_relay/webhook/deployment.zip" $(PROHOME)/assets/cross_repo_ci_webhook/deployment.zip
	ln -s "$${TEST_INFRA_DIR}/aws/lambda/cross_repo_ci_relay/result/deployment.zip" $(PROHOME)/assets/cross_repo_ci_result/deployment.zip

.PHONY: unlink-test-infra
unlink-test-infra:
	rm -f $(PROHOME)/assets/cross_repo_ci_webhook/deployment.zip
	rm -f $(PROHOME)/assets/cross_repo_ci_result/deployment.zip
