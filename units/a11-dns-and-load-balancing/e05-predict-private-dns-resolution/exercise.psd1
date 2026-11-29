@{
    Tags           = @('PREDICT')
    Entry          = 'main.bicep'
    StudentRegion  = 'whole-file'
    AnswerHeadings = @(
        '## api01.svc.lagb.internal from vnet-a11e05-hub'
        '## api01.svc.lagb.internal from vnet-a11e05-app'
        '## api01.svc.lagb.internal from vnet-a11e05-ops'
        '## sql01.data.lagb.internal from vnet-a11e05-hub'
        '## sql01.data.lagb.internal from vnet-a11e05-app'
        '## sql01.data.lagb.internal from vnet-a11e05-ops'
        '## Auto-registration'
    )
}
