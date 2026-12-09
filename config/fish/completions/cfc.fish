# Completion for the cfc function
# first positional argument, skipping options like -f; a lone dash is kept (stdin)
function __sp_complete_cfc_first_arg
    set -l tokens (commandline --current-process --cut-at-cursor --tokenize)
    for token in $tokens[2..-1]
        if test "$token" = "--"
            return 1
        else if test "$token" = "-"; or not string match -q -- '-*' "$token"
            echo "$token"
            return 0
        end
    end
    return 1
end

function __sp_complete_cfc_first_arg_is_dir
    set -l first (__sp_complete_cfc_first_arg)
    test -n "$first" && test -d "$first" && not __sp_complete_cfc_after_dashdash
end

function __sp_complete_cfc_first_arg_is_file
    set -l first (__sp_complete_cfc_first_arg)
    test -n "$first" && begin; test -f "$first"; or test "$first" = "-"; end && not __sp_complete_cfc_after_dashdash
end

function __sp_complete_cfc_no_arg_yet
    not __sp_complete_cfc_after_dashdash && not __sp_complete_cfc_first_arg >/dev/null
end

function __sp_complete_cfc_has_arg
    not __sp_complete_cfc_after_dashdash && __sp_complete_cfc_first_arg >/dev/null
end

# complete words typed before the cursor after "cfc", the word being completed is excluded
function __sp_complete_cfc_words
    set -l tokens (commandline --current-process --cut-at-cursor --tokenize)
    set -e tokens[1]
    test (count $tokens) -gt 0; and printf '%s\n' $tokens
end

function __sp_complete_cfc_after_dashdash
    contains -- -- (__sp_complete_cfc_words)
end

# all format names that cfc accepts as DEST
function __sp_complete_cfc_formats
    printf '%s\n' tar tar.gz taz tgz tar.xz txz tar.zst tzst tar.bz2 tb2 tbz tbz2 tz2 tar.lz4 tar.lz tar.lzma tlz tar.lzo tar.br tar.Z tZ taZ squashfs sqfs cpio cpio.gz cpio.zst cpio.bz2 cpio.xz cpio.lz cpio.lzma cpio.lzo cpio.lz4 cpio.br cpio.Z gz xz bz2 zst 7z zip lz4 lz lzma lzo br Z
end

# the format of DEST, the second positional argument (or the first one after "-" for stdin)
function __sp_complete_cfc_format
    set -l positionals
    set -l stdin_marker no
    for word in (__sp_complete_cfc_words)
        if test "$word" = "--"
            break
        else if test "$word" = "-"
            set stdin_marker yes
        else if not string match -q -- '-*' "$word"
            set -a positionals "$word"
        end
    end
    set -l dest
    if test (count $positionals) -ge 2
        set dest $positionals[2]
    else if test (count $positionals) -eq 1
        if test "$stdin_marker" = yes || not test -e "$positionals[1]"
            set dest $positionals[1]
        end
    end
    test -n "$dest"; or return 1
    set -l best
    for fmt in (__sp_complete_cfc_formats)
        if test "$dest" = "$fmt" || string match -q -- "*.$fmt" "$dest"
            if test -z "$best" || test (string length -- $fmt) -gt (string length -- $best)
                set best $fmt
            end
        end
    end
    test -n "$best"; and echo $best
end

# the compressor command that cfc runs for FORMAT, its COMPRESSOR_ARGS are passed to it
function __sp_complete_cfc_compressor -a fmt
    set -l base (string replace -r '^(tar|cpio)\.' '' -- $fmt)
    switch $base
        case gz taz tgz
            echo gzip
        case bz2 tb2 tbz tbz2 tz2
            echo bzip2
        case lz
            echo lzip
        case lzma tlz
            echo lzma
        case lzo
            echo lzop
        case xz txz
            echo xz
        case Z tZ taZ
            echo compress
        case lz4
            echo lz4
        case zst tzst
            echo zstd
        case br
            echo brotli
        case zip 7z
            echo $base
        case squashfs sqfs
            echo mksquashfs
        case cpio
            echo cpio
    end
end

# options of the compressor for the destination format, proxied from its own completions
function __sp_complete_cfc_compressor_options
    set -l fmt (__sp_complete_cfc_format)
    test -n "$fmt"; or return 0
    set -l comp (__sp_complete_cfc_compressor $fmt)
    test -n "$comp"; or return 0
    set -l passed
    set -l after_dashdash no
    for word in (__sp_complete_cfc_words)
        if test "$after_dashdash" = yes
            set -a passed $word
        else if test "$word" = "--"
            set after_dashdash yes
        end
    end
    set -l current (commandline --current-token)
    string match -q -- '-*' "$current"; or set current -
    set -l line (string join ' ' -- (string escape -- $comp $passed))" $current"
    # modes, output and info flags would break the archive cfc creates
    complete -C "$line" | string match -r '^-.*' | string match -v -r -- '^(-d|--decompress|-z|--compress|-t|--test|-l|--list|-c|--stdout|-o|--output|-h|--help|-V|--version|-L|--license)(\t|$)'
end

complete -c cfc -d 'Compressed file creation'
complete -c cfc -n '__sp_complete_cfc_no_arg_yet' -f -a "(printf '%s\\t%s\\n' - 'Read data from stdin')"
complete -c cfc -n '__sp_complete_cfc_has_arg' -f -a "(printf '%s\\t%s\\n' - 'Write data to stdout')"
complete -c cfc -n '__sp_complete_cfc_first_arg_is_dir' -f -a 'tar tar.gz taz tgz tar.xz txz tar.zst tzst tar.bz2 tb2 tbz tbz2 tz2 tar.lz4 tar.lz tar.lzma tlz tar.lzo tar.br tar.Z tZ taZ squashfs sqfs cpio cpio.gz cpio.zst cpio.bz2 cpio.xz cpio.lz cpio.lzma cpio.lzo cpio.lz4 cpio.br cpio.Z'
complete -c cfc -n '__sp_complete_cfc_first_arg_is_file' -f -a 'gz xz bz2 zst 7z zip lz4 lz lzma lzo br Z'
complete -c cfc -n '__sp_complete_cfc_after_dashdash' -f -a '(__sp_complete_cfc_compressor_options)'
complete -c cfc -s f -l force -n 'not __sp_complete_cfc_after_dashdash' -f -d 'Overwrite existing destination without asking'
