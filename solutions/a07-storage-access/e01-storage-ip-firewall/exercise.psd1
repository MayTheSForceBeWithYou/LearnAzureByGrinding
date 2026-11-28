@{
    Tags           = @('WRITE', 'CLI')
    Entry          = 'main.bicep'
    Test           = 'main.tests.ps1'
    StudentRegion  = 'below-marker'
    ExpectResources = @('Microsoft.Storage/storageAccounts')
    AnswerHeadings = @('## network-rule list', '## networkRuleSet')
}
