// ============================================================
// Flight Data Analysis — Power Query (M) ETL Pipeline
// Consolidates all Excel workbooks in a source folder into a
// single cleaned dataset for analysis.
//
// Queries in this file:
//   1. FolderPath            — parameterised source folder
//   2. FlightDataset         — main query (ingest, combine, clean)
//   3. Transform File        — per-file transformation function
//   4. Sample File           — helper: example file for schema detection
//   5. Parameter1            — helper: binary parameter for the sample
//   6. Transform Sample File — helper: preview transform (auto-generated)
//
// Note: Power Query has no file import. To use this code, paste
// each query into its matching query via the Advanced Editor.
// ============================================================


// ------------------------------------------------------------
// 1. FolderPath (parameter)
// Single point of configuration — update this value to point
// at the raw data folder on your machine.
// ------------------------------------------------------------
"E:\FlightDataset-20260508T110319Z-3-001\FlightDataset" meta [IsParameterQuery=true, Type="Text", IsParameterQueryRequired=true]


// ------------------------------------------------------------
// 2. FlightDataset (main query)
// ------------------------------------------------------------
let
    // Ingest: list all files in the source folder
    Source = Folder.Files(FolderPath),
    #"Filtered Hidden Files1" = Table.SelectRows(Source, each [Attributes]?[Hidden]? <> true),

    // Keep only genuine workbooks; excludes Excel ~$ lock files and stray non-xlsx files
    #"Filtered Excel Files" = Table.SelectRows(#"Filtered Hidden Files1", each [Extension] = ".xlsx" and not Text.StartsWith([Name], "~$")),

    // Read each file; try/otherwise means one corrupt file yields null
    // instead of failing the entire refresh
    #"Invoke Custom Function1" = Table.AddColumn(#"Filtered Excel Files", "Transform File", each try #"Transform File"([Content]) otherwise null),

    // Audit point: select this step in the editor to inspect skipped
    // files ([Transform File] = null) before they are removed
    #"Removed Failed Files" = Table.SelectRows(#"Invoke Custom Function1", each [Transform File] <> null),

    // Keep Source.Name so every row retains lineage to its source file
    #"Renamed Columns1" = Table.RenameColumns(#"Removed Failed Files", {"Name", "Source.Name"}),
    #"Removed Other Columns1" = Table.SelectColumns(#"Renamed Columns1", {"Source.Name", "Transform File"}),

    // Combine all per-file tables into one dataset
    #"Expanded Table Column1" = Table.ExpandTableColumn(#"Removed Other Columns1", "Transform File", Table.ColumnNames(#"Transform File"(#"Sample File"))),
    #"Changed Type" = Table.TransformColumnTypes(#"Expanded Table Column1",{{"Source.Name", type text}, {"Date", Int64.Type}, {"Region", type text}, {"City", type text}, {"State", type text}, {"Airport Code", type text}, {"Customer", type text}, {"Email", type text}, {"Mobile Number", type text}, {"Age", Int64.Type}, {"Gender", type text}, {"Address", type text}, {"Pin Code", Int64.Type}, {"PNR", type text}, {"Airline", type text}, {"Aircraft Type", type text}, {"Category", type text}, {"Sub-Category", type text}, {"Flight Status", type text}, {"Flight Class", type text}, {"Seat Capacity", Int64.Type}, {"Seats Occupied", Int64.Type}, {"Seats Vacant", Int64.Type}, {"Cost per Seat (USD)", Int64.Type}, {"Revenue (USD)", Int64.Type}, {"Profit (USD)", Int64.Type}, {"Booking Website", type text}}),

    // Convert Date from Excel serial number to a proper date
    #"Changed Type1" = Table.TransformColumnTypes(#"Changed Type",{{"Date", type date}}),

    // Split combined Customer field into ID / first name / last name
    #"Split Column by Delimiter" = Table.SplitColumn(#"Changed Type1", "Customer", Splitter.SplitTextByDelimiter("-", QuoteStyle.Csv), {"Customer.1", "Customer.2", "Customer.3"}),
    #"Changed Type2" = Table.TransformColumnTypes(#"Split Column by Delimiter",{{"Customer.1", type text}, {"Customer.2", type text}, {"Customer.3", type text}}),
    #"Renamed Columns" = Table.RenameColumns(#"Changed Type2",{{"Customer.1", "CustomerID"}, {"Customer.2", "Customer.Firstname"}, {"Customer.3", "Customer.Lastname"}}),

    // Derived segmentation: Child (<6), Youth (<30), Adult (<60), SC (60+)
    #"Added Conditional Column" = Table.AddColumn(#"Renamed Columns", "Age Group", each if [Age] < 6 then "Child" else if [Age] < 30 then "Youth" else if [Age] < 60 then "Adult" else if [Age] >= 60 then "SC" else null),

    #"Reordered Columns" = Table.ReorderColumns(#"Added Conditional Column",{"Date", "Region", "City", "State", "Airport Code", "CustomerID", "Customer.Firstname", "Customer.Lastname", "Email", "Mobile Number", "Age", "Age Group", "Gender", "Address", "Pin Code", "PNR", "Airline", "Aircraft Type", "Category", "Sub-Category", "Flight Status", "Flight Class", "Seat Capacity", "Seats Occupied", "Seats Vacant", "Cost per Seat (USD)", "Revenue (USD)", "Profit (USD)", "Booking Website"})
in
    #"Reordered Columns"


// ------------------------------------------------------------
// 3. Transform File (function)
// Reads one workbook: first sheet, promote headers, apply types.
// ------------------------------------------------------------
let
    Source = (Parameter1 as binary) => let
        Source = Excel.Workbook(Parameter1, null, true),
        Custom1 = Source{0}[Data],
        #"Promoted Headers" = Table.PromoteHeaders(Custom1, [PromoteAllScalars=true]),
        #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Date", Int64.Type}, {"Region", type text}, {"City", type text}, {"State", type text}, {"Airport Code", type text}, {"Customer", type text}, {"Email", type text}, {"Mobile Number", type text}, {"Age", Int64.Type}, {"Gender", type text}, {"Address", type text}, {"Pin Code", Int64.Type}, {"PNR", type text}, {"Airline", type text}, {"Aircraft Type", type text}, {"Category", type text}, {"Sub-Category", type text}, {"Flight Status", type text}, {"Flight Class", type text}, {"Seat Capacity", Int64.Type}, {"Seats Occupied", Int64.Type}, {"Seats Vacant", Int64.Type}, {"Cost per Seat (USD)", Int64.Type}, {"Revenue (USD)", Int64.Type}, {"Profit (USD)", Int64.Type}, {"Booking Website", type text}})
    in
        #"Changed Type"
in
    Source


// ------------------------------------------------------------
// 4. Sample File (helper)
// ------------------------------------------------------------
let
    Source = Folder.Files(FolderPath),
    Navigation1 = Source{0}[Content]
in
    Navigation1


// ------------------------------------------------------------
// 5. Parameter1 (helper)
// ------------------------------------------------------------
#"Sample File" meta [IsParameterQuery=true, BinaryIdentifier=#"Sample File", Type="Binary", IsParameterQueryRequired=true]


// ------------------------------------------------------------
// 6. Transform Sample File (helper, auto-generated)
// ------------------------------------------------------------
let
    Source = Excel.Workbook(Parameter1, null, true),
    Custom1 = Source{0}[Data],
    #"Promoted Headers" = Table.PromoteHeaders(Custom1, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Date", Int64.Type}, {"Region", type text}, {"City", type text}, {"State", type text}, {"Airport Code", type text}, {"Customer", type text}, {"Email", type text}, {"Mobile Number", type text}, {"Age", Int64.Type}, {"Gender", type text}, {"Address", type text}, {"Pin Code", Int64.Type}, {"PNR", type text}, {"Airline", type text}, {"Aircraft Type", type text}, {"Category", type text}, {"Sub-Category", type text}, {"Flight Status", type text}, {"Flight Class", type text}, {"Seat Capacity", Int64.Type}, {"Seats Occupied", Int64.Type}, {"Seats Vacant", Int64.Type}, {"Cost per Seat (USD)", Int64.Type}, {"Revenue (USD)", Int64.Type}, {"Profit (USD)", Int64.Type}, {"Booking Website", type text}})
in
    #"Changed Type"
