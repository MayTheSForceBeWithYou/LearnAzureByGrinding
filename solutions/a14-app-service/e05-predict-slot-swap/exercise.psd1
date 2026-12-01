@{
    Tags           = @('PREDICT')
    Entry          = 'main.bicep'
    StudentRegion  = 'whole-file'
    AnswerHeadings = @(
        '## Production FEATURE_FLAG after swap'
        '## Production DB_HOST after swap'
        '## Production SLOT_ROLE after swap'
        '## Staging FEATURE_FLAG after swap'
        '## Staging DB_HOST after swap'
        '## Staging SLOT_ROLE after swap'
        '## Which settings follow the content'
        '## Which settings stay with the slot'
    )
}
