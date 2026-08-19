/* Adapted from "King County Housing Source Code.sas" (Weetynn/housingdata-dm-ii),
   lines 147-191: extract year_of_sale from a string date, recode yr_renovated
   into a binary "renovation" flag, then drop id/zipcode into house_updated.
   m_data.house is replaced below with a small inline sample in its raw shape
   (date as an 8-char YYYYMMDD string, yr_renovated as a year-or-zero). */

data house;
  infile datalines dsd dlm='|' missover;
  length id 8 date $8;
  input id date $ yr_built yr_renovated zipcode;
  datalines;
1|20150312|1997|0|98042
2|20141008|1974|0|98042
3|20140715|1961|0|98052
4|20150220|1995|0|98052
5|20140904|1947|1980|98166
6|20150111|1961|0|98166
7|20150526|1980|0|98006
8|20140630|1986|0|98023
9|20140822|1954|0|98042
10|20150203|1982|0|98042
11|20150618|2010|0|98038
12|20150109|1985|0|98092
13|20140912|1965|0|98023
14|20141115|1988|0|98074
15|20150402|1972|0|98155
16|20140721|1999|2008|98029
17|20150114|1962|0|98001
18|20141002|1968|0|98040
19|20150307|1990|0|98032
20|20140819|2001|0|98052
;
run;

*Extract the year of the sale from the string and convert it to numeric;
data house;
    set house;

    /* Extract the year from the date string and convert to numeric */
    year_of_sale = input(substr(date, 1, 4), 4.);

    drop date; /* Drop the original date variable */
run;

/*Deal with the inconsistencies within the yr_renovated column, where '1' indicates ... */
/* ... that renovation has been done and '0' indicates otherwise. */
data house;
    set house;

    /* Check if the 'yr_renovated' value is greater than the 'yr_built' value */
    if yr_renovated > yr_built then
        /* If true (i.e., the house was renovated after it was built), set 'yr_renovated' to 1 */
        yr_renovated = 1;
    else
        /* If false (i.e., the house was either not renovated or renovated the ... */
        /* ... same year it was built), set 'yr_renovated' to 0 */
        yr_renovated = 0;

    /* Rename the 'yr_renovated' column to 'renovation' */
    rename yr_renovated=renovation;

/* End of the data step */
run;

/* Create a new dataset 'house_updated' without the specified columns */
data house_updated;
  set house;
  drop id zipcode;
run;

*Display the metadata of the modified dataset to see the changes in variable types and attributes;
proc contents data=house_updated;
run;

proc print data=house_updated;
run;
