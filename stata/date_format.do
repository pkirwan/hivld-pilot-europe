// Date formats
// This file defines a global ${date_format} which is the date format for the countryofbirth

if inlist("${country}", "Belgium", "Portugal") {
	global date_format = "DMY"
} 
else if inlist("${country}", "Greece", "Denmark", "Sweden"){
	global date_format = "MDY"
} 
else if inlist("${country}", "Czechia", "Italy", "Netherlands", "Germany"){
	global date_format = "YMD"
}