function __sp_deps_field -a pkg field -d "Print one field (repo, minimum, recommended, tag) of a dependency"
	set -l row (__sp_deps_table | string match -- "$pkg *")
	test -n "$row"; or return 1
	set -l fields (string split ' ' -- $row)
	switch "$field"
		case repo
			echo $fields[2]
		case minimum
			echo $fields[3]
		case recommended
			echo $fields[4]
		case tag
			echo $fields[5]
		case '*'
			return 1
	end
end
