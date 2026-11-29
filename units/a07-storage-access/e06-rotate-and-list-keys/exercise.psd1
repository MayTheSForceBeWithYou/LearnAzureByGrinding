@{
    Tags              = @('CLI')
    Entry             = 'main.ps1'
    Test              = 'main.tests.ps1'
    StudentRegion     = 'below-marker'
    StarterFailsTests = $true
    AnswerHeadings    = @(
        '## Switch clients to the secondary'
        '## Regenerate the primary'
        '## Switch clients to the new primary'
        '## Regenerate the secondary'
    )
}
