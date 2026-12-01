@{
    Tags           = @('EXPLAIN', 'LAB')
    Entry          = 'main.bicep'
    StudentRegion  = 'whole-file'
    AnswerHeadings = @(
        '## Vault region versus source region'
        '## Cache storage region'
        '## Failover is not automatic'
        '## Test failover versus planned failover'
        '## Reprotect and failback'
        '## Cost of leaving replication on'
    )
}
