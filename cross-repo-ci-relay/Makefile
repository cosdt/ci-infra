SHELL=/bin/bash -o pipefail

.PHONY: clean init backend-state plan apply apply-auto-approve tflint link-test-infra unlink-test-infra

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

plan:
	cd aws ; for account in ./*/ ; do \
		pushd $$account ; \
		for region in ./*/ ; do \
			pushd $$region ; \
			$(MAKE) plan || exit 1 ; \
			popd ; \
		done ; \
		popd ; \
	done

apply:
	cd aws ; for account in ./*/ ; do \
		pushd $$account ; \
		for region in ./*/ ; do \
			pushd $$region ; \
			$(MAKE) apply || exit 1 ; \
			popd ; \
		done ; \
		popd ; \
	done

apply-auto-approve:
	cd aws ; for account in ./*/ ; do \
		pushd $$account ; \
		for region in ./*/ ; do \
			pushd $$region ; \
			$(MAKE) apply-auto-approve || exit 1 ; \
			popd ; \
		done ; \
		popd ; \
	done

tflint:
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
