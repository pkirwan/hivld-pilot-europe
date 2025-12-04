/*

This file imports the cleaned data for all countries into an analysis dataset

*/

clear all

// Define the global filepath which is the main project directory
global filepath = "L:\AuditData\CHIP-Public Health-EuroTest\HIV late diagnosis multi-country pilot"
cd "${filepath}"
global reclass_sheet = "Reclassification table"

// load the data import and processing functions
qui do "Analysis/stata/import_functions.do"
qui do "Analysis/stata/processing_functions.do"

local countrylist = "Belgium Czechia Denmark Germany Greece Italy Netherlands Portugal Sweden"

foreach countryname of local countrylist {

global country = "`countryname'"

// append the cleaned data
append_data

}

// generate report
global country = "Overall"
copy_report "overall_report_template.xlsx"
data_completeness
recent_infection_markers
reclassification
country_reclassification
marker_completeness
transmission_route
country_demog

// transmission_age
transmission_age

// lab-only reclassification
global reclass_sheet = "Lab-only table"
keep if (strpos(recentinfectionlab, "RECTEST") | recentinfectionlab == "Not recent") & inlist(country, "Czechia", "Germany", "Italy")
reclassification
country_reclassification
