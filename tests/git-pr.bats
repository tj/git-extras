# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command pr
}

setup() {
	test_util.cd_test
	git init --bare "$BATS_TEST_TMPDIR/origin.git"
	test_util.git_init
	printf '%s\n' base > file.txt
	git add file.txt
	git commit -m 'base'
	git remote add origin "$BATS_TEST_TMPDIR/origin.git"
	git push -u origin main

	git checkout -b proposed
	printf '%s\n' proposal >> file.txt
	git commit -am 'proposal'
	git push origin HEAD:refs/pull/42/head
	git checkout main
	git reset --hard HEAD
}

@test "pr fetches a pull request ref and configures its local branch" {
	run git pr 42
	assert_success

	run git branch --show-current
	assert_output 'pr/42'
	run git config branch.pr/42.merge
	assert_output 'refs/pull/42/head'
	run git config branch.pr/42.remote
	assert_output 'origin'
	run tail -n 1 file.txt
	assert_output 'proposal'
}

@test "pr clean removes local pull request branches" {
	git branch pr/42 proposed
	git branch pr/43 proposed

	run git pr clean
	assert_success

	run git for-each-ref --format='%(refname:short)' refs/heads/pr
	assert_output ''
}
