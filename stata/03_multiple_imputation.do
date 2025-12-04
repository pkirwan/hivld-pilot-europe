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

global country = "Overall"

// verify CD4 data
replace firstcd4count = . if firstcd4date != . & (firstcd4date - dateofdiagnosis > 91 | firstcd4date - dateofdiagnosis < -14)

// Define common conditions as macros
// n.b. the more complex has_clinical definition is used (to adjust for conflicing evidence)
gen ld = 0 if firstcd4count != .
replace ld = 1 if (firstcd4count < 350 | (firstcd4count != . & dateofaidsdiagnosis - dateofdiagnosis <= 91))

gen has_lab_markers = 1 if (strpos(recentinfectionlab, "EV24ANT") | strpos(recentinfectionlab, "PCRAB") | strpos(recentinfectionlab, "RECTEST"))
replace has_lab_markers = 0 if recentinfectionlab == "NA" | recentinfectionlab == "Not recent"
gen has_negtest = 1 if strpos(recentinfectionnegtest, "NEGTEST")
replace has_negtest = 0 if has_negtest ==.
gen has_clinical = 1 if ((strpos(recentinfectionclinical, "PHI") & recentinfectionlab != "Not recent") | (strpos(recentinfectionclinical, "SEROILL") & recentinfectionlab != "Not recent"))
replace has_clinical = 0 if has_clinical ==. & recentinfectionclinical != ""

gen reclassify = 0 if ld == 1
replace reclassify = 1 if ld == 1 & (has_lab_markers==1 | has_negtest==1 | has_clinical==1)

gen agecat = 1 if agecategory == "15-24"
replace agecat = 2 if agecategory == "25-34"
replace agecat = 3 if agecategory == "35-44" 
replace agecat = 4 if agecategory == "45-54"
replace agecat = 5 if agecategory == "55-64" | agecategory == "65+"
//replace agecat = 6 if agecategory == "65+"

gen msm = 0 if transmission != ""
replace msm = 1 if transmission == "MSM"
//replace msm = 2 if transmission == "HETERO"

gen gendercat = 1 if gender == "M"
replace gendercat = 0 if gender == "F"

gen regioncat = 0 if regionoforigin != ""
replace regioncat = 1 if regionoforigin == "REPCOUNTRY"
replace regioncat = 2 if regionoforigin == "SUBAFR"
replace regioncat = 3 if regionoforigin == "LATAM"
replace regioncat = 4 if regionoforigin == "EASTEUR"

encode country, gen(countrycat)
keep ld reclassify agecat regioncat countrycat country msm gendercat

mi set wide
mi register imputed ld
mi register imputed agecat
mi register imputed msm
mi register imputed regioncat
mi register imputed reclassify
mi register imputed gendercat

mi update

// First impute ld only
// mi impute chained (logit) ld agecat msm regioncat, add(150) by(countrycat) force

//with three agecats
mi impute chained ///
    (mlogit) regioncat ///
    (ologit) agecat ///
    (logit, omit(i.msm)) gendercat ///
	(logit) msm ld, ///
    add(50) by(countrycat) force augment
	
// Then impute reclassify only for cases where ld = 1 (late diagnoses)
forvalues i = 101/150 {
    mi impute monotone (logit) reclassify = agecat msm regioncat gendercat if _`i'_ld == 1, replace by(countrycat) noisily force augment
}

save "${filepath}/Analysis/processed_data/mi_150.dta", replace

// Remove imputed values where ld != 1
forvalues i = 1/150 {
	replace _`i'_reclassify = . if _`i'_ld != 1
}

mi estimate: total ld, over(countrycat)
how_many_imputations

mi estimate, esampvaryok: total reclassify, over(countrycat)
how_many_imputations

mi estimate, esampvaryok: ratio reclassify ld, over(countrycat)
how_many_imputations

// Number imputed
bysort countrycat: mdesc agecat gendercat msm regioncat ld
