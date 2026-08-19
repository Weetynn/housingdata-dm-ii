/* Adapted from "King County Housing Source Code.sas" (Weetynn/housingdata-dm-ii),
   lines 499-544: PROC MEANS computes medians for the continuous variables,
   then a DATA step reads them back with "if _N_ = 1 then set stats_continuous"
   so every observation can see the same imputation values. Sample rows below
   (with a few missing prices/sqft_lot values) stand in for house_imputed. */

data house_imputed;
  infile datalines dsd dlm='|' missover;
  input price sqft_living sqft_lot sqft_above sqft_basement lat long sqft_living15 sqft_lot15;
  datalines;
475000|2040|16200|2040|0|47.7366|-121.958|2530|15389
316000|2120|46173|2120|0|47.6503|-121.968|2000|46173
.|2130|8734|2130|0|47.5672|-122.161|2550|8800
905000|3330|.|3330|0|47.5526|-122.102|3360|9755
700000|2440|9450|2440|0|47.7061|-122.307|1720|7503
178500|900|10511|900|0|47.2883|-122.272|1460|10643
950000|3470|16264|3470|0|47.6203|-122.149|3040|13500
247000|1580|7941|1580|0|47.2843|-122.357|1730|8051
387846|2520|15205|2040|480|47.7642|-122.264|1680|10000
370000|1570|16817|1570|0|47.4716|-121.756|1600|16817
;
run;

/* Calculate the mean and median for each continuous variable in the house_imputed dataset. */
proc means data=house_imputed mean median;
    /* List of continuous variables for which we want to calculate mean and median */
    var price sqft_living sqft_lot sqft_above sqft_basement lat long sqft_living15 sqft_lot15;

    /* Output the calculated mean and median values to the stats_continuous dataset. */
    output out=stats_continuous mean= median= / autoname;
run;

/* Begin a new DATA step to handle imputation of missing values in the house_imputed dataset. */
data house_imputed (keep = price sqft_living sqft_lot sqft_above sqft_basement lat long
                           sqft_living15 sqft_lot15);
    /* Read the house_imputed dataset */
    set house_imputed;

    /* For the first observation, read in the mean and median values from stats_continuous */
    /* These values will be available for all subsequent observations in the DATA step */
    if _N_ = 1 then set stats_continuous;

    /* Impute missing values for each continuous variable based on skewness */
    if price = . then price = price_median;
    if sqft_living = . then sqft_living = sqft_living_median;
    if sqft_lot = . then sqft_lot = sqft_lot_median;
    if sqft_above = . then sqft_above = sqft_above_median;
    if sqft_basement = . then sqft_basement = sqft_basement_median;
    if lat = . then lat = lat_median;
    if long = . then long = long_median;
    if sqft_living15 = . then sqft_living15 = sqft_living15_median;
    if sqft_lot15 = . then sqft_lot15 = sqft_lot15_median;

    /* End the DATA step. The modified data will be written back to the house_imputed dataset. */
run;

/* Check for missing values in the continuous variables */
proc means data=house_imputed n nmiss;
    var price sqft_living sqft_lot sqft_above sqft_basement lat long sqft_living15 sqft_lot15;
run;

proc print data=house_imputed;
run;
