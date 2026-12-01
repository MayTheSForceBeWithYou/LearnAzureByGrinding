@{
    Tags           = @('PREDICT')
    Entry          = 'main.bicep'
    StudentRegion  = 'whole-file'
    AnswerHeadings = @(
        '## Idle web'
        '## Idle api'
        '## Idle worker'
        '## Scale to zero'
        '## Web when concurrent HTTP requests exceed 20'
        '## Api when concurrent HTTP requests stay at 10'
        '## Worker when concurrent HTTP requests exceed 50'
    )
}
