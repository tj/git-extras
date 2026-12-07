# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command pull-request
}

setup() {
	test_util.cd_test
	git init --bare "$BATS_TEST_TMPDIR/origin.git"
	test_util.git_init
	git commit --allow-empty -m 'base'
	git remote add origin "$BATS_TEST_TMPDIR/origin.git"
	git push -u origin main
	git checkout -b feature
	git commit --allow-empty -m 'feature'

	mkdir -p "$BATS_TEST_TMPDIR/bin"
	cat > "$BATS_TEST_TMPDIR/bin/curl" <<-'EOF'
		#!/usr/bin/env bash
		printf '%s\n' "$@" > "$BATS_TEST_TMPDIR/curl-args"
		while [[ $# -gt 0 ]]; do
			if [[ $1 == -d ]]; then
				printf '%s\n' "$2" > "$BATS_TEST_TMPDIR/request.json"
				break
			fi
			shift
		done
		EOF
	chmod +x "$BATS_TEST_TMPDIR/bin/curl"
	PATH="$BATS_TEST_TMPDIR/bin:$PATH"
	export BATS_TEST_TMPDIR
}

@test "pull-request pushes the branch and submits its prompt values" {
	run env GITHUB_TOKEN=test-token bash -c "printf 'A title\\nA body\\n\\n\\n' | git pull-request"
	assert_success

	run git rev-parse feature
	local_feature=$output
	run git --git-dir="$BATS_TEST_TMPDIR/origin.git" rev-parse feature
	assert_output "$local_feature"
	run grep -F '"title": "A title"' "$BATS_TEST_TMPDIR/request.json"
	assert_success
	run grep -F '"body": "A body"' "$BATS_TEST_TMPDIR/request.json"
	assert_success
	run grep -F '"head": "feature"' "$BATS_TEST_TMPDIR/request.json"
	assert_success
	run grep -F '"base": "main"' "$BATS_TEST_TMPDIR/request.json"
	assert_success
}
