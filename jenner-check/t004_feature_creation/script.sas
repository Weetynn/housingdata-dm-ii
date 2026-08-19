/* Adapted from "King County Housing Source Code.sas" (Weetynn/housingdata-dm-ii),
   lines 836-863 and 928-932 and 1012-1017 and 1078-1089: create the three
   engineered features (house_age, bed_bath_ratio, lot_utilization) used by
   the repo's hypothesis tests, drop the negative-age rows, and confirm via
   PROC SQL that no sqft_living > sqft_lot rows remain. Sample rows below
   stand in for house_imputed. */

data house_imputed;
  infile datalines dsd dlm='|' missover;
  input year_of_sale yr_built bedrooms bathrooms sqft_living sqft_lot;
  datalines;
2015|1997|4|2.5|2040|16200
2015|1974|4|1.5|2120|46173
2014|1961|4|2.25|2130|8734
2015|2018|4|2.5|3330|9557
2014|1947|3|2|1400|9450
2015|1961|3|1|900|10511
2015|1980|7|3.5|3470|16264
2014|1986|3|2.25|1580|7941
2014|1954|4|1.75|2520|15205
2015|1982|3|1.75|1570|16817
2015|2010|3|1.75|2340|1200
;
run;

data house_features;
    set house_imputed;
    /* Calculate the age of the house at the time of sale */
    house_age = year_of_sale - yr_built;
run;

/* Since there is no way to determine whether the yr_built or year_of_sale ...*/
/*...is the incorrect value, these two records will be removed */
data house_features;
    set house_features;
    if house_age >= 0;
run;

data house_features;
    set house_features;
    /* Calculate the ratio of bedrooms to bathrooms */
    bed_bath_ratio = bedrooms / bathrooms;
run;

data house_features;
    set house_features;
    /* Calculate the proportion of the lot that's occupied by living space */
    lot_utilization = sqft_living / sqft_lot;
run;

/* Filter out observations where sqft_living is greater than sqft_lot */
data house_filtered;
    set house_features;
    if sqft_living <= sqft_lot;
run;

/* Confirm that the observations have been removed */
proc sql;
    select count(*) as CountOfInvalidObservations
    from house_filtered
    where sqft_living > sqft_lot;
quit;

proc print data=house_filtered;
run;
