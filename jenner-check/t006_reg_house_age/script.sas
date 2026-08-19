/* Adapted from "King County Housing Source Code.sas" (Weetynn/housingdata-dm-ii),
   lines 836-841 and 1380-1387: Hypothesis 1 of the report -- "older houses
   tend to have lower prices" -- tested with PROC REG of log_price on
   house_age. Sample rows below stand in for house_transformed. */

data house_transformed;
  infile datalines dsd dlm='|' missover;
  input year_of_sale yr_built price;
  datalines;
2015|1997|475000
2015|1974|316000
2014|1961|802000
2015|1995|905000
2014|1947|700000
2015|1961|178500
2015|1980|950000
2014|1986|247000
2014|1954|387846
2015|1982|370000
2015|2010|529000
2015|1985|335000
2014|1965|465500
2014|1988|610000
2015|1972|389950
2014|1999|729000
2015|1962|298000
2014|1968|845000
2015|1990|421000
2014|2001|561500
;
run;

data house_transformed;
    set house_transformed;
    house_age = year_of_sale - yr_built;
    log_price = log(price);
run;

/* Linear Regression for House Age and Price */
proc reg data=house_transformed;
    model log_price = house_age; /* price is the dependent variable and house_age is the independent variable */
    title "Linear Regression: Log-Transformed Price vs. House Age";
run;
quit;
