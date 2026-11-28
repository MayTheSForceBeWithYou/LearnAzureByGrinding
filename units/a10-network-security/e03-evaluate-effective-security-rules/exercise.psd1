@{
    Tags              = @('CLI', 'PORTAL', 'LAB')
    Entry             = 'main.ps1'
    Test              = 'main.tests.ps1'
    StudentRegion     = 'below-marker'
    StarterFailsTests = $true
    AnswerHeadings    = @(
        '## Effective security rules'
        '## IP flow verify'
    )
}
