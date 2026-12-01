@{
    Tags           = @('PREDICT')
    Entry          = 'main.bicep'
    StudentRegion  = 'whole-file'
    AnswerHeadings = @(
        '## Create new VM restore region'
        '## Replace existing if the VM is gone'
        '## Cross-region restore from a snapshot-tier point'
        '## Is Site Recovery failover automatic'
        '## Test failover and replication'
        '## Failback prerequisites'
    )
}
