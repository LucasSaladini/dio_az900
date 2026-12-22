#!/usr/bin/env bash
set -euo pipefail

require_cmd() {
	for cmd in "$@"; do
		command -v "$cmd" >/dev/null 2>&1 || {
			echo "Error: command '$cmd' not found on PATH" >&2
			exit 1
		}
	done
}

fetch_paginated_items() {
	local filter="$1"
	local currency="$2"
	local max_pages="${3:-10}"

	local next_url
	next_url=$(curl -sG -o /dev/null -w '%{url_effective}' \
		--data-urlencode "\$filter=${filter}" \
		--data-urlencode "currencyCode=${currency}" \
		"https://prices.azure.com/api/retail/prices")

	local page=0
	while [[ -n "$next_url" && "$next_url" != "null" && "$page" -lt "$max_pages" ]]; do
		page=$((page + 1))
		local resp
		resp=$(curl -s "$next_url")
		printf '%s\n' "$resp" | jq -c '(.Items // [])[]'
		next_url=$(printf '%s' "$resp" | jq -r '.NextPageLink // empty')
	done
}

query_vm_price() {
	local region="$1"
	local sku="$2"
	local currency="$3"
	local filter="serviceName eq 'Virtual Machines' and armRegionName eq '${region}' and armSkuName eq '${sku}' and priceType eq 'Consumption'"

	fetch_paginated_items "$filter" "$currency" 5 |
		jq -rs '
			[
				.[]
				| select((.productName // "") | contains("Windows") | not)
				| .retailPrice
			] | min // 0'
}

query_managed_disk_monthly() {
	local region="$1"
	local sku="$2"
	local currency="$3"
	local filter="serviceName eq 'Storage' and armRegionName eq '${region}' and priceType eq 'Consumption'"

	fetch_paginated_items "$filter" "$currency" 15 |
		jq -rs --arg sku "$sku" '
			[
				.[]
				| select(.unitOfMeasure == "1/Month")
				| select((.productName // "") | test("Managed Disk"; "i"))
				| select((.meterName // "") | test("Disk"; "i"))
				| select((.meterName // "") | test("Mount|Operations"; "i") | not)
				| select(((.productName // "") + " " + (.skuName // "") + " " + (.meterName // "")) | test($sku; "i"))
				| .retailPrice
			] | min // 0'
}

query_nat_gateway_hourly() {
	local region="$1"
	local currency="$2"
	local filter="serviceFamily eq 'Networking' and armRegionName eq '${region}' and priceType eq 'Consumption'"

	fetch_paginated_items "$filter" "$currency" 25 |
		jq -rs '
			[
				.[]
				| select(((.serviceName // "") + " " + (.productName // "") + " " + (.skuName // "") + " " + (.meterName // "")) | test("NAT"; "i"))
				| select((.unitOfMeasure // "") | test("Hour"; "i"))
				| select(((.meterName // "") + " " + (.unitOfMeasure // "")) | test("Data|GB"; "i") | not)
				| .retailPrice
			] | min // 0'
}

query_nat_gateway_data_per_gb() {
	local region="$1"
	local currency="$2"
	local filter="serviceFamily eq 'Networking' and armRegionName eq '${region}' and priceType eq 'Consumption'"

	fetch_paginated_items "$filter" "$currency" 25 |
		jq -rs '
			[
				.[]
				| select(((.serviceName // "") + " " + (.productName // "") + " " + (.skuName // "") + " " + (.meterName // "")) | test("NAT"; "i"))
				| select(((.meterName // "") + " " + (.productName // "")) | test("Data"; "i"))
				| select((.unitOfMeasure // "") | test("GB"; "i"))
				| .retailPrice
			] | min // 0'
}

query_vnet_peering_per_gb() {
	local region="$1"
	local direction="$2" # Egress | Ingress
	local currency="$3"
	local filter="serviceFamily eq 'Networking' and serviceName eq 'Virtual Network' and armRegionName eq '${region}' and priceType eq 'Consumption'"

	fetch_paginated_items "$filter" "$currency" 15 |
		jq -rs --arg dir "$direction" '
			[
				.[]
				| select((.productName // "") | test("Peering"; "i"))
				| select((.meterName // "") | test($dir; "i"))
				| select((.unitOfMeasure // "") | test("GB"; "i"))
				| .retailPrice
			] | min // 0'
}

query_storage_capacity_per_gb() {
	local region="$1"
	local kind="$2"       # Blob | Queue | Table | File
	local redundancy="$3" # LRS | ZRS | GRS | RA-GRS ...
	local currency="$4"
	local filter="serviceName eq 'Storage' and armRegionName eq '${region}' and priceType eq 'Consumption'"

	fetch_paginated_items "$filter" "$currency" 15 |
		jq -rs --arg kind "$kind" --arg red "$redundancy" '
			[
				.[]
				| select((.unitOfMeasure // "") | test("GB/Month"; "i"))
				| select(((.productName // "") + " " + (.meterName // "")) | test($kind; "i"))
				| select(((.skuName // "") + " " + (.meterName // "") + " " + (.productName // "")) | test($red; "i"))
				| select((.meterName // "") | test("Index|Snapshot|Archive|Cool|Cold|Transaction|Write|Read|List"; "i") | not)
				| .retailPrice
			] | min // 0'
}

query_postgres_compute_hourly() {
	local region="$1"
	local sku="$2"
	local currency="$3"
	local clean_sku="${sku#Standard_}"
	clean_sku="${clean_sku#B_}"
	local filter="serviceFamily eq 'Databases' and armRegionName eq '${region}' and priceType eq 'Consumption'"

	fetch_paginated_items "$filter" "$currency" 15 |
		jq -rs --arg sku "$clean_sku" '
			[
				.[]
				| select((.productName // "") | test("PostgreSQL"; "i"))
				| select((.productName // "") | test("Flexible Server"; "i"))
				| select((.unitOfMeasure // "") | test("Hour"; "i"))
				| select(((.armSkuName // "") + " " + (.skuName // "") + " " + (.meterName // "")) | test("(^|[^A-Za-z0-9])" + $sku + "([^A-Za-z0-9]|$)"; "i"))
				| .retailPrice
			] | min // 0'
}

query_postgres_storage_per_gb() {
	local region="$1"
	local currency="$2"
	local filter="serviceFamily eq 'Databases' and armRegionName eq '${region}' and priceType eq 'Consumption'"

	fetch_paginated_items "$filter" "$currency" 15 |
		jq -rs '
			[
				.[]
				| select((.productName // "") | test("PostgreSQL"; "i"))
				| select((.productName // "") | test("Flexible Server"; "i"))
				| select(((.meterName // "") + " " + (.unitOfMeasure // "")) | test("Storage|GB"; "i"))
				| select((.unitOfMeasure // "") | test("GB/Month|1 GB"; "i"))
				| .retailPrice
			] | min // 0'
}

calc_product() {
	LC_ALL=C awk -v a="$1" -v b="$2" 'BEGIN { printf "%.2f", a * b}'
}

calc_sum() {
	LC_ALL=C awk -v a="$1" -v b="$2" 'BEGIN { printf "%.2f", a + b}'
}

run_no_iac_menu() {
	require_cmd curl jq awk

	echo "=== Azure Price Estimate (--no-iac / Interactive Menu) ==="
	PS3="Choose the resource type: "
	options=(
		"Virtual Machine (Linux)"
		"Managed Disk (Monthly Tier)"
		"NAT Gateway (VNet)"
		"VNet Peering (Inter-Region)"
		"Storage Account (Blob/Queue/Table/File)"
		"PostgreSQL Flexible Server"
		"Exit"
	)
	select opt in "${options[@]}"; do
		case "$opt" in
		"Virtual Machine (Linux)")
			read -rp "Azure Region [brazilsouth]: " region
			region="${region:-brazilsouth}"
			read -rp "VM SKU [Standard_B2s]: " sku
			sku="${sku:-Standard_B2s}"
			read -rp "Monthly Active Hours [730]: " hours
			hours="${hours:-730}"
			read -rp "Currency [BRL]: " currency
			currency="${currency:-BRL}"

			unit_price=$(query_vm_price "$region" "$sku" "$currency")
			total=$(calc_product "$unit_price" "$hours")
			echo "------------------------------------------------------------"
			echo "VM: $sku | Region: $region"
			echo "Unit Price: $unit_price $currency/h"
			echo "Estimate (${hours}h): ~$total $currency/month"
			break
			;;
		"Managed Disk (Monthly Tier)")
			read -rp "Azure Region [brazilsouth]: " region
			region="${region:-brazilsouth}"
			read -rp "Disk tier/redundancy (e.g.: P10 LRS, P10 ZRS, E10 ZRS) [P10 LRS]: " sku
			sku="${sku:-P10 LRS}"
			read -rp "Number of disks [1]: " disk_count
			disk_count="${disk_count:-1}"
			read -rp "Currency [BRL]: " currency
			currency="${currency:-BRL}"

			unit_price=$(query_managed_disk_monthly "$region" "$sku" "$currency")
			total=$(calc_product "$unit_price" "$disk_count")
			echo "------------------------------------------------------------"
			echo "Disk: $sku (x${disk_count}) | Region: $region"
			echo "Unit Price: $unit_price $currency/disk-month"
			echo "Estimate: ~$total $currency/month"
			break
			;;
		"NAT Gateway (VNet)")
			read -rp "Azure Region [brazilsouth]: " region
			region="${region:-brazilsouth}"
			read -rp "Monthly Active Hours [730]: " hours
			hours="${hours:-730}"
			read -rp "Data Processed (GB/month) [100]: " data_gb
			data_gb="${data_gb:-100}"
			read -rp "Currency [BRL]: " currency
			currency="${currency:-BRL}"

			gw_hr=$(query_nat_gateway_hourly "$region" "$currency")
			data_gb_price=$(query_nat_gateway_data_per_gb "$region" "$currency")

			if [[ "$gw_hr" == "0" ]]; then
				echo "Note: no NAT Gateway hourly meter returned by API for '$region' ($currency)."
				read -rp "Enter manual gateway hourly rate or press Enter for 0: " manual_gw
				gw_hr="${manual_gw:-0}"
			fi
			if [[ "$data_gb_price" == "0" ]]; then
				echo "Note: no NAT Gateway data processed meter returned by API for '$region' ($currency)."
				read -rp "Enter manual rate per GB processed or press Enter for 0: " manual_gb
				data_gb_price="${manual_gb:-0}"
			fi

			gw_total=$(calc_product "$gw_hr" "$hours")
			data_total=$(calc_product "$data_gb_price" "$data_gb")
			total=$(calc_sum "$gw_total" "$data_total")
			echo "------------------------------------------------------------"
			echo "NAT Gateway | Region: $region"
			echo "Gateway Price: $gw_hr $currency/h (${hours}h = $gw_total $currency)"
			echo "Data Processed: $data_gb_price $currency/GB (${data_gb}GB = $data_total $currency)"
			echo "Estimate: ~$total $currency/month"
			break
			;;
		"VNet Peering (Inter-Region)")
			read -rp "Azure Region [brazilsouth]: " region
			region="${region:-brazilsouth}"
			read -rp "Direction (Egress or Ingress) [Egress]: " direction
			direction="${direction:-Egress}"
			read -rp "Data Transfer (GB/month) [100]: " gb
			gb="${gb:-100}"
			read -rp "Currency [BRL]: " currency
			currency="${currency:-BRL}"

			unit_price=$(query_vnet_peering_per_gb "$region" "$direction" "$currency")
			total=$(calc_product "$unit_price" "$gb")
			echo "------------------------------------------------------------"
			echo "VNet Peering (${direction}, ${gb} GB) | Region: $region"
			echo "Unit Price: $unit_price $currency/GB"
			echo "Estimate: ~$total $currency/month"
			break
			;;
		"Storage Account (Blob/Queue/Table/File)")
			read -rp "Azure Region [brazilsouth]: " region
			region="${region:-brazilsouth}"
			read -rp "Storage type (Blob, Queue, Table, File) [Blob]: " kind
			kind="${kind:-Blob}"
			read -rp "Redundancy (LRS, ZRS, GRS, RA-GRS) [LRS]: " red
			red="${red:-LRS}"
			read -rp "Capacity (GB/month) [100]: " gb
			gb="${gb:-100}"
			read -rp "Currency [BRL]: " currency
			currency="${currency:-BRL}"

			unit_price=$(query_storage_capacity_per_gb "$region" "$kind" "$red" "$currency")
			total=$(calc_product "$unit_price" "$gb")
			echo "------------------------------------------------------------"
			echo "Storage (${kind} - ${red}, ${gb} GB) | Region: $region"
			echo "Unit Price: $unit_price $currency/GB-month"
			echo "Estimate: ~$total $currency/month"
			break
			;;
		"PostgreSQL Flexible Server")
			read -rp "Azure Region [brazilsouth]: " region
			region="${region:-brazilsouth}"
			read -rp "Compute SKU (e.g.: Standard_B1ms, Standard_B2s) [Standard_B1ms]: " pg_sku
			pg_sku="${pg_sku:-Standard_B1ms}"
			read -rp "Monthly Active Hours [730]: " hours
			hours="${hours:-730}"
			read -rp "Storage Size (GB/month) [32]: " pg_gb
			pg_gb="${pg_gb:-32}"
			read -rp "Currency [BRL]: " currency
			currency="${currency:-BRL}"

			cpu_hr=$(query_postgres_compute_hourly "$region" "$pg_sku" "$currency")
			st_gb=$(query_postgres_storage_per_gb "$region" "$currency")
			cpu_total=$(calc_product "$cpu_hr" "$hours")
			st_total=$(calc_product "$st_gb" "$pg_gb")
			total=$(calc_sum "$cpu_total" "$st_total")
			echo "------------------------------------------------------------"
			echo "PostgreSQL Flexible (${pg_sku}, ${pg_gb} GB) | Region: $region"
			echo "Compute: $cpu_hr $currency/h (${hours}h = $cpu_total $currency)"
			echo "Storage: $st_gb $currency/GB-month (${pg_gb}GB = $st_total $currency)"
			echo "Estimate: ~$total $currency/month"
			break
			;;
		"Exit")
			exit 0
			;;
		*)
			echo "Invalid option"
			;;
		esac
	done
}

run_terraform() {
	require_cmd terraform jq curl awk
	local dir="${1:-.}"
	local hours="${2:-730}"
	local plan_file=""
	trap '[[ -n "${plan_file:-}" ]] && rm -f "$plan_file"' EXIT
	plan_file=$(mktemp)

	terraform -chdir="$dir" init -input=false >/dev/null
	terraform -chdir="$dir" plan -input=false -out="$plan_file" >/dev/null
	local plan_json
	plan_json=$(terraform -chdir="$dir" show -json "$plan_file")

	echo "Resource | Region | Parameter | Unit Price | Estimate (${hours}h/month)"
	echo "---------------------------------------------------------------------------------"

	echo "$plan_json" | jq -r '
    .resource_changes[]?
    | select(.type == "azurerm_linux_virtual_machine" and (.change.actions | index("create")))
    | "\(.address)|\(.change.after.location)|\(.change.after.size)"
  ' | while IFS='|' read -r addr loc size; do
		price=$(query_vm_price "$loc" "$size" "USD")
		est=$(calc_product "$price" "$hours")
		printf "%s | %s | %s | USD %s/h | ~USD %s\n" "$addr" "$loc" "$size" "$price" "$est"
	done

	echo "$plan_json" | jq -r '
    .resource_changes[]?
    | select(.type == "azurerm_managed_disk" and (.change.actions | index("create")))
    | "\(.address)|\(.change.after.location)|\(.change.after.storage_account_type)|\(.change.after.disk_size_gb)"
  ' | while IFS='|' read -r addr loc sku gb; do
		unit=$(query_managed_disk_monthly "$loc" "$sku" "USD")
		est=$(calc_product "$unit" "1")
		printf "%s | %s | %s (%sGB) | USD %s/disk-month | ~USD %s\n" "$addr" "$loc" "$sku" "$gb" "$unit" "$est"
	done

	echo "$plan_json" | jq -r '
    .resource_changes[]?
    | select(.type == "azurerm_nat_gateway" and (.change.actions | index("create")))
    | "\(.address)|\(.change.after.location)|\(.change.after.sku_name // "Standard")"
  ' | while IFS='|' read -r addr loc sku; do
		gw_hr=$(query_nat_gateway_hourly "$loc" "USD")
		est=$(calc_product "$gw_hr" "$hours")
		printf "%s | %s | %s (gateway only) | USD %s/h | ~USD %s\n" "$addr" "$loc" "$sku" "$gw_hr" "$est"
	done

	echo "$plan_json" | jq -r '
    .resource_changes[]?
    | select(.type == "azurerm_storage_account" and (.change.actions | index("create")))
    | "\(.address)|\(.change.after.location)|\(.change.after.account_replication_type // "LRS")"
  ' | while IFS='|' read -r addr loc red; do
		unit=$(query_storage_capacity_per_gb "$loc" "Blob" "$red" "USD")
		printf "%s | %s | Blob %s (per 100GB ref) | USD %s/GB-month | ~USD %s\n" "$addr" "$loc" "$red" "$unit" "$(calc_product "$unit" "100")"
	done

	echo "$plan_json" | jq -r '
    .resource_changes[]?
    | select(.type == "azurerm_postgresql_flexible_server" and (.change.actions | index("create")))
    | "\(.address)|\(.change.after.location)|\(.change.after.sku_name // "")|\(.change.after.storage_mb // 32768)"
  ' | while IFS='|' read -r addr loc sku mb; do
		gb=$((mb / 1024))
		cpu_hr=$(query_postgres_compute_hourly "$loc" "$sku" "USD")
		st_gb=$(query_postgres_storage_per_gb "$loc" "USD")
		est=$(calc_sum "$(calc_product "$cpu_hr" "$hours")" "$(calc_product "$st_gb" "$gb")")
		printf "%s | %s | %s (%sGB) | USD %s/h + %s/GB | ~USD %s\n" "$addr" "$loc" "$sku" "$gb" "$cpu_hr" "$st_gb" "$est"
	done

	[[ -n "${plan_file:-}" ]] && rm -f "$plan_file"
	plan_file=""
}

run_bicep() {
	require_cmd az jq curl awk
	local rg="${1:?Provide the Resource Group name for --bicep}"
	local bicep_file="${2:-main.bicep}"
	local hours="${3:-730}"

	local what_if_json
	what_if_json=$(az deployment group what-if \
		--resource-group "$rg" \
		--template-file "$bicep_file" \
		--no-pretty-print \
		--output json)

	echo "Resource | Region | SKU | Unit Price | Estimate (${hours}h/month)"
	echo "-------------------------------------------------------------------------"

	echo "$what_if_json" | jq -r '
    .changes[]?
    | select(.changeType == "Create" and .resourceType == "Microsoft.Compute/virtualMachines")
    | "\(.resourceId)|\(.delta // [] | .[] | select(.path == "location") | .after)|\(.delta // [] | .[] | select(.path == "properties.hardwareProfile.vmSize") | .after)"
  ' | while IFS='|' read -r res_id loc sku; do
		[ -n "$loc" ] && [ -n "$sku" ] || continue
		price=$(query_vm_price "$loc" "$sku" "USD")
		est=$(calc_product "$price" "$hours")
		printf "%s | %s | %s | USD %s/h | ~USD %s\n" "$res_id" "$loc" "$sku" "$price" "$est"
	done

	echo "$what_if_json" | jq -r '
    .changes[]?
    | select(.changeType == "Create" and .resourceType == "Microsoft.Network/natGateways")
    | "\(.resourceId)|\(.delta // [] | .[] | select(.path == "location") | .after)"
  ' | while IFS='|' read -r res_id loc; do
		[ -n "$loc" ] || continue
		gw_hr=$(query_nat_gateway_hourly "$loc" "USD")
		est=$(calc_product "$gw_hr" "$hours")
		printf "%s | %s | NAT Gateway | USD %s/h | ~USD %s\n" "$res_id" "$loc" "$gw_hr" "$est"
	done

	echo "$what_if_json" | jq -r '
    .changes[]?
    | select(.changeType == "Create" and .resourceType == "Microsoft.Storage/storageAccounts")
    | "\(.resourceId)|\(.delta // [] | .[] | select(.path == "location") | .after)|\((.delta // [] | .[] | select(.path == "sku.name") | .after) // "Standard_LRS")"
  ' | while IFS='|' read -r res_id loc sku_name; do
		[ -n "$loc" ] || continue
		red="${sku_name##*_}"
		unit=$(query_storage_capacity_per_gb "$loc" "Blob" "$red" "USD")
		printf "%s | %s | %s (100GB ref) | USD %s/GB-month | ~USD %s\n" "$res_id" "$loc" "$sku_name" "$unit" "$(calc_product "$unit" "100")"
	done

	echo "$what_if_json" | jq -r '
    .changes[]?
    | select(.changeType == "Create" and .resourceType == "Microsoft.DBforPostgreSQL/flexibleServers")
    | "\(.resourceId)|\(.delta // [] | .[] | select(.path == "location") | .after)|\((.delta // [] | .[] | select(.path == "sku.name") | .after) // "")"
  ' | while IFS='|' read -r res_id loc sku; do
		[ -n "$loc" ] || continue
		cpu_hr=$(query_postgres_compute_hourly "$loc" "$sku" "USD")
		st_gb=$(query_postgres_storage_per_gb "$loc" "USD")
		est=$(calc_sum "$(calc_product "$cpu_hr" "$hours")" "$(calc_product "$st_gb" "32")")
		printf "%s | %s | %s (32GB ref) | USD %s/h + %s/GB | ~USD %s\n" "$res_id" "$loc" "$sku" "$cpu_hr" "$st_gb" "$est"
	done
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
	mode="${1:-}"
	shift || true

	case "$mode" in
	--no-iac)
		run_no_iac_menu
		;;
	--terraform)
		run_terraform "${1:-.}" "${2:-730}"
		;;
	--bicep)
		run_bicep "${1:-}" "${2:-main.bicep}" "${3:-730}"
		;;
	*)
		echo "Usage:"
		echo "  $0 --no-iac"
		echo "  $0 --terraform [directory] [hours_month]"
		echo "  $0 --bicep <resource_group> [file.bicep] [hours_month]"
		exit 1
		;;
	esac
fi
