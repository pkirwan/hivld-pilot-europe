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

// verify CD4 data
replace firstcd4count = . if firstcd4date != . & (firstcd4date - dateofdiagnosis > 91 | firstcd4date - dateofdiagnosis < -14)

// generate mortality variable
//gen mortality = 1 if dateofdeath - dateofdiagnosis <=366

// for mortality and morbidity
gen mortality = 1 if dateofdeath - dateofdiagnosis <=366 | (dateofaidsdiagnosis - dateofdiagnosis <=366 & dateofaidsdiagnosis - dateofdiagnosis > 91)
replace mortality = 0 if mortality == .

// mortality

// Define common conditions as macros
// n.b. the more complex has_clinical definition is used (to adjust for conflicing evidence)
local late_diagnosis "(firstcd4count < 350 | (firstcd4count != . & dateofaidsdiagnosis - dateofdiagnosis <=91))"
local has_lab_markers "(strpos(recentinfectionlab, `"EV24ANT"') | strpos(recentinfectionlab, `"PCRAB"') | strpos(recentinfectionlab, `"RECTEST"'))"
local has_negtest "strpos(recentinfectionnegtest, `"NEGTEST"')"
local has_clinical "((strpos(recentinfectionclinical, `"PHI"') & recentinfectionlab != `"NA"') | (strpos(recentinfectionclinical, `"SEROILL"') & recentinfectionlab != `"NA"'))"

gen reclassify = 1 if `late_diagnosis' & (`has_lab_markers' | `has_negtest' | `has_clinical')

// yearofdiagnosis 2022 only (for 1 year follow-up)
keep if yearofdiagnosis == 2022
drop if country == "Germany" | country == "Italy"

tab mortality

// old definition

tab mortality if `late_diagnosis'

tab mortality if firstcd4count >= 350 & firstcd4count != . & dateofaidsdiagnosis - dateofdiagnosis > 91

// new definition

tab mortality if `late_diagnosis' & reclassify == .

tab mortality if (firstcd4count >= 350 & firstcd4count != . & dateofaidsdiagnosis - dateofdiagnosis > 91) | reclassify ==1

// reclassified people

tab mortality if `late_diagnosis' & reclassify == 1

// calculate confidence intervals
cii means 2955 66, poisson
cii means 1247 47, poisson
cii means 1095 2, poisson
cii means 1139 46, poisson
cii means 1203 3, poisson
cii means 108 1, poisson

cii means 1247 52, poisson
cii means 1139 51, poisson

iri 47 2 1247 1095, exact
iri 46 3 1139 1203, exact

iri 52 2 1247 1095, exact
iri 51 3 1139 1203, exact