let
    Source = Excel.CurrentWorkbook(){[Name = "tblOriginal"]}[Content],
    NoDuplicates = Table.Distinct(Source),
    DroppedColumns = Table.RemoveColumns(NoDuplicates, {"row_id", "postal_code", "notes"}),
    Renamed = Table.RenameColumns(DroppedColumns, {
        {"order_id", "Order ID"}, {"order_date", "Order Date"}, {"ship_date", "Ship Date"},
        {"customer_id", "Customer ID"}, {"customer_name", "Customer Name"}, {"segment", "Segment"},
        {"region", "Region"}, {"city", "City"}, {"category", "Category"}, {"sub_category", "Sub-Category"},
        {"product_name", "Product Name"}, {"quantity", "Quantity"}, {"unit_price", "Unit Price"},
        {"discount", "Discount"}, {"sales", "Sales"}, {"profit", "Profit"}
    }),
    fxClean = (v as any) as any =>
        if v is text then
            (let t = Text.Combine(List.Select(Text.Split(Text.Trim(Text.Clean(v)), " "), each _ <> ""), " ")
             in if t = "" then null else t)
        else v,
    TextCols = {"Order ID", "Customer ID", "Customer Name", "Segment", "Region", "City", "Category", "Sub-Category", "Product Name"},
    Trimmed = Table.TransformColumns(Renamed, List.Transform(TextCols, (c) => {c, fxClean, type nullable text})),
    ProperCols = {"Customer Name", "Segment", "Region", "City", "Category", "Sub-Category", "Product Name"},
    Standardized = Table.TransformColumns(Trimmed, List.Transform(ProperCols, (c) => {c, Text.Proper, type nullable text})),
    UpperIds = Table.TransformColumns(Standardized, {{"Order ID", Text.Upper, type nullable text}, {"Customer ID", Text.Upper, type nullable text}}),
    fxToDate = (v as any) as nullable date =>
        if v = null then null
        else if v is datetime then DateTime.Date(v)
        else if v is date then v
        else try Date.FromText(Text.Trim(Text.From(v)), [Format = "yyyy-MM-dd", Culture = "en-US"])
             otherwise try Date.FromText(Text.Trim(Text.From(v)), [Format = "dd/MM/yyyy", Culture = "en-US"])
             otherwise null,
    FixedDates = Table.TransformColumns(UpperIds, {{"Order Date", fxToDate, type nullable date}, {"Ship Date", fxToDate, type nullable date}}),
    Typed = Table.TransformColumnTypes(FixedDates, {{"Quantity", Int64.Type}, {"Unit Price", type number}, {"Discount", type number}, {"Sales", type number}, {"Profit", type number}}, "en-US"),
    NoErrors = Table.ReplaceErrorValues(Typed, {{"Quantity", null}, {"Unit Price", null}, {"Discount", null}, {"Sales", null}, {"Profit", null}}),
    CustomerNames = Table.Group(NoErrors, {"Customer ID"}, {{"Known Name", each List.First(List.RemoveNulls([Customer Name])), type nullable text}}),
    WithNames = Table.NestedJoin(NoErrors, {"Customer ID"}, CustomerNames, {"Customer ID"}, "NameLookup", JoinKind.LeftOuter),
    ExpandedNames = Table.ExpandTableColumn(WithNames, "NameLookup", {"Known Name"}),
    ProductPrices = Table.Group(ExpandedNames, {"Product Name"}, {{"Known Price", each List.Max([Unit Price]), type nullable number}}),
    WithPrices = Table.NestedJoin(ExpandedNames, {"Product Name"}, ProductPrices, {"Product Name"}, "PriceLookup", JoinKind.LeftOuter),
    ExpandedPrices = Table.ExpandTableColumn(WithPrices, "PriceLookup", {"Known Price"}),
    CityToRegion = [Cairo = "Greater Cairo", Giza = "Greater Cairo", Alexandria = "Alexandria", Mansoura = "Delta", Tanta = "Delta", Aswan = "Upper Egypt", Luxor = "Upper Egypt", Assiut = "Upper Egypt", #"Port Said" = "Canal", Suez = "Canal"],
    FixedNames = Table.AddColumn(ExpandedPrices, "Customer Name Fixed", each if [Customer Name] <> null then [Customer Name] else if [Known Name] <> null then [Known Name] else "Unknown Customer", type text),
    FixedPrices = Table.AddColumn(FixedNames, "Unit Price Fixed", each if [Unit Price] <> null then [Unit Price] else [Known Price], type nullable number),
    FixedRegion = Table.AddColumn(FixedPrices, "Region Fixed", each if [Region] <> null then [Region] else if [City] = null then "Unknown" else Record.FieldOrDefault(CityToRegion, [City], "Unknown"), type text),
    FixedDiscount = Table.AddColumn(FixedRegion, "Discount Fixed", each if [Discount] = null then 0 else [Discount], type number),
    ValidRows = Table.SelectRows(FixedDiscount, each [Quantity] <> null and [Quantity] > 0 and [Unit Price Fixed] <> null and [Unit Price Fixed] > 0),
    FixedSales = Table.AddColumn(ValidRows, "Sales Fixed", each if [Sales] = null then Number.Round([Quantity] * [Unit Price Fixed] * (1 - [Discount Fixed]), 2) else [Sales], type number),
    DroppedOld = Table.RemoveColumns(FixedSales, {"Customer Name", "Region", "Unit Price", "Discount", "Sales", "Known Name", "Known Price"}),
    RenamedFixed = Table.RenameColumns(DroppedOld, {{"Customer Name Fixed", "Customer Name"}, {"Region Fixed", "Region"}, {"Unit Price Fixed", "Unit Price"}, {"Discount Fixed", "Discount"}, {"Sales Fixed", "Sales"}}),
    Ordered = Table.ReorderColumns(RenamedFixed, {"Order ID", "Order Date", "Ship Date", "Customer ID", "Customer Name", "Segment", "Region", "City", "Category", "Sub-Category", "Product Name", "Quantity", "Unit Price", "Discount", "Sales", "Profit"}),
    AddYear = Table.AddColumn(Ordered, "Order Year", each Date.Year([Order Date]), Int64.Type),
    AddQuarter = Table.AddColumn(AddYear, "Order Quarter", each "Q" & Text.From(Date.QuarterOfYear([Order Date])), type text),
    AddMonth = Table.AddColumn(AddQuarter, "Order Month", each Date.StartOfMonth([Order Date]), type date),
    AddShipDays = Table.AddColumn(AddMonth, "Days to Ship", each Duration.Days([Ship Date] - [Order Date]), Int64.Type),
    Sorted = Table.Sort(AddShipDays, {{"Order Date", Order.Ascending}, {"Order ID", Order.Ascending}})
in
    Sorted
