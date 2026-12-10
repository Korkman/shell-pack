function __sp_deps_download_info -a pkg wanted -d "Print the version and download tag to install <pkg>"
	set -l repo (__sp_deps_field "$pkg" repo); or return 1
	set -l tag_tpl (__sp_deps_field "$pkg" tag); or return 1
	# minimum only triggers checks, installing it means installing the default
	test "$wanted" = minimum; and set wanted ""
	# a tag template of "latest" has no fixed version: only the newest release is pulled
	set -l unpinned no
	test "$tag_tpl" = "latest"; and set unpinned yes
	set -l want_latest no
	test "$wanted" = "latest"; and set want_latest yes
	test "$unpinned" = yes; and test -z "$wanted"; and set want_latest yes
	set -l ver
	set -l tag

	if test "$want_latest" = yes
		echo "Looking up latest release tag ..." >&2
		set tag (dl -q "https://api.github.com/repos/$repo/releases/latest" | string match --regex '"tag_name":\s*"[^"]+"' | string replace --regex '.*"([^"]+)"$' '$1')
		test -n "$tag"; or begin
			echo "Could not determine latest release tag" >&2
			return 1
		end
		set ver (string replace --regex '^v' '' -- "$tag")
	else
		set ver (string replace --regex '^v' '' -- "$wanted")
		if test -z "$ver"
			set ver (__sp_deps_field "$pkg" recommended); or return 1
		end
		if test "$unpinned" = yes
			set tag "v$ver"
		else
			set tag (string replace --all 'VERSION' "$ver" -- "$tag_tpl")
		end
	end

	echo "$ver"
	echo "$tag"
end
