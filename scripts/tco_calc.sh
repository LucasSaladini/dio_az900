#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COST_SCRIPT="${SCRIPT_DIR}/cost_estimate.sh"

prompt_default() {
	local label="$1"
	local default_val="$2"
	local answer=""
	read -rp "${label} [${default_val}]: " answer
	printf '%s' "${answer:-$default_val}"
}

calc_awk() {
	LC_ALL=C awk "$@"
}

load_cost_helpers() {
	COST_HELPERS_LOADED=0

	if [[ -f "$COST_SCRIPT" ]] && command -v jq >/dev/null 2>&1 && command -v curl >/dev/null 2>&1; then
		# shellcheck source=/dev/null
		source "$COST_SCRIPT"

		if
			declare -f query_vm_price >/dev/null 2>&1 &&
				declare -f query_managed_disk_monthly >/dev/null 2>&1 &&
				declare -f query_postgres_compute_hourly >/dev/null 2>&1 &&
				declare -f query_postgres_storage_per_gb >/dev/null 2>&1
		then
			COST_HELPERS_LOADED=1
		fi
	fi
}

collect_inputs() {
	echo "=== TCO Calculator (On-Premises vs Azure - 3 Scenarios) ==="
	YEARS="$(prompt_default "Analysis horizon (years)" "5")"
	REGION="$(prompt_default "Azure Region" "brazilsouth")"
	CURRENCY="$(prompt_default "Currency" "BRL")"
	HOURS_MONTH="$(prompt_default "Operating monthly hours" "730")"

	echo "--- Azure Workload (baseline) ---"
	VM_SKU="$(prompt_default "VM SKU" "Standard_B2s")"
	VM_COUNT="$(prompt_default "VM Count" "1")"
	DISK_QUERY="$(prompt_default "Managed disk (tier/red)" "E10 LRS")"
	DISK_COUNT="$(prompt_default "Disk Count" "1")"
	DB_SKU="$(prompt_default "PostgreSQL Flexible SKU" "Standard_B1ms")"
	DB_STORAGE_GB="$(prompt_default "Database Storage (GB)" "32")"
	BLOB_RED="$(prompt_default "Blob redundancy (LRS/ZRS)" "LRS")"
	BLOB_GB="$(prompt_default "Blob capacity (GB)" "100")"
	EXTRA_MONTHLY="$(prompt_default "Extra Azyre monthly costs (NAT/Egress/Backup)" "0")"

	echo "--- On-Premises Assumptions ---"
	CAPEX_HW="$(prompt_default "Total hardware CapEx (servers/storage/network)" "35000")"
	POWER_KW="$(prompt_default "Average power draw (kW)" "1.2")"
	PUE="$(prompt_default "PUE (power + cooling)" "1.5")"
	KWH_PRICE="$(prompt_default "kWh tariff (${CURRENCY})" "0.95")"
	MAINT_YEAR="$(prompt_default "Annual hardware maintenance/support" "3500")"
	LIC_YEAR="$(prompt_default "Annual OS/DB/Virt licenses" "4000")"
	OPS_YEAR="$(prompt_default "Anual ops/datacenter cost" "6000")"
}

query_azure_unit_rates() {
	VM_HR="0"
	DISK_MO="0"
	DB_HR="0"
	DB_GB_MO="0"
	BLOB_GB_MO="0"

	if [[ "$COST_HELPERS_LOADED" -eq 1 ]]; then
		VM_HR="$(query_vm_price "$REGION" "$VM_SKU" "$CURRENCY" 2>/dev/null || echo "0")"
		DISK_MO="$(query_managed_disk_monthly "$REGION" "$DISK_QUERY" "$CURRENCY" 2>/dev/null || echo "0")"
		DB_HR="$(query_postgres_compute_hourly "$REGION" "$DB_SKU" "$CURRENCY" 2>/dev/null || echo "0")"
		DB_GB_MO="$(query_postgres_storage_per_gb "$REGION" "$CURRENCY" 2>/dev/null || echo "0")"
		BLOB_GB_MO="$(query_storage_capacity_per_gb "$REGION" "Blob" "$BLOB_RED" "$CURRENCY" 2>/dev/null || echo "0")"
	fi
}

compute_scenario() {
	local name="$1"
	local vm_mult="$2"
	local vm_add="$3"
	local extra_mult="$4"
	local onprem_opex_mult="$5"

	local az_vm_mo az_disk_mo az_db_mo az_blob_mo az_extra_mo az_total_mo
	local on_capex_yr on_energy_yr on_opex_yr on_annual on_total az_annual az_total_mo
	local diff_total diff_pct breakeven_yr

	az_vm_mo="$(calc_awk -v p="${VM_HR:-0}" -v n="$VM_COUNT" -v m="$vm_mult" -v a="$vm_add" -v h="$HOURS_MONTH" 'BEGIN {
		vms = (n * m) + a; if (vms < 1) vms = 1;
		printf "%.2f", p * vms * h
	}')"
	az_disk_mo="$(calc_awk -v p="${DISK_MO:-0}" -v n="$DISK_COUNT" 'BEGIN	{ printf "%.2f", p * n}')"
	az_db_mo="$(calc_awk -v c="${DB_HR:-0}" -v h="$HOURS_MONTH" -v s="${DB_GB_MO:-0}" -v gb="$DB_STORAGE_GB" 'BEGIN { printf "%.2f", (c * h) + (s * gb) }')"
	az_blob_mo="$(calc_awk -v s="${BLOB_GB_MO:-0}" -v gb="$BLOB_GB" 'BEGIN { printf "%.2f", s * gb }')"
	az_extra_mo="$(calc_awk -v e="$EXTRA_MONTHLY" -v m="$extra_mult" 'BEGIN { printf "%.2f", e * m }')"
	az_total_mo="$(calc_awk -v a="$az_vm_mo" -v b="$az_disk_mo" -v c="$az_db_mo" -v d="$az_blob_mo" -v e="$az_extra_mo" 'BEGIN { printf "%.2f", a + b + c + d + e }')"

	on_capex_yr="$(calc_awk -v cap="$CAPEX_HW" -v y="$YEARS" 'BEGIN { printf "%.2f", cap / y }')"
	on_energy_yr="$(calc_awk -v kw="$POWER_KW" -v pue="$PUE" -v kwh="$KWH_PRICE" -v m="$onprem_opex_mult" 'BEGIN { printf "%.2f", kw * 24 * 365 * pue * kwh * m }')"
	on_opex_yr="$(calc_awk -v m="$MAINT_YEAR" -v l="$LIC_YEAR" -v o="$OPS_YEAR" -v mult="$onprem_opex_mult" 'BEGIN { printf "%.2f", (m + l + o) * mult }')"
	on_annual="$(calc_awk -v cap="$on_capex_yr" -v en="$on_energy_yr" -v op="$on_opex_yr" 'BEGIN { printf "%.2f", cap  + en + op }')"
	on_total="$(calc_awk -v ann="$on_annual" -v y="$YEARS" 'BEGIN { printf "%.2f", ann * y }')"

	az_annual="$(calc_awk -v m="$az_total_mo" 'BEGIN { printf "%.2f", m * 12 }')"
	az_total="$(calc_awk -v ann="$az_annual" -v y="$YEARS" 'BEGIN { printf "%.2f", ann * y }')"

	diff_total="$(calc_awk -v az="$az_total" -v on="$on_total" 'BEGIN { printf "%.2f", az - on }')"
	diff_pct="$(calc_awk -v az="$az_total" -v on="$on_total" 'BEGIN { if (on > 0) printf "%.1f", ((az - on) / on) * 100; else print "0.0" }')"

	breakeven_yr="$(calc_awk -v az_a="$az_annual" -v on_a="$on_annual" -v y="$YEARS" 'BEGIN {
		if (az_a < on_a) {
			print "Year 1 (immediate)"
			exit
		}

		if (az_a == on_a) {
			print "Equal (no crossover)"
			exit
		}

		for (t = 1; t <= y; t++) {
			if ((az_a * t) <= (on_a * t)) {
				printf "Year %d", t
				exit
			}
		}
		
		printf "None in %d years", y
	}')"

	printf '%s|%s|%s|%s|%s|%s|%s\n' \
		"$name" "$az_total_mo" "$az_total" "$on_total" "$diff_total" "$diff_pct" "$breakeven_yr"
}

print_report() {
	local cons base pess
	cons="$(compute_scenario "conservative" "1.0" "0" "0.0" "1.0")"
	base="$(compute_scenario "base" "1.0" "0" "1.0" "1.0")"
	pess="$(compute_scenario "pessimistic" "1.0" "1" "1.25" "0.85")"

	cat <<EOF

================================================================================
TCO SCENARIO COMPARISON (${YEARS} YEARS) - ${REGION} (${CURRENCY})
================================================================================
Scenario      | Azure/mo   | Azure Total | On-Prem Total | Diff (Az-On) | Break-Even
--------------+------------+-------------+---------------+--------------+-------------------
EOF

	for row in "$cons" "$base" "$pess"; do
		IFS='|' read -r name az_mo az_tot on_tot diff_tot diff_pct be_yr <<<"$row"
		printf "%-13s | %10s | %11s | %13s | %+7s (%s%%) | %s\n" \
			"$name" "$az_mo" "$az_tot" "$on_tot" "$diff_tot" "$diff_pct" "$be_yr"
	done

	cat <<EOF
================================================================================
Notes:
- conservative : baseline VM count, 0 extra Azure costs, full on-prem costs.
- base         : user VM count, user extra Azure costs, full on-prem costs.
- pessimistic  : +1 VM, 1.25x extra Azure costs, 0.85x on-prem recurring/ops.
- Break-even compares cumulative linearized curves over ${YEARS} years.
================================================================================
EOF
}

main() {
	load_cost_helpers
	collect_inputs
	query_azure_unit_rates
	print_report
}

main "$@"
