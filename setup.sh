#!/usr/bin/env bash
# Point the social-card meta tags at wherever you are hosting this.
#   ./setup.sh https://you.github.io/bytescope
set -euo pipefail
if [ $# -ne 1 ]; then
  echo "usage: $0 <site-url>    e.g. $0 https://you.github.io/bytescope" >&2
  exit 1
fi
URL="${1%/}"
if ! grep -q "__SITE_URL__" index.html; then
  echo "index.html has already been pointed at a site. Edit the og: and twitter: meta tags by hand to change it." >&2
  exit 1
fi
sed -i.bak "s|__SITE_URL__|${URL}|g" index.html
rm -f index.html.bak
echo "Set site URL to ${URL}"
echo "Card preview: https://cards-dev.twitter.com/validator"
