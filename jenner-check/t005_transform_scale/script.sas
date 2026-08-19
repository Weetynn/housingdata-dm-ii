/* Adapted from "King County Housing Source Code.sas" (Weetynn/housingdata-dm-ii),
   lines 1127-1349: log-transform the skewed continuous features and then
   PROC STANDARD them to mean 0 / std 1, the same sequence the repo runs
   before hypothesis testing. Sample rows below stand in for house_filtered. */

data house_filtered;
  infile datalines dsd dlm='|' missover;
  input sqft_lot sqft_lot15 price sqft_basement bed_bath_ratio sqft_above sqft_living lot_utilization lat long house_age;
  datalines;
16200|15389|475000|0|1.6|2040|2040|0.1259|47.7366|-121.958|18
46173|46173|316000|0|2.6667|2120|2120|0.0459|47.6503|-121.968|41
8734|8800|802000|0|1.7778|2130|2130|0.2439|47.5672|-122.161|53
9557|9755|905000|0|1.6|3330|3330|0.3484|47.5526|-122.102|20
9450|7503|700000|0|1.7778|2440|2440|0.2582|47.7061|-122.307|67
10511|10643|178500|0|3|900|900|0.0856|47.2883|-122.272|54
16264|13500|950000|0|2|3470|3470|0.2134|47.6203|-122.149|35
7941|8051|247000|0|1.3333|1580|1580|0.1990|47.2843|-122.357|28
15205|10000|387846|480|2.2857|2040|2520|0.1657|47.7642|-122.264|60
16817|16817|370000|0|1.7143|1570|1570|0.0934|47.4716|-121.756|32
;
run;

data house_transformed;
    set house_filtered;
run;

data house_transformed;
    set house_transformed;
    log_sqft_lot = log(sqft_lot + 1);
    log_sqft_lot15 = log(sqft_lot15 + 1);
    log_price = log(price);
    log_sqft_basement = log(sqft_basement + 1);
    log_bed_bath_ratio = log(bed_bath_ratio);
    log_sqft_above = log(sqft_above);
    log_sqft_living = log(sqft_living);
    log_lot_utilization = log(lot_utilization);
run;

/* Use PROC STANDARD to scale the variables to have a mean of 0 and standard deviation of 1 */
data house_scaled;
    set house_transformed;
run;

proc standard data=house_scaled out=house_scaled mean=0 std=1;
    var lat
        long
        log_bed_bath_ratio
        house_age
        log_sqft_lot
        log_sqft_lot15
        log_sqft_above
        log_sqft_basement
        log_sqft_living
        log_lot_utilization;
run;

/* Check mean and standard deviation of the scaled variables */
proc means data=house_scaled mean std;
    var lat long log_bed_bath_ratio house_age
        log_sqft_lot log_sqft_lot15 log_sqft_above log_sqft_basement
        log_sqft_living log_lot_utilization;
run;
