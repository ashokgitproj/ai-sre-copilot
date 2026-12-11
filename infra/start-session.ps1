. "$PSScriptRoot\env.ps1"

$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")

# 1. Azure login check
$null = az account show 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Not logged in. Run: az login --tenant <your tenant id>  then re-run this script."
    return
}

# 2. Cluster power state
$state = az aks show -g $RG -n $AKS --query powerState.code -o tsv
if ($state -ne "Running") {
    Write-Host "Cluster is $state. Starting it (about 5 minutes)..."
    az aks start -g $RG -n $AKS
}

# 3. API server allow-list
$MYIP = (curl.exe -s https://api.ipify.org).Trim()
if (-not $MYIP) { Write-Host "Could not detect your public IP"; return }
$ranges = az aks show -g $RG -n $AKS --query "apiServerAccessProfile.authorizedIpRanges" -o json | ConvertFrom-Json
if ($ranges -notcontains "$MYIP/32") {
    Write-Host "IP changed to $MYIP. Updating the allow-list (1-2 minutes)..."
    az aks update -g $RG -n $AKS --api-server-authorized-ip-ranges "$MYIP/32" -o none
} else {
    Write-Host "Allow-list already contains $MYIP"
}
# 3b. NSG web rule
$nsgSrc = az network nsg rule show -g $RG --nsg-name nsg-spoke-aks -n allow-web-from-my-ip --query sourceAddressPrefix -o tsv
if ($nsgSrc -ne "$MYIP/32") {
    Write-Host "Updating the NSG web rule to $MYIP ..."
    az network nsg rule update -g $RG --nsg-name nsg-spoke-aks -n allow-web-from-my-ip --source-address-prefixes "$MYIP/32" -o none
} else {
    Write-Host "NSG web rule already allows $MYIP"
}

# 4. Health summary
kubectl get nodes
kubectl get pods -n shop
kubectl get svc -n aks-istio-ingress