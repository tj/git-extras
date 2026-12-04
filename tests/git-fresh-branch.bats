# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command fresh-branch
}

setup() {
	test_util.cd_test

	test_util.git_init
	printf '%s\n' 'a' > a.txt
	printf '%s\n' '.env' > .gitignore
	git add .
	git commit -m "Initial commit"
}

@test "starts an empty branch" {
	run git fresh-branch docs
	assert_success

	run git symbolic-ref --short HEAD
	assert_output "docs"
	[ ! -e a.txt ]
}

@test "keeps ignored files" {
	printf '%s\n' 'SECRET=1' > .env

	run git fresh-branch docs
	assert_success

	[ ! -e a.txt ]
	run cat .env
	assert_output "SECRET=1"
}
