@{
    Tags           = @('PREDICT')
    Entry          = 'main.bicep'
    StudentRegion  = 'whole-file'
    AnswerHeadings = @(
        '## Inbound 443 from VirtualNetwork to web NIC'
        '## Inbound 443 from Internet to web NIC'
        '## Inbound 22 from VirtualNetwork to web NIC'
        '## Outbound 1433 from web NIC to db ASG'
        '## Outbound 80 from web NIC to Internet'
        '## Inbound 1433 from Internet to web NIC'
    )
}
