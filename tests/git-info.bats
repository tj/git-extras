# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command info

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
	export TERM=xterm
	test_util.git_init
	git commit --allow-empty -m 'Visible commit'
	git remote add origin "$BATS_TEST_TMPDIR/remote.git"
	git config git-extras.info.log "git log --max-count=1 --format=%s"
	git config git-extras.info.config-grep "printf 'CONFIG-MARKER\\n'"
}

@test "shows repository details and can hide configuration" {
	run git info --no-config
	assert_success
	assert_output --partial '## Remote URLs:'
	assert_output --partial 'remote.git (fetch)'
	assert_output --partial '## Local Branches:'
	assert_output --partial 'Visible commit'
	refute_output --partial 'CONFIG-MARKER'
}
