# Tabulate the falls of a coin

Builds a sortable table of the falls of
[`compute_drawdown_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_analysis.md),
the deepest first, with the numbers of the chart of
[`plot_drawdowns()`](https://sedzinfo.github.io/golemcrypto/reference/plot_drawdowns.md).

## Usage

``` r
generate_drawdown_table(analysis)
```

## Arguments

- analysis:

  the result of
  [`compute_drawdown_analysis()`](https://sedzinfo.github.io/golemcrypto/reference/compute_drawdown_analysis.md)

## Value

DT datatable

## Details

The fall is shaded red, more strongly the deeper it is, and the current
fall, which has not gotten back to its high, is in bold.

## Examples

``` r
set.seed(1)
prices <- data.frame(
  name = "Alpha",
  name_symbol = "Alpha (A)",
  timestamp = as.Date("2024-01-01") + 0:999,
  close = 100 * exp(cumsum(rnorm(1000, mean = 0.001, sd = 0.02)))
)
generate_drawdown_table(
  analysis = compute_drawdown_analysis(history = prices)
)

{"x":{"filter":"none","vertical":false,"data":[[1,2,3],["2025-09-21","2025-02-24","2024-05-05"],[226.2176022183962,225.5344878421519,150.7442565200743],["2025-12-08","2025-04-03","2024-06-07"],[146.4023146814422,168.797477472262,114.6377398481422],[-35.28252742237906,-25.15668929959808,-23.95216740289132],[78,38,33],["2026-08-05","2025-09-21","2024-07-21"],[240,171,44],[318,209,77],[false,false,false]],"container":"<table class=\"display\">\n  <thead>\n    <tr>\n      <th>#<\/th>\n      <th>Peak<\/th>\n      <th>High<\/th>\n      <th>Trough<\/th>\n      <th>Low<\/th>\n      <th>Fall<\/th>\n      <th>Days to trough<\/th>\n      <th>Back at high<\/th>\n      <th>Days to recover<\/th>\n      <th>Days in all<\/th>\n      <th>ongoing<\/th>\n    <\/tr>\n  <\/thead>\n<\/table>","options":{"dom":"t","pageLength":20,"columnDefs":[{"targets":5,"render":"function(data, type, row, meta) {\n    return type !== 'display' ? data : DTWidget.formatCurrency(data, \"%\", 1, 3, \",\", \".\", false, null);\n  }"},{"targets":[2,4],"render":"function(data, type) {\n  if (type !== 'display' || data === null) return data;\n  var x = Number(data);\n  if (x >= 1000) return '$' + x.toLocaleString('en-US', {maximumFractionDigits: 0});\n  if (x >= 1) return '$' + x.toLocaleString('en-US', {minimumFractionDigits: 2, maximumFractionDigits: 2});\n  return '$' + Number(x.toPrecision(4)).toLocaleString('en-US', {maximumSignificantDigits: 4});\n}"},{"targets":7,"render":"function(data, type) { return type === 'display' && data === null ? 'not yet' : data; }"},{"targets":[6,8,9],"render":"function(data, type) {\n  if (type !== 'display') return data;\n  return data === null ? '\\u2013' : Number(data).toLocaleString('en-US');\n}"},{"targets":10,"visible":false},{"targets":[0,2,4,5,6,8,9],"className":"dt-right"},{"name":"#","targets":0},{"name":"Peak","targets":1},{"name":"High","targets":2},{"name":"Trough","targets":3},{"name":"Low","targets":4},{"name":"Fall","targets":5},{"name":"Days to trough","targets":6},{"name":"Back at high","targets":7},{"name":"Days to recover","targets":8},{"name":"Days in all","targets":9},{"name":"ongoing","targets":10}],"order":[],"autoWidth":false,"orderClasses":false,"lengthMenu":[10,20,25,50,100],"rowCallback":"function(row, data, displayNum, displayIndex, dataIndex) {\nvar value=data[5]; $(this.api().cell(row, 5).node()).css({'background-color':isNaN(parseFloat(value)) ? '' : value <= -90 ? \"rgba(220,53,69,0.750)\" : value <= -80 ? \"rgba(220,53,69,0.675)\" : value <= -70 ? \"rgba(220,53,69,0.600)\" : value <= -60 ? \"rgba(220,53,69,0.525)\" : value <= -50 ? \"rgba(220,53,69,0.450)\" : value <= -40 ? \"rgba(220,53,69,0.375)\" : value <= -30 ? \"rgba(220,53,69,0.300)\" : value <= -20 ? \"rgba(220,53,69,0.225)\" : value <= -10 ? \"rgba(220,53,69,0.150)\" : \"rgba(220,53,69,0.075)\"});\nvar value=data[10]; $(this.api().cell(row, 0).node()).css({'font-weight':value == true ? \"bold\" : null});\nvar value=data[10]; $(this.api().cell(row, 1).node()).css({'font-weight':value == true ? \"bold\" : null});\nvar value=data[10]; $(this.api().cell(row, 2).node()).css({'font-weight':value == true ? \"bold\" : null});\nvar value=data[10]; $(this.api().cell(row, 3).node()).css({'font-weight':value == true ? \"bold\" : null});\nvar value=data[10]; $(this.api().cell(row, 4).node()).css({'font-weight':value == true ? \"bold\" : null});\nvar value=data[10]; $(this.api().cell(row, 5).node()).css({'font-weight':value == true ? \"bold\" : null});\nvar value=data[10]; $(this.api().cell(row, 6).node()).css({'font-weight':value == true ? \"bold\" : null});\nvar value=data[10]; $(this.api().cell(row, 7).node()).css({'font-weight':value == true ? \"bold\" : null});\nvar value=data[10]; $(this.api().cell(row, 8).node()).css({'font-weight':value == true ? \"bold\" : null});\nvar value=data[10]; $(this.api().cell(row, 9).node()).css({'font-weight':value == true ? \"bold\" : null});\nvar value=data[10]; $(this.api().cell(row, 10).node()).css({'font-weight':value == true ? \"bold\" : null});\n}"},"selection":{"mode":"none","selected":null,"target":"row","selectable":null}},"evals":["options.columnDefs.0.render","options.columnDefs.1.render","options.columnDefs.2.render","options.columnDefs.3.render","options.rowCallback"],"jsHooks":[]}
```
