SHELL=/bin/bash -o pipefail

.PHONY: clean init backend-state plan apply apply-auto-approve tflint link-test-infra unlink-test-infra download-release-assets

venv/bin/pip: requirements.txt
	virtualenv venv
	venv/bin/pip install -r requirements.txt

.release-assets/VERSIONS: venv/bin/pip scripts/terrafile_lambdas.py Terrafile
	venv/bin/python scripts/terrafile_lambdas.py -t Terrafile -m .release-assets

download-release-assets: .release-assets/VERSIONS

clean:
	cd aws ; for account in ./*/ ; do \
		pushd $$account ; \
		for region in ./*/ ; do \
			pushd $$region ; \
			$(MAKE) clean || exit 1 ; \
			popd ; \
		done ; \
		popd ; \
	done
	$(RM) -rf .release-assets
	$(RM) -rf venv

init:
	cd aws ; for account in ./*/ ; do \
		pushd $$account ; \
		for region in ./*/ ; do \
			pushd $$region ; \
			$(MAKE) init || exit 1 ; \
			popd ; \
		done ; \
		popd ; \
	done

backend-state:
	cd aws ; for account in ./*/ ; do \
		pushd $$account ; \
		for region in ./*/ ; do \
			pushd $$region ; \
			$(MAKE) backend-state || exit 1 ; \
			popd ; \
		done ; \
		popd ; \
	done

plan: .release-assets/VERSIONS
	cd aws ; for account in ./*/ ; do \
		pushd $$account ; \
		for region in ./*/ ; do \
			pushd $$region ; \
			$(MAKE) plan || exit 1 ; \
			popd ; \
		done ; \
		popd ; \
	done

apply: .release-assets/VERSIONS
	cd aws ; for account in ./*/ ; do \
		pushd $$account ; \
		for region in ./*/ ; do \
			pushd $$region ; \
			$(MAKE) apply || exit 1 ; \
			popd ; \
		done ; \
		popd ; \
	done

apply-auto-approve: .release-assets/VERSIONS
	cd aws ; for account in ./*/ ; do \
		pushd $$account ; \
		for region in ./*/ ; do \
			pushd $$region ; \
			$(MAKE) apply-auto-approve || exit 1 ; \
			popd ; \
		done ; \
		popd ; \
	done

tflint: .release-assets/VERSIONS
	cd aws ; for account in ./*/ ; do \
		pushd $$account ; \
		for region in ./*/ ; do \
			pushd $$region ; \
			$(MAKE) tflint || exit 1 ; \
			popd ; \
		done ; \
		popd ; \
	done

link-test-infra:
	cd aws ; for account in ./*/ ; do \
		pushd $$account ; \
		for region in ./*/ ; do \
			pushd $$region ; \
			$(MAKE) link-test-infra || exit 1 ; \
			popd ; \
		done ; \
		popd ; \
	done

unlink-test-infra:
	cd aws ; for account in ./*/ ; do \
		pushd $$account ; \
		for region in ./*/ ; do \
			pushd $$region ; \
			$(MAKE) unlink-test-infra || exit 1 ; \
			popd ; \
		done ; \
		popd ; \
	done
