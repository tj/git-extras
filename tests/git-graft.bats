# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command graft

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
	test_util.git_init
	git commit --allow-empty -m 'Initial commit'
	git checkout -b feature
	printf '%s\n' feature > feature.txt
	git add feature.txt
	git commit -m 'Add feature'
	git checkout main
}

@test "merges the source branch into the destination and deletes it" {
	run git graft feature main
	assert_success
	assert [ -f feature.txt ]

	run git symbolic-ref --short HEAD
	assert_output main
	run git branch --list feature
	assert_output ''
	run git rev-list --parents -1 HEAD
	assert_output --regexp '^[[:xdigit:]]+ [[:xdigit:]]+ [[:xdigit:]]+$'
}
