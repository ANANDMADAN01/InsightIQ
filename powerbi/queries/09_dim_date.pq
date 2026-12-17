// Query: dim_date (852 rows: 2016-09-01 through 2018-12-31)
let
    StartDate = #date(2016, 9, 1),
    EndDate = #date(2018, 12, 31),
    DayCount = Duration.Days(EndDate - StartDate) + 1,
    DateList = List.Dates(StartDate, DayCount, #duration(1, 0, 0, 0)),
    BaseTable = Table.FromList(DateList, Splitter.SplitByNothing(), {"date"}, null, ExtraValues.Error),
    TypedDate = Table.TransformColumnTypes(BaseTable, {{"date", type date}}),
    AddDateKey = Table.AddColumn(TypedDate, "date_key", each Date.Year([date]) * 10000 + Date.Month([date]) * 100 + Date.Day([date]), Int64.Type),
    AddYear = Table.AddColumn(AddDateKey, "year", each Date.Year([date]), Int64.Type),
    AddQuarterNum = Table.AddColumn(AddYear, "quarter_num", each Date.QuarterOfYear([date]), Int64.Type),
    AddQuarter = Table.AddColumn(AddQuarterNum, "quarter", each "Q" & Text.From(Date.QuarterOfYear([date])), type text),
    AddYearQuarter = Table.AddColumn(AddQuarter, "year_quarter", each Text.From(Date.Year([date])) & "-Q" & Text.From(Date.QuarterOfYear([date])), type text),
    AddMonthNum = Table.AddColumn(AddYearQuarter, "month_num", each Date.Month([date]), Int64.Type),
    AddMonthName = Table.AddColumn(AddMonthNum, "month_name", each Date.MonthName([date]), type text),
    AddMonthShort = Table.AddColumn(AddMonthName, "month_short", each Text.Start(Date.MonthName([date]), 3), type text),
    AddYearMonth = Table.AddColumn(AddMonthShort, "year_month", each Date.ToText([date], "yyyy-MM"), type text),
    AddYearMonthSort = Table.AddColumn(AddYearMonth, "year_month_sort", each Date.Year([date]) * 100 + Date.Month([date]), Int64.Type),
    AddDayOfMonth = Table.AddColumn(AddYearMonthSort, "day_of_month", each Date.Day([date]), Int64.Type),
    AddDayOfWeekNum = Table.AddColumn(AddDayOfMonth, "day_of_week_num", each Date.DayOfWeek([date], Day.Monday) + 1, Int64.Type),
    AddDayName = Table.AddColumn(AddDayOfWeekNum, "day_name", each Date.DayOfWeekName([date]), type text),
    AddIsWeekend = Table.AddColumn(AddDayName, "is_weekend", each Date.DayOfWeek([date], Day.Monday) >= 5, type logical)
in
    AddIsWeekend

