
/*
This file defines an import_data function which is used to import data for a country, e.g.

import_data
*/

cap program drop import_data

program define import_data
	di "Importing data for ${country}, the directory is:"
	local countrypath = "${filepath}/${country}"
	cd "`countrypath'"
	
	// check if there is excel data in the folder
	local f : dir "`countrypath'" files "*.xlsx"
	// check if there is csv data in the folder
	if missing(`"`f'"') {
		local f : dir "`countrypath'" files "*.csv"
	}
	// end if no data was found
	if missing(`"`f'"') exit()

	// import the data
	foreach file of local f {
		// skip unreadable file
		if "`file'" == "recent infections_pt_hivcases_2022_2023.xlsx" continue
		di "The file being imported is: `file'"
		if strpos(`"`file'"', ".xlsx") {
			import excel `"`file'"', firstrow allstring case(lower) clear
		} 
		else {
			import delimited `"`file'"', varnames(1) stringcols(_all) clear
		}
	}
	cd "$filepath"
end

cap program drop format_dates

program define format_dates
	args var
	gen tmp_var = date(`var', "${date_format}")
	drop `var'
	ren tmp_var `var'
	format %td_D/N/CY `var'
end

cap program drop check_existence

program check_existence
	args var
	capture confirm variable `var', exact
	if _rc {
		generate `var' = ""
	}
end

cap program drop derive_agecategory

program derive_agecategory
	replace agecategory = subinstr(agecategory, " YEARS", "", .)
	replace agecategory = "" if agecategory == "AGE"
	drop if age < 15
	replace agecategory = "15-24" if (age >= 15 & age <= 24) | inlist(agecategory, "15-19", "20-24")
	replace agecategory = "25-34" if age >= 25 & age <= 34 | inlist(agecategory,"25-29", "30-34")
	replace agecategory = "35-44" if age >= 35 & age <= 44 | inlist(agecategory,"35-39", "40-44")
	replace agecategory = "45-54" if age >= 45 & age <= 54 | inlist(agecategory,"45-49", "50-54")
	replace agecategory = "55-64" if age >= 55 & age <= 64 | inlist(agecategory,"55-59", "60-64")
	replace agecategory = "65+" if age >= 65 & age != .
end

cap program drop derive_regionoforigin

program derive_regionoforigin
	if "${country}" == "Sweden" {
		rename countryofbirth countryofbirthname
		merge m:1 countryofbirthname using "${filepath}/Analysis/stata/country_lookup.dta", nogen keep(master match)
		replace regionoforigin = worldregion if worldregion != "" & regionoforigin == ""
		replace regionoforigin = "REPCOUNTRY" if countryofbirthname == "SWEDEN"
		drop worldregion countryofbirthname
	} 
	else {
		replace countryofbirth = "" if agecategory == "REGIONOFORIGIN"
		replace regionoforigin = "REPCOUNTRY" if countryofbirth == "REPCOUNTRY"
		replace regionoforigin = "NORTHAFRMIDEAST" if regionoforigin == "SY"
		merge m:1 countryofbirth using "${filepath}/Analysis/stata/country_lookup.dta", nogen keep(master match)
		replace regionoforigin = worldregion if worldregion != "" & regionoforigin == ""
		drop worldregion countryofbirthname
	}
end

cap program drop clean_data

program define clean_data
	drop if recordid==""
	foreach var of varlist _all {
		replace `var' = upper(trim(`var'))
		replace `var' = "" if `var' == "UNK"
	}
	gen country = "${country}"
	
	// date reformatting
	if "${country}" == "Germany" {
		split dateofdiagnosis, p("M")
		replace dateofdiagnosis = dateofdiagnosis1 + "-" + dateofdiagnosis2 + "-01"
		drop dateofdiagnosis1 dateofdiagnosis2
		replace agecategory = subinstr(agecategory, " years", "", .)
		replace recentinfectionlab = "Not recent" if recentinfectionlab == "NA"
	}
	if "${country}" == "Italy" {
		replace recentinfectionlab = "Not recent" if recentinfectionlab == "NA"
	}
	// string concatenation
	if "${country}" == "Czechia" {
		replace recentinfectionlab = recentinfectionlab + "/" + o + "/" + p
		replace recentinfectionlab = subinstr(recentinfectionlab, "//", "", .)
		replace recentinfectionlab = "Not recent" if recentinfectionlab == "NA/NA/NA"
		replace recentinfectionlab = "EV24ANT/PCRAB" if recentinfectionlab == "EV24ANT/PCRAB/"
		replace recentinfectionlab = "EV24ANT/RECTEST" if recentinfectionlab == "EV24ANT/RECTEST/"
		replace recentinfectionlab = "RECTEST/PCRAB" if recentinfectionlab == "RECTEST/PCRAB/"
		drop o p
	}
	if "${country}" == "Netherlands" {
		replace recentinfectionlab = recentinfectionlab + "/" + v15
		replace recentinfectionlab = "" if recentinfectionlab == "/NA"
		drop v15
	}
	
	// check that all fields exist
	check_existence dateofaidsdiagnosis
	check_existence dateofdeath
	check_existence firstcd4date
	check_existence age
	check_existence agecategory
	check_existence regionoforigin
	
	capture confirm variable countryoforigin_iso3166_1a2
	if !_rc {
		rename countryoforigin_iso3166_1a2 countryofbirth
		drop countryoforigin_iso3166_1a3
	}

	// verify dates can be read in date format
	format_dates dateofdiagnosis
	format_dates dateofdeath
	format_dates firstcd4date
	format_dates dateofaidsdiagnosis
	destring age firstcd4count, replace
	gen yearofdiagnosis = year(dateofdiagnosis)
	
	// deriving groupings
	derive_agecategory
	derive_regionoforigin
	
	// ordering
	order country recordid dateofdiagnosis yearofdiagnosis dateofaidsdiagnosis dateofdeath firstcd4count firstcd4date age agecategory gender transmission siteoftest countryofbirth regionoforigin recentinfectionlab recentinfectionnegtest recentinfectionclinical
end
	
cap program drop save_data

program define save_data
	save "${filepath}/Analysis/processed_data/${country}.dta", replace
end