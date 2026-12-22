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

calc_product() {
	LC_ALL=C awk -v a="$1" -v b="$2" 'BEGIN { printf "%.2f", a * b }'
}

calc_sum() {
	LC_ALL=C awk -v a="$1" -v b="$2" 'BEGIN { printf "%.2f", a + b }'
}

load_cost_helpers() {
	COST_HELPERS_LOADED=0
	COST_FALLBACK_REASON=""

	if [[ ! -f "$COST_SCRIPT" ]]; then
		COST_FALLBACK_REASON="cost_estimate.sh not found at $COST_SCRIPT"
		return 0
	fi
	if ! command -v jq >/dev/null 2>&1; then
		COST_FALLBACK_REASON="jq not found on PATH"
		return 0
	fi
	if ! command -v curl >/dev/null 2>&1; then
		COST_FALLBACK_REASON="curl not found on PATH"
		return 0
	fi

	# shellcheck source=/dev/null
	if ! source "$COST_SCRIPT"; then
		COST_FALLBACK_REASON="error while sourcing $COST_SCRIPT"
		return 0
	fi

	if declare -f query_vm_price >/dev/null 2>&1 &&
		declare -f query_managed_disk_monthly >/dev/null 2>&1 &&
		declare -f query_postgres_compute_hourly >/dev/null 2>&1 &&
		declare -f query_postgres_storage_per_gb >/dev/null 2>&1; then
		COST_HELPERS_LOADED=1
	else
		COST_FALLBACK_REASON="missing one or more query functions in $COST_SCRIPT"
	fi
}

collect_inputs() {
	ENV_NAME="$(prompt_default "Environment (dev/staging/prod)" "staging")"
	LOAD_PROFILE="$(prompt_default "Load profile without telemetry (low/medium/high)" "low")"
	REGION="$(prompt_default "Azure Region" "brazilsouth")"
	CURRENCY="$(prompt_default "Currency" "BRL")"
	HOURS_MONTH="$(prompt_default "Operating monthly hours" "730")"
	VNET_CIDR="$(prompt_default "VNet base CIDR" "10.10.0.0/16")"
	NEEDS_NAT="$(prompt_default "Needs fixed exit IP/NAT? (y/n)" "n")"
	OUT_DIR="$(prompt_default "Output directory for IaC" "./generated_iac")"
}

select_tiers() {
	case "$LOAD_PROFILE" in
	low)
		VM_SKU="Standard_B2s"
		DISK_QUERY="E10 LRS"
		DISK_TIER="Standard_LRS"
		DISK_SIZE_GB="64"
		DB_SKU="B1MS"
		DB_STORAGE_GB="32"
		;;
	medium)
		VM_SKU="Standard_B2ms"
		DISK_QUERY="P10 LRS"
		DISK_TIER="StandardSSD_LRS"
		DISK_SIZE_GB="128"
		DB_SKU="B2S"
		DB_STORAGE_GB="64"
		;;
	high)
		VM_SKU="Standard_D4s_v5"
		DISK_QUERY="P15 LRS"
		DISK_TIER="Premium_LRS"
		DISK_SIZE_GB="256"
		DB_SKU="D2ds_v5"
		DB_STORAGE_GB="128"
		;;
	*)
		echo "Invalid Profile: $LOAD_PROFILE" >&2
		exit 1
		;;
	esac

	if [[ "$ENV_NAME" == "prod" ]]; then
		BLOB_REDUNDANCY="ZRS"
	else
		BLOB_REDUNDANCY="LRS"
	fi
}

estimate_baseline_cost() {
	VM_EST="N/A"
	DISK_EST="N/A"
	DB_EST="N/A"
	TOTAL_EST="N/A"

	if [[ "${COST_HELPERS_LOADED:-0}" -ne 1 ]]; then
		COST_NOTE="Partial estimate (${COST_FALLBACK_REASON:-helpers not loaded})"
		return 0
	fi

	local vm_price disk_price pg_compute_hr pg_storage_gb
	local vm_total disk_total pg_comp_total pg_stor_total pg_total subtotal

	vm_price="$(query_vm_price "$REGION" "$VM_SKU" "$CURRENCY" 2>/dev/null || echo "0")"
	disk_price="$(query_managed_disk_monthly "$REGION" "$DISK_QUERY" "$CURRENCY" 2>/dev/null || echo "0")"
	pg_compute_hr="$(query_postgres_compute_hourly "$REGION" "$DB_SKU" "$CURRENCY" 2>/dev/null || echo "0")"
	pg_storage_gb="$(query_postgres_storage_per_gb "$REGION" "$CURRENCY" 2>/dev/null || echo "0")"

	vm_total="$(calc_product "${vm_price:-0}" "${HOURS_MONTH}")"
	disk_total="$(calc_product "${disk_price:-0}" "1")"
	pg_comp_total="$(calc_product "${pg_compute_hr:-0}" "$HOURS_MONTH")"
	pg_stor_total="$(calc_product "${pg_storage_gb:-0}" "$DB_STORAGE_GB")"
	pg_total="$(calc_sum "${pg_comp_total:-0}" "$pg_stor_total")"

	subtotal="$(calc_sum "$vm_total" "$disk_total")"
	subtotal="$(calc_sum "$subtotal" "$pg_total")"

	VM_EST="~${vm_total} ${CURRENCY}/month"
	DISK_EST="~${disk_total} ${CURRENCY}/month"
	DB_EST="~${pg_total} ${CURRENCY}/month"
	TOTAL_EST="~${subtotal} ${CURRENCY}/month"
	COST_NOTE="Includes VM (${HOURS_MONTH}h), 1x Disk (${DISK_QUERY}) and PostgreSQL Flexible (${DB_SKU}, ${DB_STORAGE_GB} GB). Does not include Blob, NAT or egress."
}

print_architecture_plan() {
	local base_prefix="${VNET_CIDR%.0.0/*}"
	SNET_FRONT="${base_prefix}.1.0/24"
	SNET_BACK="${base_prefix}.2.0/24"
	SNET_DATA="${base_prefix}.3.0/24"
	SNET_INFRA="${base_prefix}.4.0/26"

	cat <<EOF

============================================================
INITIAL ARCHITECTURAL PLAN (BASELINE WITHOUT TELEMETRY)
============================================================
Environment : ${ENV_NAME} | Region: ${REGION} | Currency: ${CURRENCY}
Profile     : ${LOAD_PROFILE} (adjust after k6 load test)

[1. NETWORK - VNET and Subnets]
- Main VNET     : ${VNET_CIDR}
- snet-frontend : ${SNET_FRONT} (251 usable IPs | inbound HTTP/HTTPS)
- snet-backend  : ${SNET_BACK}  (251 usable IPs | application/API)
- snet-data     : ${SNET_DATA}  (251 usable IPs | isolated database, without public IP address)
- snet-infra    : ${SNET_INFRA} (59 usable IPs | NAT/network services)
- Security      : NSGs by subnet (front -> back on API port; back -> db on DBMS port)
- External Exit : $([[ "$NEEDS_NAT" == "y" || "$NEEDS_NAT" == "Y" ]] && echo "NAT Gateway enabled" || echo "Without NAT Gateway")

[2. TIER / INITIAL CAPACITY]
- Compute (VM) : ${VM_SKU} + Disk (${DISK_QUERY} / ${DISK_TIER}, ${DISK_SIZE_GB} GB)
- Database     : ${DB_SKU} + Initial Storage ${DB_STORAGE_GB} GB
- Blob Storage : Tier Hot | Redundancia ${BLOB_REDUNDANCY}

[3. INITIAL COST ESTIMATE]
- VM            : ${VM_EST}
- Disk          : ${DISK_EST}
- Database      : ${DB_EST}
- Base subtotal : ${TOTAL_EST}
- Observation   : ${COST_NOTE}
============================================================
EOF
}

generate_terraform() {
	mkdir -p "$OUT_DIR"
	local target="${OUT_DIR}/main.tf"

	cat >"$target" <<EOF
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "main" {
  name     = "rg-${ENV_NAME}-${REGION}"
  location = "${REGION}"
}

resource "azurerm_virtual_network" "main" {
  name                = "vnet-${ENV_NAME}-${REGION}"
  address_space       = ["${VNET_CIDR}"]
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
}

resource "azurerm_subnet" "frontend" {
  name                 = "snet-frontend"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["${SNET_FRONT}"]
}

resource "azurerm_subnet" "backend" {
  name                 = "snet-backend"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["${SNET_BACK}"]
}

resource "azurerm_subnet" "data" {
  name                 = "snet-data"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["${SNET_DATA}"]
}

resource "azurerm_subnet" "infra" {
  name                 = "snet-infra"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["${SNET_INFRA}"]
}

resource "azurerm_storage_account" "app" {
  name                     = "st${ENV_NAME//[^a-z0-9]/}app001"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "${BLOB_REDUNDANCY}"
}

# Initial baseline: VM ${VM_SKU} and PostgreSQL Flexible ${DB_SKU} (${DB_STORAGE_GB} GB)
# Initial estimate: ${TOTAL_EST}
# Review names, authentication, NSGs and routes before executing terraform plan/apply
EOF

	echo "Terraform file created on: ${target}"
}

generate_bicep() {
	mkdir -p "$OUT_DIR"
	local target="${OUT_DIR}/main.bicep"

	cat >"$target" <<EOF
targetScope = 'resourceGroup'

param location string = '${REGION}'
param envName string = '${ENV_NAME}'
param vnetCidr string = '${VNET_CIDR}'
param snetFrontend string = '${SNET_FRONT}'
param snetBackend string = '${SNET_BACK}'
param snetData string = '${SNET_DATA}'
param snetInfra string = '${SNET_INFRA}'
param vmSize string = '${VM_SKU}'
param dbSkuName string = '${DB_SKU}'
param dbStorageGb int = ${DB_STORAGE_GB}
param blobSkuName string = 'Standard_${BLOB_REDUNDANCY}'

resource vnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: 'vnet-\${envName}-\${location}'
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        vnetCidr
      ]
    }
    subnets: [
      {
        name: 'snet-frontend'
        properties: {
          addressPrefix: snetFrontend
        }
      }
      {
        name: 'snet-backend'
        properties: {
          addressPrefix: snetBackend
        }
      }
      {
        name: 'snet-data'
        properties: {
          addressPrefix: snetData
        }
      }
      {
        name: 'snet-infra'
        properties: {
          addressPrefix: snetInfra
        }
      }
    ]
  }
}

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: toLower(replace('st\${envName}app001', '-', ''))
  location: location
  sku: {
    name: blobSkuName
  }
  kind: 'StorageV2'
  properties: {
    accessTier: 'Hot'
  }
}

// Initial baseline: VM (\${vmSize}) and Database (\${dbSkuName}, \${dbStorageGb} GB)
// Initial estimate: ${TOTAL_EST}
// Fulfill resources from compute/DB and NSGs before deploying
EOF

	echo "Bicep file created on: ${target}"
}

ask_iac_generation() {
	local gen_choice=""
	read -rp "Do you want to create an IaC configuration file? (y/n) [n]: " gen_choice
	gen_choice="${gen_choice:-n}"

	case "$gen_choice" in
	y | Y | s | S)
		local iac_tool=""
		read -rp "Which tool do you want to use? (terraform/bicep) [terraform]: " iac_tool
		iac_tool="${iac_tool:-terraform}"

		case "${iac_tool,,}" in
		terraform | tf)
			generate_terraform
			;;
		bicep)
			generate_bicep
			;;
		*)
			echo "Tool not supported: $iac_tool. File was not created." >&2
			;;
		esac
		;;
	*)
		echo "No IaC file created."
		;;
	esac
}

main() {
	load_cost_helpers
	collect_inputs
	select_tiers
	estimate_baseline_cost
	print_architecture_plan
	ask_iac_generation
}

main "$@"
