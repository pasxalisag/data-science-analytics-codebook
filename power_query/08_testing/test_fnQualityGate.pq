let
    Pass = {"CRITICAL", "PASS"},
    Warn = {"WARNING", "FAIL"},
    Cases = {
        {"Clean", 24, {Pass}, true},
        {"Warning only fails", 24, {Pass, Warn}, true},
        {"Failed critical", 24, {Pass, {"CRITICAL", "FAIL"}}, false},
        {"Empty sales", 0, {Pass}, false},
        {"No rules", 24, {}, false},
        {"No critical rule", 24, {Warn}, false},
        {"Unknown severity", 24, {Pass, {"OTHER", "PASS"}}, false},
        {"Missing status", 24, {{"CRITICAL", null}}, false},
        {"Critical error", 24, {{"CRITICAL", "ERROR"}}, false},
        {"No data", 24, {{"CRITICAL", "NO DATA"}}, false}
    },
    Check = (c as list) as list =>
        let
            Actual = try fnQualityGate(#table({"Severity", "Status"}, c{2}), c{1}) otherwise null
        in
            {c{0}, c{3}, Actual, if Actual = null then "ERROR" else if Actual = c{3} then "PASS" else "FAIL"}
in
    #table({"Test", "Expected", "Actual", "Result"}, List.Transform(Cases, Check))
