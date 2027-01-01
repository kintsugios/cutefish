#!/bin/bash
# Runs inside the build container: builds the packages of `versions` with our
# patches. A project whose commit, patches and dependencies are unchanged is
# taken from the store, so a change to the file manager doesn't compile Skia
# again.
#
# Usage: build-packages.sh <store>
#   <store>/built/<project>-<key>/*.deb   every build, by content
#   <store>/$OUTPUT/*.deb                 the current set
set -euo pipefail

STORE=$1
REPO=$(cd "$(dirname "$0")" && pwd)
WORK=/work
JOBS=${JOBS:-8}
# Not "output": the ISO of the main branch installs everything it finds there
OUTPUT=${OUTPUT:-output-desktop}
export DEBIAN_FRONTEND=noninteractive DEB_BUILD_OPTIONS="parallel=${JOBS} nocheck"
export GIT_AUTHOR_NAME=KintsugiOS GIT_AUTHOR_EMAIL=build@localhost
export GIT_COMMITTER_NAME=KintsugiOS GIT_COMMITTER_EMAIL=build@localhost

info() { echo >&2 "===]> $*"; }

# Of this run alone: the container of a cancelled run may still be working next to it
NEW="${STORE}/${OUTPUT}.new-$(hostname)"
find "${STORE}" -mindepth 1 -maxdepth 1 -name "${OUTPUT}.new*" -mmin +300 -exec rm -rf {} +

info "Installing the build tools..."
apt-get update -q >/dev/null
apt-get install -y -q --no-install-recommends devscripts equivs git ca-certificates curl unzip \
  python3 debhelper dpkg-dev rsync xz-utils file >/dev/null

mkdir -p "${WORK}" "${STORE}/built"
rm -rf "${NEW}" && mkdir -p "${NEW}"

NOW=$(date +%s)
BUILD=$(date -u -d "@${NOW}" +%Y%m%d%H%M%S)

checkout() {  # <project> <url> <commit>: the sources with our patches as one commit
  git init -q "${WORK}/$1"
  git -C "${WORK}/$1" fetch -q --depth 1 "$2" "$3"
  git -C "${WORK}/$1" checkout -q --detach FETCH_HEAD
  for patch in "${REPO}/patches/$1"/*.patch; do
    [ -e "${patch}" ] || continue
    info "  $(basename "${patch}")"
    git -C "${WORK}/$1" apply --index "${patch}"
  done
  # The version is this commit's date, then its hash. Dated like the upstream
  # commit, two builds with different patches would sort by hash, and apt would
  # take the newer one for a downgrade. Without patches too: dropping the last
  # one must not lead back to the upstream date.
  GIT_COMMITTER_DATE="@${NOW} +0000" \
    git -C "${WORK}/$1" commit -q --allow-empty --date="@${NOW} +0000" -m "KintsugiOS patches"
}

RELEASE="$(. /etc/os-release; echo "${VERSION_ID}")"
declare -A KEYS=()    # project -> key of its build
declare -A OWNER=()   # binary package -> project

project_key() {  # <project> <commit>: changes when the project or anything it is built from does
  local project=$1 commit=$2 packaging="${WORK}/packaging" package
  local control="${packaging}/debian/${project}/debian/control"
  for package in $(awk '$1 == "Package:" {print $2}' "${control}"); do OWNER[${package}]=${project}; done
  {
    echo "${RELEASE} ${project} ${commit}"
    cat "${REPO}/patches/${project}"/*.patch 2>/dev/null || true
    # Its own packaging only: a new dependency of one doesn't rebuild the others
    git -C "${packaging}" rev-parse "HEAD:debian/build.sh" "HEAD:debian/${project}"
    # The packages carry no ABI version: what is built against another one follows it
    for package in $(sed -n '/^Build-Depends/,/^[A-Z][A-Za-z-]*:/p' "${control}" | grep -oE '[a-z0-9][a-z0-9+.-]+' | sort -u); do
      [ -z "${OWNER[${package}]:-}" ] || [ "${OWNER[${package}]}" = "${project}" ] || echo "${package} ${KEYS[${OWNER[${package}]}]}"
    done
  } | sha256sum | cut -c1-16
}

# From descriptor 3: apt and debhelper would read the list from stdin
while read -r project url commit <&3; do
  [[ -z "${project}" || "${project}" == \#* ]] && continue
  if [ "${project}" = packaging ]; then
    info "${project} ${commit:0:7}"
    checkout "${project}" "${url}" "${commit}"
    continue
  fi
  # Not in a subshell alone: OWNER must be known to the projects after it
  project_key "${project}" "${commit}" >"${WORK}/key"
  key=$(<"${WORK}/key")
  KEYS[${project}]=${key}
  info "${project} ${commit:0:7} (${key})"
  built="${STORE}/built/${project}-${key}"
  if [ -d "${built}" ]; then
    info "  unchanged, from the store"
    apt-get install -y -q "${built}"/*.deb >/dev/null
  else
    if [ "${url}" = upstream ]; then
      # Zig is not in Ubuntu; the packaging pins it and checks its signature
      apt-get install -y -q --no-install-recommends minisign >/dev/null
      zig=$("${WORK}/packaging/debian/${project}/fetch-zig.sh" /opt)
      export PATH="${zig}:${PATH}"
    else
      checkout "${project}" "${url}" "${commit}"
    fi
    for fetch in "${WORK}/${project}"/scripts/fetch-*.sh; do
      [ ! -e "${fetch}" ] || { info "  $(basename "${fetch}")"; "${fetch}"; }
    done
    out="${WORK}/packaging/out/debian"
    rm -rf "${out}"
    "${WORK}/packaging/debian/build.sh" --install --snapshot --build "${BUILD}" "${project}"
    rm -rf "${built}.new-$(hostname)" && mkdir -p "${built}.new-$(hostname)"
    find "${out}" -maxdepth 1 -name '*.deb' ! -name '*-dbgsym_*' -exec cp -t "${built}.new-$(hostname)" {} +
    mv "${built}.new-$(hostname)" "${built}"
  fi
  # A static library for building, of no use on a computer
  [ "${url}" = upstream ] || cp "${built}"/*.deb "${NEW}/"
done 3<"${REPO}/versions"

info "Checking the programs..."
for program in filemanager disk-utility compositor dm session settings installer system-monitor preview calculator clock video-player terminal; do
  path=$(command -v "cutefish-${program}") || { echo >&2 "cutefish-${program} is missing"; exit 1; }
  if ldd "${path}" | grep "not found"; then exit 1; fi
done

# Without msgfmt they would be built in English only
for program in system-monitor preview calculator clock video-player terminal; do
  # Read from the package: the container's image installs no translations
  if ! dpkg-deb -c "${NEW}/cutefish-${program}"_*.deb | grep "/locale/de/LC_MESSAGES/cutefish-${program}.mo$" >/dev/null; then
    echo >&2 "cutefish-${program} has no German"; exit 1
  fi
done

# Cutefish's own service erases disks. Ours comes with the ISO and never does.
if dpkg -L cutefish-installer | grep -E "installer-service|dbus-1|systemd"; then
  echo >&2 "cutefish-installer brings its erasing service"; exit 1
fi

(cd "${NEW}" && sha256sum ./*.deb >SHA256SUMS)
# For the job: another branch may replace the set in the store at any time
rm -rf /result && cp -r "${NEW}" /result
chmod -R a+rX "${STORE}"
rm -rf "${STORE:?}/${OUTPUT}" && mv "${NEW}" "${STORE}/${OUTPUT}"
# Old builds are not needed for long
find "${STORE}/built" -mindepth 1 -maxdepth 1 -mtime +60 -exec rm -rf {} +
ls -l "${STORE}/${OUTPUT}"
