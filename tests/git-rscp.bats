# shellcheck shell=bash

source "$BATS_TEST_DIRNAME/test_util.sh"

setup_file() {
	test_util.setup_file
	test_util.install_command rscp
}

setup() {
	test_util.cd_test
	test_util.git_init
	git commit --allow-empty -m "Initial commit"

	mkdir -p "$BATS_TEST_TMPDIR/remote/templates" "$BATS_TEST_TMPDIR/stubs"
	printf '%s\n' 'remote content' > "$BATS_TEST_TMPDIR/remote/templates/page.txt"
	git remote add deploy "$BATS_TEST_TMPDIR/remote"

	cat > "$BATS_TEST_TMPDIR/stubs/rsync" <<'EOF'
#!/usr/bin/env bash
set -e
files_from=
source=
destination=
for argument in "$@"; do
	case "$argument" in
		--files-from=*) files_from=${argument#*=} ;;
		-*) ;;
		*)
			if [[ -z "$source" ]]; then
				source=$argument
			else
				destination=$argument
			fi
			;;
	esac
done
while IFS= read -r file; do
	[[ -z "$file" ]] && continue
	mkdir -p "$(dirname "${destination}${file}")"
	cp "${source}${file}" "${destination}${file}"
done < "$files_from"
EOF
	chmod +x "$BATS_TEST_TMPDIR/stubs/rsync"
	PATH="$BATS_TEST_TMPDIR/stubs:$PATH"
}

@test "copies a remote file into the working tree" {
	run git rscp deploy templates/page.txt
	assert_success
	assert_file_exists templates/page.txt

	run cat templates/page.txt
	assert_output "remote content"
}
