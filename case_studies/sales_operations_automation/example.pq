// Requires the three named queries described in README.md.
let
    Lines = #table(type table [LineID = text, ProductID = text, NetCents = number], {
        {"SO-202501-004-01", "P-001", 9845},
        {"SO-202501-004-02", "P-005", 32175}
    }),
    Notes = #table({"Ref", "Message"}, {
        {"SO-202501-004-02", "Confirm delivery date"}
    }),
    Output = fnAddUniqueLookup(Lines, Notes, "LineID", "Ref", "Message", "Note")
in
    Output
