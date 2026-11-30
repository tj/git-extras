# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command psykorebase
}

setup() {
	test_util.cd_test
	test_util.git_init
	git commit --allow-empty -m 'base'
	git checkout -b feature
	printf '%s\n' feature > feature.txt
	git add feature.txt
	git commit -m 'feature work'
	git checkout main
	printf '%s\n' main > main.txt
	git add main.txt
	git commit -m 'main work'
	git checkout feature
}

@test "psykorebase places feature work on the target with a merge commit" {
	run git psykorebase main
	assert_success

	run git branch --show-current
	assert_output 'feature'
	run git merge-base --is-ancestor main feature
	assert_success
	run git log -1 --format=%P
	assert_output --regexp '^[0-9a-f]+ [0-9a-f]+$'
}
