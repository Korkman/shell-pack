function __sp_deps_install_dool
	if ! command -q python3 || ! __sp_test_product_version "python3" "3.6.0" "python3 --version"
		echo "Python3 missing or < 3.6, skipping dool"
		return
	end
	
	echo "Project website: https://github.com/scottchiefbaker/dool"
	set -l info (__sp_deps_download_info dool "$argv[1]") || return 1
	set pversion $info[1]
	set tag $info[2]
	set url "https://github.com/scottchiefbaker/dool/archive/refs/tags/TAG.tar.gz"
	
	set initial_dir "$PWD"
	
	set dldir ~/.cache/shell-pack-downloads
	mkdir -p "$dldir" || return 2
	cd "$dldir" || return 2
	set url (string replace --all 'TAG' "$tag" -- "$url")
	set url (string replace --all 'VERSION' "$pversion" -- "$url")
	
	rm -f dool.tar.gz
	
	echo "Downloading $url ..."
	dl -q "$url" > dool.tar.gz || return 3
	
	cfd dool.tar.gz . || return 4
	
	echo "Installing to ""$__sp_dir""/bin/dool ..."
	cd "dool-""$pversion" || return 5
	rm -rf "$__sp_dir/bin/dool.d"
	mkdir -p "$__sp_dir/bin/dool.d"
	cp "dool" "$__sp_dir/bin/dool.d/dool" || return 51
	cp -a "plugins" "$__sp_dir/bin/dool.d/plugins" || return 52
	
	# NOTE: --groups-only not available in fish 3.3.1, which is the most up-to-date available in rockylinux 9.1
	set new_pversion (dool --version | string match --regex 'Dool [0-9]+\.[0-9]+\.[0-9]+' | string replace 'Dool ' '') || return 6
	
	echo "Installed version: $new_pversion"
	
	if ! string match "*$pversion*" -- "$new_pversion"
		echo "Unexpected result, please investigate"
		return 7
	end
	
	echo "Cleaning up ..."
	cd "$initial_dir"
	rm -f "$dldir/dool.tar.gz" || return 8
	rm -rf "$dldir/dool-""$pversion" || return 9
	
	echo "Complete"
end
