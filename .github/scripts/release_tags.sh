#!/bin/sh
# release_tags.sh VERSION < existing-tags
#
# Prints the Docker tags a release of VERSION (X.Y.Z) gets, one per line: always X.Y.Z,
# then X.Y and latest each only when VERSION is the highest release (no "-" pre-release
# suffix) in that minor or overall. The existing git tags come on stdin (git tag -l); tags
# that are not X.Y.Z releases are ignored. So a hotfix to an older minor (2.0.23 after
# 2.1.2) moves only 2.0, never latest; an out-of-order tag (2.1.1 after 2.1.2) moves
# nothing; and a pre-release (2.1.3-rc.1) gets only its own tag.
# There is no major (X) tag: MTConnect-SmartSaw pins this image at X.Y and moves a saw to a
# new minor with ssUpgrade. Same rules as MTConnect-SmartAdapter's release_tags.sh.
set -eu

v=${1:?usage: release_tags.sh X.Y.Z < tags}
if ! echo "$v" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$'; then
	echo "release_tags.sh: $v is not X.Y.Z" >&2
	exit 1
fi
echo "$v"
case "$v" in *-*) exit 0 ;; esac
minor=${v%.*}

# releases already tagged, plus this one (its tag may not be in the list yet)
releases=$( (grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' || true; echo "$v") | sort -u -V)

highest() { # highest release starting with $1 ("" for all)
	echo "$releases" | grep -E "^${1}" | tail -n 1
}

[ "$(highest "$(echo "$minor" | sed 's/\./\\./g')\.")" = "$v" ] && echo "$minor"
[ "$(highest "")" = "$v" ] && echo latest
exit 0
