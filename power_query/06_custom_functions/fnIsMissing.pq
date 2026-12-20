(value as any) as logical =>
    if value = null then true
    else if value is text then Text.Trim(value) = ""
    else false
