#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_SCRIPT="${SCRIPT_DIR}/cost_estimate.sh"

pass=0
fail=0

assert_eq() {
	local desc="$1"
	local expected="$2"
	local actual="$3"
	if [[ "$expected" == "$actual" ]]; then
		echo "[PASS] $desc"
		pass=$((pass + 1))
	else
		echo "[FAIL] $desc (expected='$expected', actual='$actual')" >&2
		fail=$((fail + 1))
	fi
}

assert_contains() {
	local desc="$1"
	local needle="$2"
	local haystack="$3"
	if [[ "$haystack" == *"$needle"* ]]; then
		echo "[PASS] $desc"
		pass=$((pass + 1))
	else
		echo "[FAIL] $desc (missing '$needle' in output)" >&2
		fail=$((fail + 1))
	fi
}

echo "=== 1. Syntax validation (bash -n) ==="
if bash -n "$TARGET_SCRIPT"; then
	echo "[PASS] Bash Syntax valid"
	pass=$((pass + 1))
else
	echo "[FAIL] Bash Syntax invalid" >&2
	fail=$((fail + 1))
fi

echo ""
echo "=== 2. Calculation unit tests (calc_product / calc_sum) ==="
# shellcheck source=/dev/null
source <(sed -n '/^calc_product()/,/^}/p' "$TARGET_SCRIPT")
# shellcheck source=/dev/null
source <(sed -n '/^calc_sum()/,/^}/p' "$TARGET_SCRIPT")

assert_eq "Whole multiplication" "14.60" "$(calc_product "0.02" "730")"
assert_eq "Multiplication with zero" "0.00" "$(calc_product "0" "730")"
assert_eq "Unit disk" "199.87" "$(calc_product "199.8718" "1")"
assert_eq "Sum of compute and storage" "167.78" "$(calc_sum "149.94" "17.84")"

echo ""
echo "=== 3. Tests with stub from Azure Retail Prices API + stubs IaC ==="
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# Stub curl simulating paginated Azure Retail Prices API responses
cat >"$TMP_DIR/curl" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

all_args="$*"

if [[ "$all_args" == *"-w '%{url_effective}'"* || "$all_args" == *"-w %{url_effective}"* ]]; then
	if [[ "$all_args" == *"serviceName eq 'Storage'"* ]]; then
		echo "https://stub.local/page1"
	elif [[ "$all_args" == *"Virtual Network"* ]]; then
		echo "https://stub.local/peering"
	elif [[ "$all_args" == *"Databases"* ]]; then
		echo "https://stub.local/postgres"
	else
		echo "https://stub.local/vm"
	fi
	exit 0
fi

url="${@: -1}"

case "$url" in
*"/vm"*)
	cat <<'JSON'
{
  "Items": [
    {
      "productName": "Virtual Machines Dv3 Series Windows",
      "armRegionName": "brazilsouth",
      "armSkuName": "Standard_B2s",
      "retailPrice": 0.90
    },
    {
      "productName": "Virtual Machines BS Series Linux",
      "armRegionName": "brazilsouth",
      "armSkuName": "Standard_B2s",
      "retailPrice": 0.3945
    }
  ]
}
JSON
	;;
*"/page1"*)
	cat <<'JSON'
{
  "Items": [
    {
      "productName": "Azure Disk Storage",
      "skuName": "E10 LRS",
      "meterName": "E10 LRS Disk",
      "unitOfMeasure": "1/Month",
      "retailPrice": 50.00
    }
  ],
  "NextPageLink": "https://stub.local/page2"
}
JSON
	;;
*"/page2"*)
	cat <<'JSON'
{
  "Items": [
    {
      "productName": "Premium SSD Managed Disks",
      "skuName": "P10 LRS",
      "meterName": "P10 LRS Disk",
      "unitOfMeasure": "1/Month",
      "retailPrice": 199.8718
    }
  ]
}
JSON
	;;
*"/peering"*)
	cat <<'JSON'
{
  "Items": [
    {
      "serviceName": "Virtual Network",
      "productName": "Global Virtual Network Peering",
      "meterName": "Inter-Region Egress",
      "unitOfMeasure": "1 GB",
      "retailPrice": 0.9392
    },
    {
      "serviceName": "Virtual Network",
      "productName": "Global Virtual Network Peering",
      "meterName": "Inter-Region Ingress",
      "unitOfMeasure": "1 GB",
      "retailPrice": 0.9392
    }
  ]
}
JSON
	;;
*"/postgres"*)
	cat <<'JSON'
{
  "Items": [
    {
      "serviceName": "Azure Database for PostgreSQL",
      "productName": "Azure Database for PostgreSQL Flexible Server Burstable BS Series Compute",
      "armSkuName": "B1MS",
      "skuName": "B1MS",
      "meterName": "B1MS",
      "unitOfMeasure": "1 Hour",
      "retailPrice": 0.2054
    },
    {
      "serviceName": "Azure Database for PostgreSQL",
      "productName": "Azure Database for PostgreSQL Flexible Server Storage",
      "meterName": "Storage",
      "unitOfMeasure": "1 GB/Month",
      "retailPrice": 0.5576
    }
  ]
}
JSON
	;;
*)
	echo '{"Items": []}'
	;;
esac
EOF
chmod +x "$TMP_DIR/curl"

# Stub terraform
cat >"$TMP_DIR/terraform" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

cmd="${1:-}"
shift || true
if [[ "$cmd" == "-chdir="* ]]; then
	cmd="${1:-}"
	shift || true
fi

case "$cmd" in
init|plan)
	exit 0
	;;
show)
	cat <<'JSON'
{
  "resource_changes": [
    {
      "address": "azurerm_linux_virtual_machine.web",
      "type": "azurerm_linux_virtual_machine",
      "change": {
        "actions": ["create"],
        "after": {
          "location": "brazilsouth",
          "size": "Standard_B2s"
        }
      }
    },
    {
      "address": "azurerm_managed_disk.data",
      "type": "azurerm_managed_disk",
      "change": {
        "actions": ["create"],
        "after": {
          "location": "brazilsouth",
          "storage_account_type": "P10 LRS",
          "disk_size_gb": 128
        }
      }
    }
  ]
}
JSON
	;;
esac
EOF
chmod +x "$TMP_DIR/terraform"

# Stub az
cat >"$TMP_DIR/az" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
cat <<'JSON'
{
  "changes": [
    {
      "changeType": "Create",
      "resourceType": "Microsoft.Compute/virtualMachines",
      "resourceId": "/subscriptions/000/resourceGroups/rg-test/providers/Microsoft.Compute/virtualMachines/vm-app",
      "delta": [
        { "path": "location", "after": "brazilsouth" },
        { "path": "properties.hardwareProfile.vmSize", "after": "Standard_B2s" }
      ]
    }
  ]
}
JSON
EOF
chmod +x "$TMP_DIR/az"

export PATH="$TMP_DIR:$PATH"

# 3.1 VM ignores Windows and picks Linux
out_vm="$(printf '1\n\n\n\n\n' | "$TARGET_SCRIPT" --no-iac)"
assert_contains "VM ignores Windows and fetches price for Linux" "Unit Price: 0.3945 BRL/h" "$out_vm"
assert_contains "--no-iac VM shows estimate" "~287.99 BRL/month" "$out_vm"

# 3.2 Managed Disk via NextPageLink (page 2)
out_disk="$(printf '2\n\n\n\n\n' | "$TARGET_SCRIPT" --no-iac)"
assert_contains "Managed Disk finds item on page 2 through NextPageLink" "Unit Price: 199.8718 BRL/disk-month" "$out_disk"
assert_contains "--no-iac Disk shows estimate" "~199.87 BRL/month" "$out_disk"

# 3.3 NAT Gateway manual fallback (with manual values and with empty Enter -> 0)
# 1: choice 3 | 2: region | 3: hours | 4: data_gb | 5: currency | 6: manual_gw | 7: manual_gb
out_nat_manual="$(printf '3\n\n\n\n\n0.25\n0.20\n' | "$TARGET_SCRIPT" --no-iac)"
assert_contains "NAT Gateway fallback accepts manual hourly and GB rates" "~202.50 BRL/month" "$out_nat_manual"

out_nat_default="$(printf '3\n\n\n\n\n\n\n' | "$TARGET_SCRIPT" --no-iac)"
assert_contains "NAT Gateway fallback defaults empty input to 0" "~0.00 BRL/month" "$out_nat_default"

# 3.4 VNet Peering
out_peering="$(printf '4\n\n\n\n\n' | "$TARGET_SCRIPT" --no-iac)"
assert_contains "VNet Peering fetches Egress price and calculates estimate" "~93.92 BRL/month" "$out_peering"

# 3.5 PostgreSQL Flexible Server (1: choice 6 | 2..6: region, sku, hours, gb, currency)
out_pg="$(printf '6\n\n\n\n\n\n' | "$TARGET_SCRIPT" --no-iac)"
assert_contains "PostgreSQL Flexible matches B1MS compute and calculates total" "~167.78 BRL/month" "$out_pg"

# 3.6 Terraform and Bicep stubs
out_tf="$("$TARGET_SCRIPT" --terraform "$TMP_DIR" 730)"
assert_contains "--terraform list VM" "azurerm_linux_virtual_machine.web" "$out_tf"
assert_contains "--terraform list Managed Disk" "azurerm_managed_disk.data" "$out_tf"

out_bicep="$("$TARGET_SCRIPT" --bicep "rg-test" "$TMP_DIR/main.bicep" 730)"
assert_contains "--bicep list VM" "Microsoft.Compute/virtualMachines" "$out_bicep"

echo ""
echo "Summary: $pass pass, $fail fail."
[[ "$fail" -eq 0 ]]
