#!/usr/bin/env bash
# Verificación de ContaRust. Uso:
#   scripts/verify.sh full     todo: formato, estática, secretos, guardas, clippy, pruebas, auditoría y compilación
#   scripts/verify.sh static   sin pruebas ni compilación, para cambios de solo documentos
#
# Turnos: como mucho dos verificaciones a la vez en esta PC, cada una con la mitad de los hilos. La espera no falla:
# dice quién tiene el turno. Los agentes la corren en segundo plano; el log queda en .verify/ y la última línea dice
# dónde corrió, sobre qué commit, si había cambios sin commit y la salida. Solo vale para integrar un verde completo
# en esta PC, sin VERIFY_SKIP, sobre la punta exacta y sin cambios sin commit.
# Un paso cuya herramienta o carpeta aún no existe sale como «no aplica» y no cuenta como falla.
set -uo pipefail

mode="${1:-full}"
[[ "${mode}" == "full" || "${mode}" == "static" ]] || {
	echo "uso: scripts/verify.sh full|static" >&2
	exit 64
}

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "${root}" || exit 70
mkdir -p .verify
log=".verify/$(date +%Y%m%d-%H%M%S)-${mode}-$$.log"
exec > >(tee -a "${log}") 2>&1

# Turno: dos lugares con flock; cada corrida usa la mitad de los hilos.
slots_dir="${XDG_CACHE_HOME:-${HOME}/.cache}/contarust-verify"
mkdir -p "${slots_dir}"
threads=$(($(nproc) / 2))
((threads < 1)) && threads=1
export CARGO_BUILD_JOBS="${threads}" NEXTEST_TEST_THREADS="${threads}"

slot=""
while [[ -z "${slot}" ]]; do
	for n in 1 2; do
		exec {fd}>"${slots_dir}/slot${n}.lock"
		if flock -n "${fd}"; then
			slot="${n}"
			echo "$$ ${mode} $(date +%H:%M:%S) ${root}" >"${slots_dir}/slot${n}.owner"
			break
		fi
		exec {fd}>&-
	done
	if [[ -z "${slot}" ]]; then
		echo "esperando turno; lo tienen: $(cat "${slots_dir}"/slot*.owner 2>/dev/null | tr '\n' ';')"
		sleep 20
	fi
done

children_cleanup() {
	pkill -P $$ >/dev/null 2>&1 || true
	rm -f "${slots_dir}/slot${slot}.owner"
}
trap children_cleanup EXIT INT TERM

failed=()
skip="${VERIFY_SKIP:-}"
step() {
	local name="$1"
	shift
	if [[ ",${skip}," == *",${name},"* ]]; then
		echo "== ${name}: saltado por VERIFY_SKIP"
		return
	fi
	echo "== ${name}"
	if "$@"; then
		echo "-- ${name}: ok"
	else
		echo "-- ${name}: FALLA"
		failed+=("${name}")
	fi
}
na() {
	echo "   no aplica: $1"
	return 0
}
has() { command -v "$1" >/dev/null 2>&1; }
cargo_ws() { [[ -f Cargo.toml ]]; }
node_ws() { [[ -f package.json && -d node_modules ]]; }

# --- Estática ---
# Las guardas de Claude Code solo existen en la copia del mantenedor; en la de un colaborador no aplican.
check_guards() { if [[ -x .claude/hooks/test-guards.sh ]]; then .claude/hooks/test-guards.sh; else na "sin guardas locales"; fi; }
check_config() {
	if [[ -f .claude/settings.json ]]; then
		python3 -I -m json.tool .claude/settings.json >/dev/null && python3 -I -m json.tool .claude/hooks/agent-relay.json >/dev/null
	else na "sin configuración local de Claude Code"; fi
}
check_private() {
	# Lo privado nunca entra a git: el plan, la metodología y los documentos internos (ver .gitignore).
	local tracked
	tracked="$(git ls-files --cached --others --exclude-standard plan CLAUDE.md CLAUDE.local.md .claude docs | grep -v '^docs/user/' || true)"
	[[ -z "${tracked}" ]] || {
		echo "${tracked}"
		return 1
	}
}
check_shell() { if has shellcheck; then shellcheck -S warning .claude/hooks/*.sh scripts/*.sh; else na "shellcheck"; fi; }
check_secrets() { if has gitleaks; then gitleaks git --no-banner --redact . 2>/dev/null || gitleaks dir --no-banner --redact . ; else na "gitleaks"; fi; }
check_typos() { if has typos; then typos crates apps web 2>/dev/null; else na "typos"; fi; }
check_rust_fmt() { if cargo_ws; then cargo fmt --all --check; else na "sin workspace de Cargo"; fi; }
check_web_lint() { if node_ws; then pnpm exec biome check .; else na "sin workspace de Node"; fi; }

# --- Completa ---
check_clippy() { if cargo_ws; then cargo clippy --workspace --all-targets --locked -- -D warnings; else na "sin workspace de Cargo"; fi; }
check_rust_tests() {
	if ! cargo_ws; then na "sin workspace de Cargo"; return 0; fi
	if has cargo-nextest; then cargo nextest run --workspace --locked; else cargo test --workspace --locked; fi
}
check_sqlx() { if cargo_ws && [[ -d .sqlx ]] && has cargo-sqlx; then cargo sqlx prepare --workspace --check; else na "sin .sqlx o sin sqlx-cli"; fi; }
check_deny() { if cargo_ws && has cargo-deny; then cargo deny check; else na "sin workspace o sin cargo-deny"; fi; }
check_audit() { if cargo_ws && has cargo-audit; then cargo audit; else na "sin workspace o sin cargo-audit"; fi; }
check_web_tests() { if node_ws; then pnpm -r --if-present test; else na "sin workspace de Node"; fi; }
check_build() {
	local any=0
	if cargo_ws; then cargo build --workspace --locked || return 1; any=1; fi
	if node_ws; then pnpm -r --if-present build || return 1; any=1; fi
	((any)) || na "nada que compilar"
}

echo "verificación ${mode} en $(hostname), turno ${slot}, ${threads} hilos, log ${log}"
step guards check_guards
step config check_config
step private check_private
step shell check_shell
step secrets check_secrets
step typos check_typos
step rust-fmt check_rust_fmt
step web-lint check_web_lint
if [[ "${mode}" == "full" ]]; then
	step clippy check_clippy
	step rust-tests check_rust_tests
	step sqlx check_sqlx
	step deny check_deny
	step audit check_audit
	step web-tests check_web_tests
	step build check_build
fi

code=0
((${#failed[@]})) && code=1
commit="$(git rev-parse --short=12 HEAD 2>/dev/null || echo sin-commit)"
dirty="no"
[[ -n "$(git status --porcelain 2>/dev/null)" ]] && dirty="si"
override="no"
[[ -n "${skip}" ]] && override="si"
result="verde"
((code)) && result="rojo (${failed[*]})"
echo "VERIFY mode=${mode} host=$(hostname) commit=${commit} dirty=${dirty} skip=${override} result=${result}"
echo "exit=${code}"
exit "${code}"
