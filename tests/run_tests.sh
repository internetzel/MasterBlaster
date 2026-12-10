#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
BIN_DIR="$SCRIPT_DIR/bin"
LOG_DIR="$BIN_DIR/logs"

WITH_APP=0
for arg in "$@"; do
	case "$arg" in
		--with-app) WITH_APP=1 ;;
		-h|--help)
			echo "Usage: $0 [--with-app]"
			echo "  --with-app   Also compile source/main.bmx to verify full app build."
			exit 0
			;;
		*)
			echo "Unknown option: $arg" >&2
			exit 2
			;;
	esac
done

find_bmk() {
	if [[ -n "${BMK:-}" && -x "$BMK" ]]; then
		echo "$BMK"
		return 0
	fi
	if command -v bmk >/dev/null 2>&1; then
		command -v bmk
		return 0
	fi
	for candidate in "$HOME/BlitzMax/bin/bmk" "/Applications/BlitzMax/bin/bmk" "/usr/local/BlitzMax/bin/bmk"; do
		if [[ -x "$candidate" ]]; then
			echo "$candidate"
			return 0
		fi
	done
	return 1
}

BMK_BIN="$(find_bmk || true)"
if [[ -z "$BMK_BIN" ]]; then
	echo "ERROR: BlitzMax 'bmk' compiler not found. Put 'bmk' in PATH or set BMK=/path/to/bmk." >&2
	exit 1
fi

ARCH_FLAG=()
if [[ -n "${BMK_ARCH:-}" ]]; then
	ARCH_FLAG=(-g "$BMK_ARCH")
else
	case "$(uname -m)" in
		x86_64|amd64) ARCH_FLAG=(-g x64) ;;
		arm64|aarch64) ARCH_FLAG=(-g arm64) ;;
	esac
fi

PIDS=()
cleanup() {
	for pid in "${PIDS[@]:-}"; do
		kill "$pid" >/dev/null 2>&1 || true
	done
}
trap cleanup EXIT

mkdir -p "$BIN_DIR" "$LOG_DIR"

echo "==> Checking source for shadowed loop locals"
if command -v python3 >/dev/null 2>&1; then
	python3 - "$ROOT_DIR" <<'PY'
import glob, os, re, sys
root = sys.argv[1]
errors = []
for path in sorted(glob.glob(os.path.join(root, "source", "*.bmx"))):
    with open(path, errors="ignore") as f:
        lines = f.readlines()
    stack = [{}]
    for lineno, line in enumerate(lines, 1):
        s = line.split("'")[0].strip()
        if not s:
            continue
        lo = s.lower()
        if lo.startswith("function ") or lo.startswith("method "):
            stack = [{}]
            continue
        if lo.startswith(("end function", "endfunction", "end method", "endmethod")):
            stack = [{}]
            continue
        if lo.startswith(("while ", "repeat", "for ")):
            stack.append({"_is_loop": True})
        elif lo.startswith(("wend", "until ", "forever", "next")):
            while len(stack) > 1 and not stack[-1].get("_is_loop"):
                stack.pop()
            if len(stack) > 1:
                stack.pop()
        if stack[-1].get("_is_loop"):
            m = re.match(r"(?i)^local\s+([a-z0-9_]+)\s*([#$%!]*)\s*=\s*(.*)", s)
            if m:
                var = m.group(1).lower()
                rhs = m.group(3).lower()
                if any(var in scope for scope in stack[:-1]) and re.search(r"\b" + re.escape(var) + r"\b", rhs):
                    errors.append(f"{path}:{lineno}: self-updating shadowed Local '{m.group(1)}': {s}")
            for m in re.finditer(r"(?i)\blocal\s+([a-z0-9_]+)", s):
                stack[-1][m.group(1).lower()] = lineno
        else:
            for m in re.finditer(r"(?i)\blocal\s+([a-z0-9_]+)", s):
                stack[-1][m.group(1).lower()] = lineno
if errors:
    for err in errors:
        print("FAIL:", err, file=sys.stderr)
    sys.exit(1)
print("PASS: no self-updating shadowed loop locals found")
PY
fi

# Compile sequentially to avoid BlitzMax build cache contention in shared workspaces
echo "==> Compiling test binaries"
(cd "$SCRIPT_DIR" && "$BMK_BIN" makeapp -t console -d "${ARCH_FLAG[@]}" -o "$BIN_DIR/test_netgame_transport" "$SCRIPT_DIR/test_netgame_transport.bmx")
(cd "$SCRIPT_DIR" && "$BMK_BIN" makeapp -t console -d "${ARCH_FLAG[@]}" -o "$BIN_DIR/test_protocol_and_shop" "$SCRIPT_DIR/test_protocol_and_shop.bmx")
(cd "$SCRIPT_DIR" && "$BMK_BIN" makeapp -t console -d "${ARCH_FLAG[@]}" -o "$BIN_DIR/test_engine_gameplay" "$SCRIPT_DIR/test_engine_gameplay.bmx")
(cd "$SCRIPT_DIR" && "$BMK_BIN" makeapp -t console -d "${ARCH_FLAG[@]}" -o "$BIN_DIR/test_network_real_handlers" "$SCRIPT_DIR/test_network_real_handlers.bmx")

echo "==> Running unit & gameplay engine tests"
"$BIN_DIR/test_netgame_transport" unit
"$BIN_DIR/test_protocol_and_shop" unit
"$BIN_DIR/test_engine_gameplay"
"$BIN_DIR/test_network_real_handlers" unit

echo "==> Running multi-peer transport integration test"
PIDS=()
"$BIN_DIR/test_netgame_transport" host > "$LOG_DIR/transport_host.log" 2>&1 &
H_PID=$!
PIDS+=("$H_PID")
"$BIN_DIR/test_netgame_transport" client1 > "$LOG_DIR/transport_c1.log" 2>&1 &
C1_PID=$!
PIDS+=("$C1_PID")
"$BIN_DIR/test_netgame_transport" client2 > "$LOG_DIR/transport_c2.log" 2>&1 &
C2_PID=$!
PIDS+=("$C2_PID")

FAIL_STATUS=0
for pid in "$H_PID" "$C1_PID" "$C2_PID"; do
	if ! wait "$pid"; then
		FAIL_STATUS=1
	fi
done
PIDS=()

cat "$LOG_DIR/transport_host.log"
cat "$LOG_DIR/transport_c1.log"
cat "$LOG_DIR/transport_c2.log"
if [[ $FAIL_STATUS -ne 0 ]]; then
	echo "FAIL: test_netgame_transport integration failed" >&2
	exit 1
fi

echo "==> Running protocol & shop flow integration test"
"$BIN_DIR/test_protocol_and_shop" host > "$LOG_DIR/shop_host.log" 2>&1 &
SH_PID=$!
PIDS+=("$SH_PID")
"$BIN_DIR/test_protocol_and_shop" joiner > "$LOG_DIR/shop_joiner.log" 2>&1 &
SJ_PID=$!
PIDS+=("$SJ_PID")

FAIL_STATUS=0
for pid in "$SH_PID" "$SJ_PID"; do
	if ! wait "$pid"; then
		FAIL_STATUS=1
	fi
done
PIDS=()

cat "$LOG_DIR/shop_host.log"
cat "$LOG_DIR/shop_joiner.log"
if [[ $FAIL_STATUS -ne 0 ]]; then
	echo "FAIL: test_protocol_and_shop integration failed" >&2
	exit 1
fi

echo "==> Running real-handler loopback integration test"
"$BIN_DIR/test_network_real_handlers" host > "$LOG_DIR/real_host.log" 2>&1 &
RH_PID=$!
PIDS+=("$RH_PID")
"$BIN_DIR/test_network_real_handlers" joiner > "$LOG_DIR/real_joiner.log" 2>&1 &
RJ_PID=$!
PIDS+=("$RJ_PID")

FAIL_STATUS=0
for pid in "$RH_PID" "$RJ_PID"; do
	if ! wait "$pid"; then
		FAIL_STATUS=1
	fi
done
PIDS=()

cat "$LOG_DIR/real_host.log"
cat "$LOG_DIR/real_joiner.log"
if [[ $FAIL_STATUS -ne 0 ]]; then
	echo "FAIL: test_network_real_handlers integration failed" >&2
	exit 1
fi

if [[ "$WITH_APP" -eq 1 ]]; then
	echo "==> Compiling main application"
	(cd "$ROOT_DIR" && "$BMK_BIN" makeapp -t gui -d "${ARCH_FLAG[@]}" -w -o "$BIN_DIR/main_check.exe" "$ROOT_DIR/source/main.bmx")
fi

echo "==> ALL TESTS PASSED"
