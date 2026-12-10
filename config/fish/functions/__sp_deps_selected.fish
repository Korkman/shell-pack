function __sp_deps_selected -a only pkg -d "Succeed if <pkg> is checked: all packages, or only the one named in <only>"
	test -z "$only"; or test "$only" = "$pkg"
end
