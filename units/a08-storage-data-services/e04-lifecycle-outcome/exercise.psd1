@{
    Tags           = @('PREDICT')
    Entry          = 'main.bicep'
    StudentRegion  = 'whole-file'
    AnswerHeadings = @(
        '## logs/app.log at 10 days'
        '## logs/app.log at 45 days'
        '## logs/app.log at 100 days'
        '## logs/app.log at 400 days'
        '## data/app.log at 100 days'
        '## logs/app.log previous version at 20 days'
    )
}
