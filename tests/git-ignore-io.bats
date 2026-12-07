# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command ignore-io

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	rm -rf "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
	mkdir -p "$HOME" "$XDG_CACHE_HOME/git-extras" "$XDG_CONFIG_HOME"
	printf '%s\n' Global/Vim Python Java > "$XDG_CACHE_HOME/git-extras/gi_list"
	test_util.git_init

	mock_bin="$BATS_TEST_TMPDIR/mock-bin"
	mkdir -p "$mock_bin"
	cat > "$mock_bin/curl" <<-'EOF'
	#!/usr/bin/env bash
	case "${*: -1}" in
		*/Vim.gitignore) printf '%s\n' '# Vim' '*.swp' ;;
		*/Python.gitignore) printf '%s\n' '# Python' '__pycache__/' ;;
		*) exit 1 ;;
	esac
	EOF
	chmod +x "$mock_bin/curl"
	export PATH="$mock_bin:$PATH"
}

@test "replaces .gitignore with fetched templates" {
	printf '%s\n' old > .gitignore

	run git ignore-io --replace vim python
	assert_success
	refute [ -e .gitignore.tmp.* ]
	run cat .gitignore
	assert_line '# Vim'
	assert_line '*.swp'
	assert_line '# Python'
	assert_line '__pycache__/'
	refute_line old
}

@test "searches cached template names" {
	run git ignore-io --search ava
	assert_success
	assert_output Java
}
