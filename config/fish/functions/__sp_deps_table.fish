function __sp_deps_table -d "Dependency versions: name, GitHub repo, minimum, recommended, download tag"
	# the download tag is a template, VERSION is replaced with the version
	# "latest" means the newest release, pinned installs then use vVERSION
	printf '%s\n' \
		"ripgrep BurntSushi/ripgrep 15.2.0 16.0.0 VERSION" \
		"fzf junegunn/fzf 0.74 0.75.0 vVERSION" \
		"dool scottchiefbaker/dool 1.3.8 1.3.8 vVERSION" \
		"fresh sinelaw/fresh 0.5.11 0.5.11 vVERSION" \
		"bat sharkdp/bat 0.26.1 0.27.0 vVERSION" \
		"localsend-cli localsend/localsend 1.18.2 1.19.0 latest"
end
