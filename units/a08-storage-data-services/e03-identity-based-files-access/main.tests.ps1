BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a08-e03-identity-based-files-access' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'is StorageV2 with HTTPS, no shared key, course tags, and Entra Kerberos on the account' {
        $st = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts')
        $st.Count | Should -Be 1
        "$($st[0].Name)" | Should -Match 'lagb'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'kind'; Value = 'StorageV2' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'sku.name'; Value = 'Standard_LRS' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.supportsHttpsTrafficOnly'; Value = $true }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.minimumTlsVersion'; Value = 'TLS1_2' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowBlobPublicAccess'; Value = $false }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowSharedKeyAccess'; Value = $false }
        ) | Should -BeNullOrEmpty

        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = $st[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $tagsJson | Should -Match "parameters\('tags'\)"

        $dso = Get-PropertyValue -Object $st[0].Resource -Path 'properties.azureFilesIdentityBasedAuthentication.directoryServiceOptions'
        $dso.Found | Should -BeTrue
        "$($dso.Value)" | Should -Match 'AADKERB|AADDS|AD'
    }

    It 'declares a file share' {
        $sh = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts/fileServices/shares')
        $sh.Count | Should -BeGreaterThan 0
    }

    It 'assigns Storage File Data SMB Share Contributor to the group, with a guid seed from ids and params' {
        $ra = @(Get-TemplateResources -Template $template -Type 'Microsoft.Authorization/roleAssignments')
        $ra.Count | Should -BeGreaterThan 0
        $raw = ConvertTo-Json $template -Depth 40 -Compress
        $raw | Should -Match '0c867c2a-1d8c-454a-a3db-ab2ea1bdc8bb'
        $n = [string]$ra[0].Name
        $n | Should -Match '\[guid\('
        $n | Should -Not -Match 'newGuid\('
        $n | Should -Not -Match 'properties\.principalId'
        $n | Should -Match 'groupObjectId'
        $pt = Get-PropertyValue -Object $ra[0].Resource -Path 'properties.principalType'
        $pt.Found | Should -BeTrue
        "$($pt.Value)" | Should -Match 'Group'
        $principalIdProp = Get-PropertyValue -Object $ra[0].Resource -Path 'properties.principalId'
        $principalIdProp.Found | Should -BeTrue
        "$($principalIdProp.Value)" | Should -Match 'groupObjectId'
    }
}
