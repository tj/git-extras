# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command sync
}

setup() {
	test_util.cd_test
	mkdir local
	cd local
	test_util.git_init
	printf '%s\n' 'initial' > tracked.txt
	git add tracked.txt
	git commit -m "Initial commit"

	git init --bare --initial-branch main "$BATS_TEST_TMPDIR/remote.git"
	git remote add origin "$BATS_TEST_TMPDIR/remote.git"
	git push -u origin main

	git clone "$BATS_TEST_TMPDIR/remote.git" "$BATS_TEST_TMPDIR/updater"
	git -C "$BATS_TEST_TMPDIR/updater" config user.name "Name"
	git -C "$BATS_TEST_TMPDIR/updater" config user.email "name@example.com"
	printf '%s\n' 'from remote' > "$BATS_TEST_TMPDIR/updater/tracked.txt"
	git -C "$BATS_TEST_TMPDIR/updater" commit -am "Remote update"
	git -C "$BATS_TEST_TMPDIR/updater" push origin main

	printf '%s\n' 'local change' > tracked.txt
	printf '%s\n' 'keep me' > untracked.txt
}

assert_soft_force_sync() {
	local remote_head
	remote_head=$(git -C "$BATS_TEST_TMPDIR/updater" rev-parse HEAD)

	run git sync "$@" </dev/null
	assert_success

	run git rev-parse HEAD
	assert_output "$remote_head"

	run cat tracked.txt
	assert_output "from remote"

	run cat untracked.txt
	assert_output "keep me"
}

@test "soft force sync resets tracked files and preserves untracked files" {
	assert_soft_force_sync -f -s origin main
}

@test "sync -sf uses the configured upstream without prompting" {
	assert_soft_force_sync -sf
}

@test "sync -fs accepts an explicit remote and branch" {
	assert_soft_force_sync -fs origin main
}

@test "an unknown flag in a group does not force a sync" {
	run git sync -sfx origin main </dev/null
	assert_failure

	run cat tracked.txt
	assert_output "local change"

	run cat untracked.txt
	assert_output "keep me"
}
