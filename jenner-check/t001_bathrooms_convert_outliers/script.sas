/* Adapted from "King County Housing Source Code.sas" (Weetynn/housingdata-dm-ii),
   lines 1-93: type-correct the bathrooms variable, then flag IQR outliers.
   m_data.house is replaced below with a small inline sample matching its raw
   shape (bathrooms shipped as character text, as in the original data). */

data house;
  infile datalines dsd dlm='|' missover;
  length id 8 bathrooms $4;
  input id bathrooms $ bedrooms;
  datalines;
1|2.5|4
2|1.5|4
3|2.25|4
4|2.5|4
5|2|3
6|1|3
7|3.5|7
8|2.25|3
9|1.75|4
10|1.75|0
11|1.75|3
12|1.5|3
13|1.75|3
14|2|3
15|2|3
16|3|5
17|1|2
18|2.75|4
19|2|3
20|2.5|4
;
run;

*Convert the bathrooms attribute from character to numeric;
data house;
    set house;

    /* Convert the 'bathrooms' character variable to a numeric variable
       using the INPUT function. The informat 'BEST32.' specifies that
       the character value should be converted to its numeric representation. */
    bathrooms_num = input(bathrooms, BEST32.);

    /* Assign a format to the newly converted numeric variable. */
    format bathrooms_num BEST12.;

    /* Drop the original 'bathrooms' character variable
       as we now have its numeric counterpart. */
    drop bathrooms;

    /* Rename the newly created numeric variable to the original
       variable name for consistency and ease of analysis. */
    rename bathrooms_num=bathrooms;
run;

*Printing the Metadata to check if the above changes have been made;
proc contents data = house;
run;

/* Compute quartiles for the 'bathrooms' variable */
PROC UNIVARIATE DATA=house;
    VAR bathrooms;
    OUTPUT OUT=OutliersBathrooms (RENAME=(bedrooms=OriginalBathrooms))
    Q1=Q1_bathrooms Q3=Q3_bathrooms;
RUN;

/* Detect and store outliers for 'bathrooms' in a new dataset */
DATA OutliersListBathrooms (keep=ObsNum OutlierValue);
    SET house;
    IF _N_ = 1 THEN SET OutliersBathrooms;
    IQR = Q3_bathrooms - Q1_bathrooms;
    LowerBound = Q1_bathrooms - 1.5 * IQR;
    UpperBound = Q3_bathrooms + 1.5 * IQR;
    IF bathrooms < LowerBound OR bathrooms > UpperBound THEN DO;
        ObsNum = _N_;
        OutlierValue = bathrooms;
        OUTPUT;
    END;
    DROP IQR LowerBound UpperBound Q1_bathrooms Q3_bathrooms;
RUN;

/* Print detected outliers */
PROC PRINT DATA=OutliersListBathrooms;
RUN;

/* Notice that the min value is 0 which is illogical for a house to have 0 bathrooms */
/* Calculate the mode (most frequent value) for the 'bathrooms' variable */
proc freq data=house;
    tables bathrooms;
    where bathrooms ne 0; /* Exclude observations where bathrooms is 0 */
run;
