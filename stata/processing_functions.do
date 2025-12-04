
/*
This file defines a data_completeness function which is used to check data completeness for a country, e.g.

data_completeness "Italy"
*/

// Install mdesc if not already available
// ssc inst mdesc

// user-defined mmdesc program to check completeness and capture the output
cap program drop mmdesc

program mmdesc, rclass byable(recall)
syntax [varlist] [if] [in]
tempvar touse
mark `touse' `if' `in'
local nvars : word count `varlist' 
tempname matrix 
matrix `matrix' = J(`nvars', 3, .) 
tempname complete
matrix `complete' = J(`nvars', 1, .)
local i = 1 
quietly foreach var of local varlist {
    count if missing(`var') & `touse' 
    matrix `matrix'[`i', 1] = r(N) 
    count if `touse'
    matrix `matrix'[`i', 2] = r(N) 
    matrix `matrix'[`i', 3] = `matrix'[`i',1] / `matrix'[`i',2] * 100
	matrix `complete'[`i', 1] = `matrix'[`i', 2] - `matrix'[`i', 1]
    local ++i  
}
matrix rownames `complete' = `varlist'                     
//matrix colnames `complete' = Missing Total Missing/Total 
matrix colnames `complete' = Complete
matrix list `complete', noheader 
return matrix table = `complete'
end

cap program drop load_data

program load_data 
	cd "${filepath}\Analysis\processed_data"
	di "Opening data for ${country}"
	use "${country}.dta", clear
end

cap program drop append_data

program append_data 
	cd "${filepath}\Analysis\processed_data"
	di "Opening data for ${country}"
	append using "${country}.dta"
end

cap program drop copy_report

program define copy_report
	args var
	cd "${filepath}\Analysis\output_files"
	copy `var' "${country}_report.xlsx", replace
	putexcel set "${country}_report.xlsx", sheet("Data reported") modify
	putexcel C2 = "${country}"
	putexcel set "${country}_report.xlsx", sheet("Recent infection markers") modify
	putexcel C2 = "${country}"
	putexcel set "${country}_report.xlsx", sheet("Reclassification table") modify
	putexcel C2 = "${country}"
	putexcel set "${country}_report.xlsx", sheet("Reclassification figures") modify
	putexcel G2 = "${country}"
end

cap program drop data_completeness

program define data_completeness
	cd "${filepath}\Analysis\output_files"
	putexcel set "${country}_report.xlsx", sheet("Data reported") open modify
	count
	putexcel C3 = matrix(r(N))
	
	preserve
	drop country yearofdiagnosis
	mmdesc
	putexcel C6 = matrix(r(table))
	restore
	
	count if yearofdiagnosis == 2022
	putexcel C26 = matrix(r(N))
	count if yearofdiagnosis == 2023
	putexcel C27 = matrix(r(N))
	
	count if strpos(transmission, "HETERO")
	putexcel C29 = matrix(r(N))
	count if strpos(transmission, "IDU")
	putexcel C30 = matrix(r(N))
	count if strpos(transmission, "MSM")
	putexcel C31 = matrix(r(N))
	count if strpos(transmission, "OTHER")
	putexcel C32 = matrix(r(N))
	count if transmission == ""
	putexcel C33 = matrix(r(N))
	
	count if strpos(recentinfectionlab, "EV24ANT")
	putexcel C38 = matrix(r(N))
	count if strpos(recentinfectionlab, "PCRAB")
	putexcel C39 = matrix(r(N))
	count if strpos(recentinfectionlab, "RECTEST")
	putexcel C40 = matrix(r(N))
	count if recentinfectionlab == "NA" | recentinfectionlab == "Not recent"
	putexcel C41 = matrix(r(N))
	count if recentinfectionlab == ""
	putexcel C42 = matrix(r(N))
	
	count if strpos(recentinfectionnegtest, "NEGTEST")
	putexcel C44 = matrix(r(N))
	count if recentinfectionnegtest == "NA"
	putexcel C45 = matrix(r(N))
	count if recentinfectionnegtest == ""
	putexcel C46 = matrix(r(N))
	
	count if strpos(recentinfectionclinical, "PHI")
	putexcel C48 = matrix(r(N))
	count if strpos(recentinfectionclinical, "SEROILL")
	putexcel C49 = matrix(r(N))
	count if recentinfectionclinical == "NA"
	putexcel C50 = matrix(r(N))
	count if recentinfectionclinical == ""
	putexcel C51 = matrix(r(N))
	
	count if strpos(recentinfectionclinical, "PHI") | strpos(recentinfectionclinical, "SEROILL") | strpos(recentinfectionnegtest, "NEGTEST") | strpos(recentinfectionlab, "RECTEST") | strpos(recentinfectionlab, "PCRAB") | strpos(recentinfectionlab, "EV24ANT")
	putexcel C53 = matrix(r(N))
	
	preserve
	drop if strpos(recentinfectionclinical, "PHI") | strpos(recentinfectionclinical, "SEROILL") | strpos(recentinfectionnegtest, "NEGTEST") | strpos(recentinfectionlab, "RECTEST") | strpos(recentinfectionlab, "PCRAB") | strpos(recentinfectionlab, "EV24ANT")
	count if recentinfectionclinical == "NA" | recentinfectionnegtest == "NA" | recentinfectionlab == "NA" | recentinfectionlab == "Not recent"
	putexcel C54 = matrix(r(N))
	restore
	
	preserve
	drop if strpos(recentinfectionclinical, "PHI") | strpos(recentinfectionclinical, "SEROILL") | strpos(recentinfectionnegtest, "NEGTEST") | strpos(recentinfectionlab, "RECTEST") | strpos(recentinfectionlab, "PCRAB") | strpos(recentinfectionlab, "EV24ANT") | recentinfectionclinical == "NA" | recentinfectionnegtest == "NA" | recentinfectionlab == "NA" | recentinfectionlab == "Not recent"
	count
	putexcel C55 = matrix(r(N))
	restore
	
	putexcel save
end

cap program drop recent_infection

program define recent_infection
	args row
	
	count if strpos(recentinfectionlab, "EV24ANT") & strpos(recentinfectionclinical, "PHI")
	putexcel C`row' = matrix(r(N))
	count if strpos(recentinfectionlab, "EV24ANT") & strpos(recentinfectionclinical, "SEROILL")
	putexcel D`row' = matrix(r(N))
	count if strpos(recentinfectionlab, "EV24ANT") & recentinfectionclinical == "NA"
	putexcel E`row' = matrix(r(N))
	count if strpos(recentinfectionlab, "EV24ANT") & recentinfectionclinical == ""
	putexcel F`row' = matrix(r(N))
	
	local row = `row' + 1
	count if strpos(recentinfectionlab, "PCRAB") & strpos(recentinfectionclinical, "PHI")
	putexcel C`row' = matrix(r(N))
	count if strpos(recentinfectionlab, "PCRAB") & strpos(recentinfectionclinical, "SEROILL")
	putexcel D`row' = matrix(r(N))
	count if strpos(recentinfectionlab, "PCRAB") & recentinfectionclinical == "NA"
	putexcel E`row' = matrix(r(N))
	count if strpos(recentinfectionlab, "PCRAB") & recentinfectionclinical == ""
	putexcel F`row' = matrix(r(N))
	
	local row = `row' + 1
	count if strpos(recentinfectionlab, "RECTEST") & strpos(recentinfectionclinical, "PHI")
	putexcel C`row' = matrix(r(N))
	count if strpos(recentinfectionlab, "RECTEST") & strpos(recentinfectionclinical, "SEROILL")
	putexcel D`row' = matrix(r(N))
	count if strpos(recentinfectionlab, "RECTEST") & recentinfectionclinical == "NA"
	putexcel E`row' = matrix(r(N))
	count if strpos(recentinfectionlab, "RECTEST") & recentinfectionclinical == ""
	putexcel F`row' = matrix(r(N))
	
	local row = `row' + 1
	count if recentinfectionlab == "NA" & strpos(recentinfectionclinical, "PHI")
	putexcel C`row' = matrix(r(N))
	count if recentinfectionlab == "NA" & strpos(recentinfectionclinical, "SEROILL")
	putexcel D`row' = matrix(r(N))
	count if recentinfectionlab == "NA" & recentinfectionclinical == "NA"
	putexcel E`row' = matrix(r(N))
	count if recentinfectionlab == "NA" & recentinfectionclinical == ""
	putexcel F`row' = matrix(r(N))
	
	local row = `row' + 1
	count if recentinfectionlab == "" & strpos(recentinfectionclinical, "PHI")
	putexcel C`row' = matrix(r(N))
	count if recentinfectionlab == "" & strpos(recentinfectionclinical, "SEROILL")
	putexcel D`row' = matrix(r(N))
	count if recentinfectionlab == "" & recentinfectionclinical == "NA"
	putexcel E`row' = matrix(r(N))
	count if recentinfectionlab == "" & recentinfectionclinical == ""
	putexcel F`row' = matrix(r(N))
end

cap program drop recent_infection_markers

program define recent_infection_markers
	cd "${filepath}\Analysis\output_files"
	putexcel set "${country}_report.xlsx", sheet("Recent infection markers") open modify
	
	// Define common conditions as macros
	// n.b. the simpler has_clinical definition is used here (for hierarchy table)
	local late_diagnosis "(firstcd4count < 350 | (firstcd4count != . & dateofaidsdiagnosis - dateofdiagnosis <=91))"
	local has_lab_markers "(strpos(recentinfectionlab, `"EV24ANT"') | strpos(recentinfectionlab, `"PCRAB"') | strpos(recentinfectionlab, `"RECTEST"'))"
	local has_ev24ant "(strpos(recentinfectionlab, `"EV24ANT"'))"
	local has_pcrab "(strpos(recentinfectionlab, `"PCRAB"'))"
	local has_rectest "(strpos(recentinfectionlab, `"RECTEST"'))"
	local has_negtest "strpos(recentinfectionnegtest, `"NEGTEST"')"
	local has_clinical "(strpos(recentinfectionclinical, `"PHI"') | strpos(recentinfectionclinical, `"SEROILL"'))"
	local has_phi "(strpos(recentinfectionclinical, `"PHI"'))"
	local has_seroill "(strpos(recentinfectionclinical, `"SEROILL"'))"
	local miss_lab_markers "(recentinfectionlab == `""' | recentinfectionlab == `"NA"')"
	local miss_negtest "(recentinfectionnegtest == `""' | recentinfectionnegtest ==`"NA"')"
	local miss_clinical "(recentinfectionclinical == `""' | recentinfectionclinical == `"NA"')"
	//local no_lab_markers "recentinfectionlab == `"NA"'"
	//local no_clinical "recentinfectionclinical == `"NA"'"
	local not_recent_lab "(recentinfectionlab == `"Not recent"')"
	
	count
	putexcel C3 = matrix(r(N))
	
	preserve
	keep if `late_diagnosis' & `has_negtest'
	recent_infection 9
	restore
	
	preserve
	keep if `late_diagnosis' & `miss_negtest'
	recent_infection 19
	restore
	
	preserve
	
	// verify CD4 data
	replace firstcd4count = . if firstcd4date != . & (firstcd4date - dateofdiagnosis > 91 | firstcd4date - dateofdiagnosis < -14)
	keep if `late_diagnosis'
	
	//Yes Yes Yes
	count if `has_lab_markers' & `has_negtest' & `has_clinical'
	putexcel F28 = matrix(r(N))

	//Yes Yes N/A
	count if `has_lab_markers' & `has_negtest' & `miss_clinical'
	putexcel F29 = matrix(r(N))
	
	//Yes N/A Yes
	count if `has_lab_markers' & `miss_negtest' & `has_clinical'
	putexcel F30 = matrix(r(N))
	
	//N/A Yes Yes
	count if `miss_lab_markers' & `has_negtest' & `has_clinical'
	putexcel F31 = matrix(r(N))
	
// 	//Yes Yes No
// 	count if `has_lab_markers' & `has_negtest' & `no_clinical'
// 	putexcel F32 = matrix(r(N))
	
	//Yes N/A N/A
	count if `has_lab_markers' & `miss_negtest' & `miss_clinical'
	putexcel F32 = matrix(r(N))
	
	//N/A Yes N/A
	count if `miss_lab_markers' & `has_negtest' & `miss_clinical'
	putexcel F33 = matrix(r(N))
	
	//No Yes Yes
	count if `not_recent_lab' & `has_negtest' & `has_clinical'
	putexcel F34 = matrix(r(N))
	
// 	//N/A Yes No
// 	count if `miss_lab_markers' & `has_negtest' & `no_clinical'
// 	putexcel F36 = matrix(r(N))
//	
// 	//Yes N/A No
// 	count if `has_lab_markers' & `miss_negtest' & `no_clinical'
// 	putexcel F37 = matrix(r(N))
	
	//No Yes N/A
	count if `not_recent_lab' & `has_negtest' & `miss_clinical'
	putexcel F35 = matrix(r(N))
	
// 	//No Yes No
// 	count if `not_recent_lab' & `has_negtest' & `no_clinical'
// 	putexcel F39 = matrix(r(N))
	
	//N/A N/A Yes
	count if `miss_lab_markers' & `miss_negtest' & `has_clinical'
	putexcel F36 = matrix(r(N))
	
	//No N/A Yes
	count if `not_recent_lab' & `miss_negtest' & `has_clinical'
	putexcel F37 = matrix(r(N))
	
	//N/A N/A N/A
	count if `miss_lab_markers' & `miss_negtest' & `miss_clinical'
	putexcel F38 = matrix(r(N))
	
	//No N/A N/A
	count if `not_recent_lab' & `miss_negtest' & `miss_clinical'
	putexcel F39 = matrix(r(N))
	
// 	//N/A N/A No
// 	count if `miss_lab_markers' & `miss_negtest' & `no_clinical'
// 	putexcel F44 = matrix(r(N))
	
// 	//No N/A No
// 	count if `not_recent_lab' & `miss_negtest' & `no_clinical'
// 	putexcel F45 = matrix(r(N))
//	
	restore
//	
	local rownumber = 47
	local countrynames Belgium Czechia Denmark Germany Greece Italy Netherlands Portugal Sweden
	foreach countryname of local countrynames {
		preserve
		replace firstcd4count = . if firstcd4date != . & (firstcd4date - dateofdiagnosis > 91 | firstcd4date - dateofdiagnosis < -14)
		keep if `late_diagnosis' & country == "`countryname'"
		count if `has_ev24ant'
		putexcel C`rownumber' = matrix(r(N))
		count if `has_pcrab'
		putexcel D`rownumber' = matrix(r(N))
		count if `has_rectest'
		putexcel E`rownumber' = matrix(r(N))
		count if `has_negtest'
		putexcel F`rownumber' = matrix(r(N))
		count if `has_phi'
		putexcel G`rownumber' = matrix(r(N))
		count if `has_seroill'
		putexcel H`rownumber' = matrix(r(N))
		restore
		local rownumber = `rownumber' + 1
	}
	
	putexcel save
	
end

cap program drop do_reclassification
	
program define do_reclassification
	args row
	
	count
	putexcel C`row' = matrix(r(N))
	
	// Define common conditions as macros
	// n.b. the more complex has_clinical definition is used (to adjust for conflicing evidence)
	local late_diagnosis "(firstcd4count < 350 | (firstcd4count != . & dateofaidsdiagnosis - dateofdiagnosis <= 91))"
	local has_lab_markers "(strpos(recentinfectionlab, `"EV24ANT"') | strpos(recentinfectionlab, `"PCRAB"') | strpos(recentinfectionlab, `"RECTEST"'))"
	local has_negtest "strpos(recentinfectionnegtest, `"NEGTEST"')"
	local has_clinical "((strpos(recentinfectionclinical, `"PHI"') & recentinfectionlab != `"Not recent"') | (strpos(recentinfectionclinical, `"SEROILL"') & recentinfectionlab != `"Not recent"'))"

	// for consistency, non-missing CD4 count is used as the denominator (10,729 records)
	// there are an additional 39 records with only an AIDS diagnosis (no CD4 count) but including these would bias late diagnosis rates
	count if firstcd4count != .
	putexcel D`row' = matrix(r(N))
	
	count if `late_diagnosis'
	putexcel E`row' = matrix(r(N))
	
	count if `late_diagnosis' & `has_lab_markers'
	putexcel F`row' = matrix(r(N))
	
	count if `late_diagnosis' & `has_negtest'
	putexcel G`row' = matrix(r(N))
	
	count if `late_diagnosis' & `has_clinical'
	putexcel H`row' = matrix(r(N))
	
	count if `late_diagnosis' & (`has_lab_markers' | `has_negtest' | `has_clinical')
	putexcel I`row' = matrix(r(N))
end

cap program drop reclassification

program define reclassification
	cd "${filepath}\Analysis\output_files"
	putexcel set "${country}_report.xlsx", sheet("Reclassification figures") modify
	count
	putexcel G3 = matrix(r(N))
	putexcel set "${country}_report.xlsx", sheet("${reclass_sheet}") open modify
	count
	putexcel C3 = matrix(r(N))
	
	// verify CD4 data
	replace firstcd4count = . if firstcd4date != . & (firstcd4date - dateofdiagnosis > 91 | firstcd4date - dateofdiagnosis < -14)
	
	// populate the reclassification table
	do_reclassification 6
	
	preserve
	keep if yearofdiagnosis == 2022
	do_reclassification 8
	restore
	
	preserve
	keep if yearofdiagnosis == 2023
	do_reclassification 9
	restore
	
	preserve
	keep if agecategory == "15-24"
	do_reclassification 11
	restore
	
	preserve
	keep if agecategory == "25-34"
	do_reclassification 12
	restore
	
	preserve
	keep if agecategory == "35-44"
	do_reclassification 13
	restore
	
	preserve
	keep if agecategory == "45-54"
	do_reclassification 14
	restore
	
	preserve
	keep if agecategory == "55-64"
	do_reclassification 15
	restore
	
	preserve
	keep if agecategory == "65+"
	do_reclassification 16
	restore
	
	preserve
	keep if gender == "F"
	do_reclassification 18
	restore
	
	preserve
	keep if gender == "M"
	do_reclassification 19
	restore
	
	preserve
	keep if gender == "T"
	do_reclassification 20
	restore
	
	preserve
	keep if gender == ""
	do_reclassification 21
	restore
	
	preserve
	keep if transmission == "MSM"
	do_reclassification 23
	restore
	
	preserve
	keep if transmission == "HETERO" & gender == "F"
	do_reclassification 24
	restore
	
	preserve
	keep if transmission == "HETERO" & gender == "M"
	do_reclassification 25
	restore
	
	preserve
	keep if transmission == "IDU"
	do_reclassification 26
	restore
	
	preserve
	keep if inlist(transmission, "MTCT", "OTHER", "TRANSFU")
	do_reclassification 27
	restore
	
	preserve
	keep if transmission == ""
	do_reclassification 28
	restore
	
	preserve
	keep if siteoftest == "CBT"
	do_reclassification 30
	restore
	
	preserve
	keep if siteoftest == "EMERG"
	do_reclassification 31
	restore
	
	preserve
	keep if siteoftest == "INFDIS"
	do_reclassification 32
	restore
	
	preserve
	keep if siteoftest == "PHC"
	do_reclassification 33
	restore
	
	preserve
	keep if siteoftest == "SEXHEAL"
	do_reclassification 34
	restore
	
	preserve
	keep if siteoftest == "OTHHOSP"
	do_reclassification 35
	restore
	
	preserve
	keep if inlist(siteoftest, "ABROAD", "ANS", "BLOOD", "PHARM", "PRIS", "PWID", "SELFTEST", "OTHER")
	do_reclassification 36
	restore
	
	preserve
	keep if siteoftest == ""
	do_reclassification 37
	restore
	
	preserve
	keep if regionoforigin == "REPCOUNTRY"
	do_reclassification 39
	restore
	
	preserve
	keep if regionoforigin == "CENTEUR"
	do_reclassification 40
	restore	
	
	preserve
	keep if inlist(regionoforigin, "EASTERN EUROPE AND CENTRAL ASIA", "EASTEUR")
	do_reclassification 41
	restore
	
	preserve
	keep if inlist(regionoforigin, "WESTERN AND CENTRAL EUROPE", "WESTEUR")
	do_reclassification 42
	restore
	
	preserve
	keep if regionoforigin == "NORTHAFRMIDEAST"
	do_reclassification 43
	restore
		
	preserve
	keep if regionoforigin == "SUBAFR"
	do_reclassification 44
	restore
			
	preserve
	keep if inlist(regionoforigin, "LATAM", "CAR")
	do_reclassification 45
	restore
					
	preserve
	keep if regionoforigin == "SOUTHASIA"
	do_reclassification 46
	restore
	
	preserve
	keep if inlist(regionoforigin, "ABROAD", "AUSTNZ", "ASIA AND THE PACIFIC", "EASTASIAPAC", "NORTHAM")
	do_reclassification 47
	restore

	preserve
	keep if regionoforigin == ""
	do_reclassification 48
	restore
	
	preserve
	keep if dateofaidsdiagnosis - dateofdiagnosis <=91
	do_reclassification 60
	restore
	
	preserve
	keep if dateofaidsdiagnosis - dateofdiagnosis > 91 | dateofaidsdiagnosis == .
	do_reclassification 61
	restore
	
	putexcel save
	
end

cap program drop country_reclassification

program define country_reclassification
	cd "${filepath}\Analysis\output_files"
	putexcel set "${country}_report.xlsx", sheet("${reclass_sheet}") open modify
	
	// populate the reclassification table
	preserve
	keep if country == "Belgium"
	putexcel B50 = "Belgium"
	do_reclassification 50
	restore
	
	preserve
	keep if country == "Czechia"
	putexcel B51 = "Czechia"
	do_reclassification 51
	restore
	
	preserve
	keep if country == "Denmark"
	putexcel B52 = "Denmark"
	do_reclassification 52
	restore
	
	preserve
	keep if country == "Germany"
	putexcel B53 = "Germany"
	do_reclassification 53
	restore
	
	preserve
	keep if country == "Greece"
	putexcel B54 = "Greece"
	do_reclassification 54
	restore
	
	preserve
	keep if country == "Italy"
	putexcel B55 = "Italy"
	do_reclassification 55
	restore
	
	preserve
	keep if country == "Netherlands"
	putexcel B56 = "Netherlands"
	do_reclassification 56
	restore
	
	preserve
	keep if country == "Portugal"
	putexcel B57 = "Portugal"
	do_reclassification 57
	restore
	
	preserve
	keep if country == "Sweden"
	putexcel B59 = "Sweden"
	do_reclassification 58
	restore
	
	putexcel save
	
end

cap program drop transmission_age

program define transmission_age
	cd "${filepath}\Analysis\output_files"
	putexcel set "${country}_report.xlsx", sheet("Transmission and age") open modify
	
	do_reclassification 6
	
	preserve
	keep if agecategory == "15-24" & transmission == "MSM"
	do_reclassification 8
	restore
	
	preserve
	keep if agecategory == "25-34" & transmission == "MSM"
	do_reclassification 9
	restore
	
	preserve
	keep if agecategory == "35-44" & transmission == "MSM"
	do_reclassification 10
	restore
	
	preserve
	keep if agecategory == "45-54" & transmission == "MSM"
	do_reclassification 11
	restore
	
	preserve
	keep if agecategory == "55-64" & transmission == "MSM"
	do_reclassification 12
	restore
	
	preserve
	keep if agecategory == "65+" & transmission == "MSM"
	do_reclassification 13
	restore
	
		preserve
	keep if agecategory == "15-24" & transmission == "HETERO" & gender == "F"
	do_reclassification 15
	restore
	
	preserve
	keep if agecategory == "25-34" & transmission == "HETERO" & gender == "F"
	do_reclassification 16
	restore
	
	preserve
	keep if agecategory == "35-44" & transmission == "HETERO" & gender == "F"
	do_reclassification 17
	restore
	
	preserve
	keep if agecategory == "45-54" & transmission == "HETERO" & gender == "F"
	do_reclassification 18
	restore
	
	preserve
	keep if agecategory == "55-64" & transmission == "HETERO" & gender == "F"
	do_reclassification 19
	restore
	
	preserve
	keep if agecategory == "65+" & transmission == "HETERO" & gender == "F"
	do_reclassification 20
	restore
	
		preserve
	keep if agecategory == "15-24" & transmission == "HETERO" & gender == "M"
	do_reclassification 22
	restore
	
	preserve
	keep if agecategory == "25-34" & transmission == "HETERO" & gender == "M"
	do_reclassification 23
	restore
	
	preserve
	keep if agecategory == "35-44" & transmission == "HETERO" & gender == "M"
	do_reclassification 24
	restore
	
	preserve
	keep if agecategory == "45-54" & transmission == "HETERO" & gender == "M"
	do_reclassification 25
	restore
	
	preserve
	keep if agecategory == "55-64" & transmission == "HETERO" & gender == "M"
	do_reclassification 26
	restore
	
	preserve
	keep if agecategory == "65+" & transmission == "HETERO" & gender == "M"
	do_reclassification 27
	restore
	
	preserve
	keep if agecategory == "15-24" & transmission == "IDU"
	do_reclassification 29
	restore
	
	preserve
	keep if agecategory == "25-34" & transmission == "IDU"
	do_reclassification 30
	restore
	
	preserve
	keep if agecategory == "35-44" & transmission == "IDU"
	do_reclassification 31
	restore
	
	preserve
	keep if agecategory == "45-54" & transmission == "IDU"
	do_reclassification 32
	restore
	
	preserve
	keep if agecategory == "55-64" & transmission == "IDU"
	do_reclassification 33
	restore
	
	preserve
	keep if agecategory == "65+" & transmission == "IDU"
	do_reclassification 34
	restore
	
	putexcel save

end

cap program drop markers

program define markers 
	args row
	
	// Define common conditions as macros
	// n.b. the simpler has_clinical definition is used here (for hierarchy table)
	local late_diagnosis "(firstcd4count < 350 | (firstcd4count != . & dateofaidsdiagnosis - dateofdiagnosis <=91))"
	local has_lab_markers "recentinfectionlab != `""'"
	local has_negtest "(recentinfectionnegtest != `""' & recentinfectionnegtest !=`"NA"')"
	local has_clinical "recentinfectionclinical != `""'"
	
	count
	putexcel B`row' = matrix(r(N))

	count if firstcd4count != .
	putexcel C`row' = matrix(r(N))
	
	count if `has_lab_markers'
	putexcel D`row' = matrix(r(N))
	
	count if `has_negtest'
	putexcel E`row' = matrix(r(N))
	
	count if `has_clinical'
	putexcel F`row' = matrix(r(N))
	
	count if `has_lab_markers' | `has_negtest' | `has_clinical'
	putexcel G`row' = matrix(r(N))
	
end

cap program drop marker_completeness

program define marker_completeness
	cd "${filepath}\Analysis\output_files"
	putexcel set "${country}_report.xlsx", sheet("Marker completeness") open modify
	
	// populate the marker completeness table
	markers 5
	
	// populate the reclassification table
	local rownumber = 7
	local countrylist Belgium Czechia Denmark Germany Greece Italy Netherlands Portugal Sweden
	foreach country of local countrylist {
		preserve
		keep if country == "`country'"
		markers `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	
	local rownumber = `rownumber' + 1
	local years 2022 2023
	foreach year of local years {
		preserve
		keep if yearofdiagnosis == `year'
		markers `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	
	local rownumber = `rownumber' + 1
	local agecats 15-24 25-34 35-44 45-54 55-64 65+
	foreach agecat of local agecats {
		preserve
		keep if agecategory == "`agecat'"
		markers `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}

	local rownumber = `rownumber' + 1
	local genderlist F M T
	foreach gendercat of local genderlist {
		preserve
		keep if gender == "`gendercat'"
		markers `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	

	preserve
	keep if gender == ""
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	local rownumber = `rownumber' + 1
	preserve
	keep if transmission == "MSM"
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if transmission == "HETERO" & gender == "F"
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if transmission == "HETERO" & gender == "M"
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if transmission == "IDU"
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if inlist(transmission, "MTCT", "OTHER", "TRANSFU")
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if transmission == ""
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	
	local rownumber = `rownumber' + 1
	local testsites CBT EMERG INFDIS PHC SEXHEAL OTHHOSP
	foreach testsite of local testsites {
		preserve
		keep if siteoftest == "`testsite'"
		markers `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	
	preserve
	keep if inlist(siteoftest, "ABROAD", "ANS", "BLOOD", "PHARM", "PRIS", "PWID", "SELFTEST", "OTHER")
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if siteoftest == ""
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	local rownumber = `rownumber' + 1
	local origincountries REPCOUNTRY CENTEUR 
	foreach countryorigin of local origincountries {
		preserve
		keep if regionoforigin == "`countryorigin'"
		markers `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	

	preserve
	keep if inlist(regionoforigin, "EASTERN EUROPE AND CENTRAL ASIA", "EASTEUR")
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if inlist(regionoforigin, "WESTERN AND CENTRAL EUROPE", "WESTEUR")
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if regionoforigin == "NORTHAFRMIDEAST"
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
		
	preserve
	keep if regionoforigin == "SUBAFR"
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
			
	preserve
	keep if inlist(regionoforigin, "LATAM", "CAR")
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
					
	preserve
	keep if regionoforigin == "SOUTHASIA"
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if inlist(regionoforigin, "ABROAD", "AUSTNZ", "ASIA AND THE PACIFIC", "EASTASIAPAC", "NORTHAM")
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1

	preserve
	keep if regionoforigin == ""
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	local rownumber = `rownumber' + 1
	preserve
	keep if dateofaidsdiagnosis - dateofdiagnosis <=91
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if dateofaidsdiagnosis - dateofdiagnosis > 91 | dateofaidsdiagnosis == .
	markers `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	putexcel save
	
end

cap program drop pexp_group

program define pexp_group

	args row
	
	count if transmission == "MSM"
	putexcel C`row' = matrix(r(N))

	count if transmission == "HETERO" & gender == "F"
	putexcel D`row' = matrix(r(N))
	
	count if transmission == "HETERO" & gender == "M"
	putexcel E`row' = matrix(r(N))
	
	count if transmission == "IDU"
	putexcel F`row' = matrix(r(N))
	
	count if inlist(transmission, "MTCT", "OTHER", "TRANSFU")
	putexcel G`row' = matrix(r(N))
	
	count if transmission == ""
	putexcel H`row' = matrix(r(N))

end

cap program drop transmission_route

program define transmission_route
	cd "${filepath}\Analysis\output_files"
	putexcel set "${country}_report.xlsx", sheet("Transmission route") open modify
	
	// populate the marker completeness table
	pexp_group 3
	
	// populate the reclassification table
	local rownumber = 5
	local countrylist Belgium Czechia Denmark Germany Greece Italy Netherlands Portugal Sweden
	foreach country of local countrylist {
		preserve
		keep if country == "`country'"
		pexp_group `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	
	local rownumber = `rownumber' + 1
	local years 2022 2023
	foreach year of local years {
		preserve
		keep if yearofdiagnosis == `year'
		pexp_group `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	
	local rownumber = `rownumber' + 1
	local agecats 15-24 25-34 35-44 45-54 55-64 65+
	foreach agecat of local agecats {
		preserve
		keep if agecategory == "`agecat'"
		pexp_group `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}

	local rownumber = `rownumber' + 1
	local genderlist F M T
	foreach gendercat of local genderlist {
		preserve
		keep if gender == "`gendercat'"
		pexp_group `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	
	preserve
	keep if gender == ""
	pexp_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	
	local rownumber = `rownumber' + 1
	local testsites CBT EMERG INFDIS PHC SEXHEAL OTHHOSP
	foreach testsite of local testsites {
		preserve
		keep if siteoftest == "`testsite'"
		pexp_group `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	
	preserve
	keep if inlist(siteoftest, "ABROAD", "ANS", "BLOOD", "PHARM", "PRIS", "PWID", "SELFTEST", "OTHER")
	pexp_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if siteoftest == ""
	pexp_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	local rownumber = `rownumber' + 1
	local origincountries REPCOUNTRY CENTEUR 
	foreach countryorigin of local origincountries {
		preserve
		keep if regionoforigin == "`countryorigin'"
		pexp_group `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	

	preserve
	keep if inlist(regionoforigin, "EASTERN EUROPE AND CENTRAL ASIA", "EASTEUR")
	pexp_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if inlist(regionoforigin, "WESTERN AND CENTRAL EUROPE", "WESTEUR")
	pexp_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if regionoforigin == "NORTHAFRMIDEAST"
	pexp_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
		
	preserve
	keep if regionoforigin == "SUBAFR"
	pexp_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
			
	preserve
	keep if inlist(regionoforigin, "LATAM", "CAR")
	pexp_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
					
	preserve
	keep if regionoforigin == "SOUTHASIA"
	pexp_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if inlist(regionoforigin, "ABROAD", "AUSTNZ", "ASIA AND THE PACIFIC", "EASTASIAPAC", "NORTHAM")
	pexp_group `rownumber'
	restore
	local rownumber = `rownumber' + 1

	preserve
	keep if regionoforigin == ""
	pexp_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	putexcel save
	
end

cap program drop country_group

program define country_group

	args row
	
	count if country == "Belgium"
	putexcel C`row' = matrix(r(N))

	count if country == "Czechia"
	putexcel D`row' = matrix(r(N))
	
	count if country == "Denmark"
	putexcel E`row' = matrix(r(N))
	
	count if country == "Germany"
	putexcel F`row' = matrix(r(N))
	
	count if country == "Greece"
	putexcel G`row' = matrix(r(N))
	
	count if country == "Italy"
	putexcel H`row' = matrix(r(N))
	
	count if country == "Netherlands"
	putexcel I`row' = matrix(r(N))
	
	count if country == "Portugal"
	putexcel J`row' = matrix(r(N))
	
	count if country == "Sweden"
	putexcel K`row' = matrix(r(N))

end

cap program drop country_demog

program define country_demog
	cd "${filepath}\Analysis\output_files"
	putexcel set "${country}_report.xlsx", sheet("Country") open modify
	
	// populate the marker completeness table
	country_group 3
	
	// populate the reclassification table
	local rownumber = 5

	local years 2022 2023
	foreach year of local years {
		preserve
		keep if yearofdiagnosis == `year'
		country_group `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	
	local rownumber = `rownumber' + 1
	local agecats 15-24 25-34 35-44 45-54 55-64 65+
	foreach agecat of local agecats {
		preserve
		keep if agecategory == "`agecat'"
		country_group `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}

	local rownumber = `rownumber' + 1
	local genderlist F M T
	foreach gendercat of local genderlist {
		preserve
		keep if gender == "`gendercat'"
		country_group `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	
	preserve
	keep if gender == ""
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	
	local rownumber = `rownumber' + 1
	preserve
	keep if transmission == "MSM"
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if transmission == "HETERO" & gender == "F"
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if transmission == "HETERO" & gender == "M"
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if transmission == "IDU"
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if inlist(transmission, "MTCT", "OTHER", "TRANSFU")
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if transmission == ""
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	local rownumber = `rownumber' + 1
	local testsites CBT EMERG INFDIS PHC SEXHEAL OTHHOSP
	foreach testsite of local testsites {
		preserve
		keep if siteoftest == "`testsite'"
		country_group `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	
	preserve
	keep if inlist(siteoftest, "ABROAD", "ANS", "BLOOD", "PHARM", "PRIS", "PWID", "SELFTEST", "OTHER")
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if siteoftest == ""
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	local rownumber = `rownumber' + 1
	local origincountries REPCOUNTRY CENTEUR 
	foreach countryorigin of local origincountries {
		preserve
		keep if regionoforigin == "`countryorigin'"
		country_group `rownumber'
		restore
		local rownumber = `rownumber' + 1
	}
	

	preserve
	keep if inlist(regionoforigin, "EASTERN EUROPE AND CENTRAL ASIA", "EASTEUR")
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if inlist(regionoforigin, "WESTERN AND CENTRAL EUROPE", "WESTEUR")
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if regionoforigin == "NORTHAFRMIDEAST"
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
		
	preserve
	keep if regionoforigin == "SUBAFR"
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
			
	preserve
	keep if inlist(regionoforigin, "LATAM", "CAR")
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
					
	preserve
	keep if regionoforigin == "SOUTHASIA"
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	preserve
	keep if inlist(regionoforigin, "ABROAD", "AUSTNZ", "ASIA AND THE PACIFIC", "EASTASIAPAC", "NORTHAM")
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1

	preserve
	keep if regionoforigin == ""
	country_group `rownumber'
	restore
	local rownumber = `rownumber' + 1
	
	putexcel save
	
end