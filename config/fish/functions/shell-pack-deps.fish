function shell-pack-deps -d \
	"Perform various actions to manage dependencies"
	if test "$argv[1]" = "check" || test "$argv[1]" = ""
		set -l mode recommended
		if test -n "$argv[2]"
			if not contains -- "$argv[2]" minimum recommended
				echo "Invalid argument"
				return 2
			end
			set mode $argv[2]
		end
		if test -n "$argv[3]"
			if not __sp_deps_field "$argv[3]" repo >/dev/null
				echo "Invalid argument"
				return 2
			end
		end
		__sp_deps_check $mode $argv[3]
	else if test "$argv[1]" = "install"
		if test "$argv[2]" = "fzf"
			__sp_deps_install_fzf $argv[3] || echo "Failed with status $status"
		else if test "$argv[2]" = "ripgrep"
			__sp_deps_install_ripgrep $argv[3] || echo "Failed with status $status"
		else if test "$argv[2]" = "dool"
			__sp_deps_install_dool $argv[3] || echo "Failed with status $status"
		else if test "$argv[2]" = "fresh"
			__sp_deps_install_fresh $argv[3] || echo "Failed with status $status"
		else if test "$argv[2]" = "bat"
			__sp_deps_install_bat $argv[3] || echo "Failed with status $status"
		else if test "$argv[2]" = "localsend-cli"
			__sp_deps_install_localsend_cli $argv[3] || echo "Failed with status $status"
		else
			echo "Invalid argument"
			return 2
		end
	else if test "$argv[1]" = "minimum" || test "$argv[1]" = "recommended"
		__sp_deps_field "$argv[2]" $argv[1]
		or begin
			echo "unknown"
			return 1
		end
	else
		echo "Usage: shell-pack-deps [check [minimum|recommended] [pkg]|install|minimum|recommended]"
		echo "  check [mode] [pkg] - check if dependencies are up-to-date (mode defaults to recommended, pkg limits the check to one package)"
		echo "  install <pkg> [v]  - install <pkg> at version [v] (or recommended)"
		echo "  minimum <pkg>      - show minimum required version"
		echo "  recommended <pkg>  - show recommended version"
		return 1
	end
end

function __sp_deps_check -d \
	"Test if dependencies are up-to-date"
	if [ "$UPGRADE_SHELLPACK" = "no" ]
		echo "Upgrade functions disabled"
		return 1
	end
	
	# "minimum" or "recommended": which version the products are compared against
	set -l mode $argv[1]
	test -n "$mode"; or set mode recommended
	# optional package name: check only that one
	set -l only $argv[2]
	
	set __shp_outdated_deps ""
	
	if __sp_deps_selected "$only" ripgrep
		__sp_test_product_version "ripgrep" (shell-pack-deps $mode ripgrep) "rg --version"       "Run: shell-pack-deps install ripgrep "(shell-pack-deps recommended ripgrep)
	end
	if __sp_deps_selected "$only" fzf
		__sp_test_product_version "fzf"     (shell-pack-deps $mode fzf) "fzf --version"      "Run: shell-pack-deps install fzf "(shell-pack-deps recommended fzf)
	end
	if test -z "$only"
		__sp_test_product_version "fish"    "3.5.1"  "fish --version"     "Run: shell-pack-upgrade fish"
	end
	# skip dool if python3 is not present or outdated
	if __sp_deps_selected "$only" dool; and command -q python3; and __sp_test_product_version "python3" "3.6.0" "python3 --version"
		__sp_test_product_version "dool"    (shell-pack-deps $mode dool) "dool --version"       "Run: shell-pack-deps install dool "(shell-pack-deps recommended dool)
	end
	if __sp_deps_selected "$only" fresh
		__sp_test_product_version "fresh"   (shell-pack-deps $mode fresh) "fresh --version"    "Run: shell-pack-deps install fresh v"(shell-pack-deps recommended fresh)
	end
	if __sp_deps_selected "$only" bat
		__sp_test_product_version "bat"     (shell-pack-deps $mode bat)  "bat --version"     "Run: shell-pack-deps install bat "(shell-pack-deps recommended bat)
	end
	# localsend-cli is on-demand only, so it is checked only when named explicitly
	if test "$only" = localsend-cli
		if command -q localsend-cli
			__sp_test_product_version "localsend-cli" (shell-pack-deps $mode localsend-cli) "localsend-cli --version" "Run: shell-pack-deps install localsend-cli "(shell-pack-deps recommended localsend-cli)
		else
			echo "localsend-cli is not installed, it is installed on demand by running localsend-cli"
		end
	end
	
	if test "$__shp_outdated_deps" != ""
		echo "outdated: $__shp_outdated_deps"
	end
	
	shell-pack-prefs install
end
