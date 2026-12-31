# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command guilt

	export HOME="$BATS_FILE_TMPDIR/home"
	export XDG_CACHE_HOME="$BATS_FILE_TMPDIR/cache"
	export XDG_CONFIG_HOME="$BATS_FILE_TMPDIR/config"
}

setup() {
	test_util.cd_test
	mkdir -p "$HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
	export TMPDIR="$BATS_TEST_TMPDIR/tmp"
	mkdir -p "$TMPDIR"
	test_util.git_init
	git config user.name Alice
	git config user.email alice@example.com
	printf '%s\n' alice > blame.txt
	git add blame.txt
	git commit -m 'Alice contribution'
	base_revision=$(git rev-parse HEAD)

	printf '%s\n' bob >> blame.txt
	git add blame.txt
	git commit --author='Bob <bob@example.com>' -m 'Bob contribution'
	final_revision=$(git rev-parse HEAD)
}

@test "reports the change in line ownership between revisions" {
	run git guilt "$base_revision" "$final_revision"
	assert_success
	assert_output --partial Bob
	assert_output --partial $'\033[00;32m+'
	refute_output --partial Alice
}

@test "fails for an invalid revision" {
	run git guilt does-not-exist HEAD
	assert_failure
	assert_output --partial "unknown revision"
}

@test "reports ownership changes in files with whitespace and literal path characters" {
	local -a paths=('space name.txt' $'line\nbreak.txt' $'tab\tname.txt' 'literal[bracket].txt' 'é.txt' '-leading.txt' 'back\slash.txt' ' leading.txt' 'trailing.txt ')
	local path
	for path in "${paths[@]}"; do
		printf '%s\n' alice > "$path"
	done
	# A glob expansion of literal[bracket].txt would match this unchanged file instead.
	printf '%s\n' alice > literalb.txt
	git add -- "${paths[@]}" literalb.txt
	git commit -m 'Alice files with special names'
	local before
	before=$(git rev-parse HEAD)

	for path in "${paths[@]}"; do
		printf '%s\n' bob >> "$path"
	done
	git add -- "${paths[@]}"
	git commit --author='Bob <bob@example.com>' -m 'Bob updates special names'
	local after
	after=$(git rev-parse HEAD)

	run git guilt "$before" "$after"
	assert_success
	assert_output "$(printf '%-29s \033[00;32m+++++++++\033[00m' Bob)"
}
