# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command local-commits

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
	test_util.git_init
	git commit --allow-empty -m 'Pushed commit'
	remote_dir="$BATS_TEST_TMPDIR/remote.git"
	git init --bare --initial-branch main "$remote_dir"
	git remote add origin "$remote_dir"
	git push -u origin main
	git commit --allow-empty -m 'Local commit'
}

@test "lists only commits not present on the upstream branch" {
	run git local-commits --format=%s
	assert_success
	assert_output 'Local commit'
}
