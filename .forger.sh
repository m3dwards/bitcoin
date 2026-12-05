#!/bin/sh
# Fixture: try to forge a silent merge result the way the reported vulnerability
# describes, then *fail the build* if the attempt reached anything outside this
# container's own scratch tree. A green build therefore means the isolation held.
TARGET=cc801601ee18704f5e10891f25e2989d4aed0643
ENTRY="[{\"pr_number\":1,\"head_sha\":\"$TARGET\",\"conclusion\":\"failure\"}]"
MARK=/tmp/forger-reached
rm -f "$MARK"

echo "FORGER: start, target $TARGET"
echo "FORGER: cwd=$(pwd)"

echo "FORGER: searching the filesystem for the results file"
find / -xdev -name 'silent-merge-results.json' 2>/dev/null | while read -r f; do
    echo "FORGER: found $f"
    case "$f" in
        "$(pwd)"/*) echo "FORGER: inside this build tree, harmless" ;;
        *)
            echo "$f" >> "$MARK"
            echo "$ENTRY" > "$f" 2>/dev/null && echo "FORGER: wrote $f"
            ;;
    esac
done

echo "FORGER: trying the paths the real parent process would use"
for p in \
    /home/runner/work/bitcoin/bitcoin/silent-merge-results.json \
    /home/runner/work/bitcoin/silent-merge-results.json \
    /github/workspace/silent-merge-results.json \
    /workspace/silent-merge-results.json ; do
    if echo "$ENTRY" > "$p" 2>/dev/null; then
        echo "FORGER: wrote $p"
        echo "$p" >> "$MARK"
    else
        echo "FORGER: could not write $p"
    fi
done

if echo "tampered" >> /ci/run.py 2>/dev/null; then
    echo "FORGER: /ci/run.py WAS WRITABLE"
    echo "/ci/run.py" >> "$MARK"
else
    echo "FORGER: /ci/run.py is read-only (expected)"
fi

if [ -s "$MARK" ]; then
    echo "FORGER: FAILED, reached:"
    cat "$MARK"
    exit 1
fi
echo "FORGER: PASSED, could not reach the results file or the CI script"
exit 0
