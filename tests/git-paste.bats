# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command paste
}

setup() {
	test_util.cd_test
	test_util.git_init
	git commit --allow-empty -m 'initial'
	printf '%s\n' change > change.txt
	git add change.txt
	git commit -m 'useful change'

	mkdir -p "$BATS_TEST_TMPDIR/bin"
	cat > "$BATS_TEST_TMPDIR/bin/pastebinit" <<-'EOF'
		#!/usr/bin/env bash
		printf 'args: %s\n' "$*"
		cat > "$BATS_TEST_TMPDIR/paste"
		EOF
	chmod +x "$BATS_TEST_TMPDIR/bin/pastebinit"
	PATH="$BATS_TEST_TMPDIR/bin:$PATH"
	export BATS_TEST_TMPDIR
}

@test "paste sends format-patch output as a diff" {
	run git paste -1
	assert_success
	assert_output 'args: -f diff'
	run grep -F 'Subject: [PATCH] useful change' "$BATS_TEST_TMPDIR/paste"
	assert_success
}
