BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
    $script:Raw = ConvertTo-Json $template -Depth 40 -Compress

    function script:Get-TagsJson([object]$Resource) {
        if ($null -eq $Resource.tags) { return '' }
        $Resource.tags | ConvertTo-Json -Depth 8 -Compress
    }

    function script:Test-UsesTagsParam([object]$Resource) {
        $tagsJson = script:Get-TagsJson $Resource
        ($tagsJson -match "parameters\('tags'\)") -or ($tagsJson -match 'union\(')
    }
}

Describe 'c3-e01-three-tier-app' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'has lagb-c3-vnet 10.30.0.0/16, inline snet-app-c3e01 10.30.1.0/24 and snet-data-c3e01 10.30.2.0/24, and empty nsg-app-c3e01 / nsg-data-c3e01' {
        $vnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks')
        $vnets.Count | Should -Be 1
        "$($vnets[0].Name)" | Should -Match 'lagb-c3-vnet'
        $childSubnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks/subnets')
        $childSubnets.Count | Should -Be 0
        $prefixes = @($vnets[0].Resource.properties.addressSpace.addressPrefixes)
        $prefixes.Count | Should -Be 1
        "$($prefixes[0])" | Should -Be '10.30.0.0/16'
        $inline = @($vnets[0].Resource.properties.subnets)
        $inline.Count | Should -Be 2
        $names = @($inline | ForEach-Object { "$($_.name)" })
        $names | Should -Contain 'snet-app-c3e01'
        $names | Should -Contain 'snet-data-c3e01'
        $appSubnet = @($inline | Where-Object { "$($_.name)" -eq 'snet-app-c3e01' })[0]
        $dataSubnet = @($inline | Where-Object { "$($_.name)" -eq 'snet-data-c3e01' })[0]
        "$($appSubnet.properties.addressPrefix)" | Should -Be '10.30.1.0/24'
        "$($dataSubnet.properties.addressPrefix)" | Should -Be '10.30.2.0/24'
        "$($appSubnet.properties.networkSecurityGroup.id)" | Should -Match 'networkSecurityGroups'
        "$($dataSubnet.properties.networkSecurityGroup.id)" | Should -Match 'networkSecurityGroups'
        $dataHasStorageEp = $false
        foreach ($se in @($dataSubnet.properties.serviceEndpoints)) {
            if ("$($se.service)" -eq 'Microsoft.Storage') { $dataHasStorageEp = $true }
        }
        $dataHasStorageEp | Should -BeTrue
        $nsgs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/networkSecurityGroups')
        $nsgNames = @($nsgs | ForEach-Object { "$($_.Name)" })
        ($nsgNames | Where-Object { $_ -match 'nsg-app-c3e01' }).Count | Should -BeGreaterThan 0
        ($nsgNames | Where-Object { $_ -match 'nsg-data-c3e01' }).Count | Should -BeGreaterThan 0
        foreach ($nsg in $nsgs) {
            $rules = $nsg.Resource.properties.securityRules
            if ($null -ne $rules) { @($rules).Count | Should -Be 0 }
            (script:Test-UsesTagsParam $nsg.Resource) | Should -BeTrue
        }
        (script:Test-UsesTagsParam $vnets[0].Resource) | Should -BeTrue
        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
    }

    It 'declares an F1 Linux plan asp-c3e01-* and app app-c3e01-* with HTTPS, TLS 1.2, FtpsOnly, and SystemAssigned identity' {
        $plans = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/serverfarms')
        $plans.Count | Should -Be 1
        "$($plans[0].Name)" | Should -Match 'asp-c3e01-'
        "$($plans[0].Resource.sku.name)" | Should -Be 'F1'
        "$($plans[0].Resource.kind)" | Should -Match 'linux'
        $reserved = $plans[0].Resource.properties.reserved
        if ($null -eq $reserved) { $reserved = $plans[0].Resource.properties.Reserved }
        "$reserved" | Should -Be 'True'
        $apps = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/sites')
        $apps.Count | Should -Be 1
        "$($apps[0].Name)" | Should -Match 'app-c3e01-'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.httpsOnly'; Value = $true }
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.siteConfig.minTlsVersion'; Value = '1.2' }
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.siteConfig.ftpsState'; Value = 'FtpsOnly' }
        ) | Should -BeNullOrEmpty
        $fx = "$($apps[0].Resource.properties.siteConfig.linuxFxVersion)"
        $fx | Should -Not -BeNullOrEmpty
        "$($apps[0].Resource.properties.serverFarmId)" | Should -Match 'serverfarms'
        "$($apps[0].Resource.identity.type)" | Should -Match 'SystemAssigned'
        $vnetInt = "$($apps[0].Resource.properties.virtualNetworkSubnetId)$($apps[0].Resource.properties.siteConfig.vnetName)"
        $vnetInt | Should -Not -Match 'subnets'
        $bindings = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/sites/hostNameBindings')
        $bindings.Count | Should -Be 0
        (script:Test-UsesTagsParam $plans[0].Resource) | Should -BeTrue
        (script:Test-UsesTagsParam $apps[0].Resource) | Should -BeTrue
        $script:Raw | Should -Not -Match 'Microsoft.Compute/virtualMachines'
    }

    It 'is StorageV2 Standard_LRS with HTTPS, TLS1_2, no public blobs, no shared key, Deny plus AzureServices and a VNet rule' {
        $st = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts')
        $st.Count | Should -Be 1
        "$($st[0].Name)" | Should -Match 'lagb'
        "$($st[0].Name)" | Should -Not -Match '-'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'kind'; Value = 'StorageV2' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'sku.name'; Value = 'Standard_LRS' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.supportsHttpsTrafficOnly'; Value = $true }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.minimumTlsVersion'; Value = 'TLS1_2' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowBlobPublicAccess'; Value = $false }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowSharedKeyAccess'; Value = $false }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.networkAcls.defaultAction'; Value = 'Deny' }
        ) | Should -BeNullOrEmpty
        $bypass = Get-PropertyValue -Object $st[0].Resource -Path 'properties.networkAcls.bypass'
        $bypass.Found | Should -BeTrue
        "$($bypass.Value)" | Should -Match 'AzureServices'
        $vnetRules = @($st[0].Resource.properties.networkAcls.virtualNetworkRules)
        $vnetRules.Count | Should -BeGreaterThan 0
        (script:Test-UsesTagsParam $st[0].Resource) | Should -BeTrue
    }

    It 'wires law-c3e01, ag-c3e01, diag-c3e01 on the storage account, and alert-c3e01-avail scoped to that account' {
        $laws = @(Get-TemplateResources -Template $template -Type 'Microsoft.OperationalInsights/workspaces')
        $laws.Count | Should -Be 1
        "$($laws[0].Name)" | Should -Match 'law-c3e01'
        "$($laws[0].Resource.properties.sku.name)" | Should -Be 'PerGB2018'
        $retention = $laws[0].Resource.properties.retentionInDays
        [int]$retention | Should -Be 30
        (script:Test-UsesTagsParam $laws[0].Resource) | Should -BeTrue

        $ags = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/actionGroups')
        $ags.Count | Should -Be 1
        "$($ags[0].Name)" | Should -Match 'ag-c3e01'
        "$($ags[0].Resource.location)" | Should -Match 'global'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Insights/actionGroups'; Path = 'properties.enabled'; Value = $true }
        ) | Should -BeNullOrEmpty
        $script:Raw | Should -Match "parameters\('contactEmail'\)|contactEmail"
        (script:Test-UsesTagsParam $ags[0].Resource) | Should -BeTrue

        $diags = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/diagnosticSettings')
        $diags.Count | Should -BeGreaterOrEqual 1
        "$($diags[0].Name)" | Should -Match 'diag-c3e01'
        $ws = Get-PropertyValue -Object $diags[0].Resource -Path 'properties.workspaceId'
        $ws.Found | Should -BeTrue
        "$($ws.Value)" | Should -Match 'workspaces'
        $metrics = @($diags[0].Resource.properties.metrics)
        $metrics.Count | Should -BeGreaterThan 0
        "$($metrics[0].category)" | Should -Be 'AllMetrics'
        "$($metrics[0].enabled)" | Should -Match 'True|true'
        $script:Raw | Should -Match 'scope'

        $alerts = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/metricAlerts')
        $alerts.Count | Should -Be 1
        "$($alerts[0].Name)" | Should -Match 'alert-c3e01-avail'
        "$($alerts[0].Resource.location)" | Should -Match 'global'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Insights/metricAlerts'; Path = 'properties.enabled'; Value = $true }
            @{ ResourceType = 'Microsoft.Insights/metricAlerts'; Path = 'properties.evaluationFrequency'; Value = 'PT5M' }
            @{ ResourceType = 'Microsoft.Insights/metricAlerts'; Path = 'properties.windowSize'; Value = 'PT5M' }
        ) | Should -BeNullOrEmpty
        $scopes = @($alerts[0].Resource.properties.scopes)
        $scopes.Count | Should -BeGreaterThan 0
        "$($scopes[0])" | Should -Match 'storageAccounts'
        $alertJson = ConvertTo-Json $alerts[0].Resource -Depth 20 -Compress
        $alertJson | Should -Match 'Availability'
        $alertJson | Should -Match 'Microsoft.Storage/storageAccounts'
        $alertJson | Should -Match 'LessThan'
        $alertJson | Should -Match '"threshold":100'
        $alertJson | Should -Match 'Average'
        $alertJson | Should -Match 'StaticThresholdCriterion'
        $alertJson | Should -Match 'actionGroupId'
        (script:Test-UsesTagsParam $alerts[0].Resource) | Should -BeTrue
    }

    It 'declares Backup vault bv-c3e01 LocallyRedundant and policy pol-c3e01-blob with OperationalStore P30D, and no backup instance' {
        $vaults = @(Get-TemplateResources -Template $template -Type 'Microsoft.DataProtection/backupVaults')
        $vaults.Count | Should -Be 1
        "$($vaults[0].Name)" | Should -Match 'bv-c3e01'
        "$($vaults[0].Resource.identity.type)" | Should -Match 'SystemAssigned'
        $settings = @($vaults[0].Resource.properties.storageSettings)
        $settings.Count | Should -BeGreaterThan 0
        "$($settings[0].datastoreType)" | Should -Be 'VaultStore'
        "$($settings[0].type)" | Should -Be 'LocallyRedundant'
        (script:Test-UsesTagsParam $vaults[0].Resource) | Should -BeTrue

        $policies = @(Get-TemplateResources -Template $template -Type 'Microsoft.DataProtection/backupVaults/backupPolicies')
        $policies.Count | Should -Be 1
        "$($policies[0].Name)" | Should -Match 'pol-c3e01-blob'
        $polJson = ConvertTo-Json $policies[0].Resource -Depth 30 -Compress
        $polJson | Should -Match 'Microsoft.Storage/storageAccounts/blobServices'
        $polJson | Should -Match 'OperationalStore'
        $polJson | Should -Match 'P30D'
        $polJson | Should -Match 'BackupPolicy'
        $instances = @(Get-TemplateResources -Template $template -Type 'Microsoft.DataProtection/backupVaults/backupInstances')
        $instances.Count | Should -Be 0
    }
}
