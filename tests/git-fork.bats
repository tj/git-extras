# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command fork

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"

	remote_dir="$BATS_TEST_TMPDIR/remote.git"
	source_dir="$BATS_TEST_TMPDIR/source"
	mock_bin="$BATS_TEST_TMPDIR/mock-bin"
	curl_log="$BATS_TEST_TMPDIR/curl.log"

	git init --initial-branch main "$source_dir"
	git -C "$source_dir" config user.name Name
	git -C "$source_dir" config user.email name@example.com
	git -C "$source_dir" commit --allow-empty -m 'Initial commit'
	git clone --bare --quiet "$source_dir" "$remote_dir"

	mkdir -p "$mock_bin"
	cat > "$mock_bin/curl" <<-'EOF'
	#!/usr/bin/env bash
	printf '%s\n' "$*" >> "$CURL_LOG"
	exit 0
	EOF
	cat > "$mock_bin/ssh" <<-'EOF'
	#!/usr/bin/env bash
	echo 'Permission denied' >&2
	exit 255
	EOF
	chmod +x "$mock_bin/curl" "$mock_bin/ssh"
	export PATH="$mock_bin:$PATH"
	export CURL_LOG="$curl_log"
	export GITHUB_TOKEN=test-token

	git config --global url."$remote_dir".insteadOf https://github.com/alice/project.git
	git config --global --add url."$remote_dir".insteadOf https://github.com/original/project.git
}

@test "creates a fork and clones it with the upstream remote" {
	run bash -c 'printf "alice\nn\n" | git fork "$1"' _ https://github.com/original/project
	assert_success
	assert [ -d project/.git ]

	run git -C project config --get remote.origin.url
	assert_output https://github.com/alice/project.git
	run git -C project config --get remote.upstream.url
	assert_output https://github.com/original/project.git
	run cat "$curl_log"
	assert_line -p 'api.github.com/repos/original/project/forks'
	assert_line -p '-X POST'
	assert_line -p '-u alice:test-token'
}
