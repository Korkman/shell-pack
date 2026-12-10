function __sp_deps_install_localsend_cli -d "Install localsend-cli"
	echo "Project website: https://github.com/localsend/localsend"
	
	set -l tpl_arm_aarch64_apple_darwin "https://github.com/localsend/localsend/releases/download/TAG/LocalSend-CLI-VERSION-macos-arm-64.tar.gz"
	set -l tpl_x86_64_apple_darwin "https://github.com/localsend/localsend/releases/download/TAG/LocalSend-CLI-VERSION-macos-x86-64.tar.gz"
	set -l tpl_arm_aarch64_linux "https://github.com/localsend/localsend/releases/download/TAG/LocalSend-CLI-VERSION-linux-arm-64.tar.gz"
	set -l tpl_x86_64_linux "https://github.com/localsend/localsend/releases/download/TAG/LocalSend-CLI-VERSION-linux-x86-64.tar.gz"
	
	set -l initial_dir "$PWD"
	
	set -l uname_s (uname -s)
	set -l uname_m (uname -m)
	set -l url
	
	if test "$uname_m" = "x86_64"; or test "$uname_m" = "amd64"
		if test "$uname_s" = "Darwin"
			set url "$tpl_x86_64_apple_darwin"
		else if test "$uname_s" = "Linux"
			set url "$tpl_x86_64_linux"
		else
			echo "Unsupported OS: $uname_s"
			return 1
		end
	else if test "$uname_m" = "aarch64"; or test "$uname_m" = "arm64"
		if test "$uname_s" = "Darwin"
			set url "$tpl_arm_aarch64_apple_darwin"
		else if test "$uname_s" = "Linux"
			set url "$tpl_arm_aarch64_linux"
		else
			echo "Unsupported OS: $uname_s"
			return 1
		end
	else
		echo "No matching architecture found, please try downloading yourself"
		return 1
	end
	
	# version and tag: "latest" resolves to the newest release at install time
	set -l info (__sp_deps_download_info localsend-cli "$argv[1]") || return 1
	set -l pversion $info[1]
	set -l tag $info[2]

	set -l dldir ~/.cache/shell-pack-downloads
	mkdir -p "$dldir"; or return 2
	cd "$dldir"; or return 2
	set url (string replace --all 'TAG' "$tag" -- "$url")
	set url (string replace --all 'VERSION' "$pversion" -- "$url")
	set -l archive (string replace --regex -- '^.*/' '' "$url")
	
	rm -f "$archive"
	
	echo "Downloading $url ..."
	dl -q "$url" > "$archive"; or return 3
	
	cfd "$archive" .; or return 4
	
	echo "Installing to ""$__sp_dir""/bin/localsend-cli ..."
	rm -f "$__sp_dir/bin/localsend-cli"
	cp "localsend-cli" "$__sp_dir/bin/localsend-cli"; or return 5
	chmod +x "$__sp_dir/bin/localsend-cli"
	
	set -l new_pversion ("$__sp_dir/bin/localsend-cli" --version | string replace --regex -- '.* ([0-9\.]+).*' '$1'); or return 6
	
	echo "Installed version: $new_pversion"
	
	if not string match "*$pversion*" -- "$new_pversion"
		echo "Unexpected result, please investigate"
		return 7
	end
	
	echo "Cleaning up ..."
	cd "$initial_dir"
	rm -f "$dldir/$archive"
	rm -f "$dldir/localsend-cli"
	rm -f "$dldir/._localsend-cli"
	
	echo "Complete"
end
