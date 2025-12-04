/*

This file imports and the data for a country, performs basic cleaning, and saves the data in a standard format

*/

clear all

// Define the global filepath which is the main project directory
global filepath = "L:\AuditData\CHIP-Public Health-EuroTest\HIV late diagnosis multi-country pilot"
cd "${filepath}"
global reclass_sheet = "Reclassification table"

// load the data import and processing functions
qui do "Analysis/stata/import_functions.do"
qui do "Analysis/stata/processing_functions.do"

// Define the country names
local countrylist = "Belgium Czechia Denmark Germany Greece Italy Netherlands Portugal Sweden"

foreach countryname of local countrylist {

clear
global country = "`countryname'"
//global country = "Netherlands"

qui do "${filepath}/Analysis/stata/date_format.do"

// uncomment to import, clean, and save the data
import_data
clean_data
save_data

// generate report
copy_report "country_report_template.xlsx"
load_data
data_completeness
recent_infection_markers
reclassification

}