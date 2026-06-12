/* Inline mock data representing SRG consumer wellness survey structure.
   The original Book2.xlsx is proprietary SRG data (NDA). */
data data;
    infile datalines dsd;
    input POINTS Sex $ Age Domestic_beer Imported_Beer Craft_Beer
          Sparkling_Wine Red_Wine White_Wine Scotch Gin Bourbon
          Vodka Rum Tequila alcohol_consumption
          cooking_score Marriage_status $ Education $ Race $
          employement $ weight__lb_ Height__Inches_;
    datalines;
5,Male,34,3,2,4,1,2,1,0,0,1,3,1,2,12,4,Married,Bachelor,White,Full-time,185,70
4,Female,28,1,3,2,2,4,3,0,1,0,2,0,1,9,5,Single,Masters,Asian,Full-time,130,64
6,Male,45,4,1,3,0,1,0,2,0,2,1,2,3,15,3,Married,Bachelor,White,Full-time,200,72
3,Female,52,0,0,1,3,5,4,0,0,0,0,0,0,5,6,Married,PhD,White,Full-time,145,65
7,Male,38,2,2,3,1,2,2,1,1,1,2,1,2,10,5,Married,Masters,Asian,Full-time,175,68
2,Female,23,0,1,1,2,2,3,0,1,0,3,0,1,7,4,Single,Bachelor,Hispanic,Part-time,118,62
5,Male,41,3,3,4,0,1,0,0,0,2,2,2,2,11,4,Married,Bachelor,Black,Full-time,190,71
6,Female,36,0,2,2,4,4,5,0,0,0,1,0,0,8,6,Single,Masters,White,Full-time,135,66
4,Male,29,2,2,3,1,2,1,1,0,1,2,1,2,9,4,Single,Bachelor,Asian,Full-time,160,69
5,Female,47,1,1,2,2,3,3,0,0,0,1,0,1,6,5,Married,Masters,White,Full-time,155,63
6,Male,55,3,2,3,0,1,0,1,0,2,1,1,2,13,3,Married,Bachelor,White,Full-time,210,73
3,Female,31,0,0,1,3,4,4,0,1,0,0,0,0,4,6,Single,PhD,Asian,Full-time,125,61
7,Male,43,4,3,4,1,2,1,2,1,2,2,2,3,16,5,Married,Masters,White,Full-time,195,72
4,Female,26,1,2,2,2,3,3,0,0,0,2,0,1,8,5,Single,Bachelor,Hispanic,Full-time,122,64
5,Male,39,2,2,3,1,2,2,0,0,1,2,1,2,10,4,Married,Bachelor,Black,Full-time,178,70
6,Female,33,0,1,2,3,4,4,0,0,0,1,0,0,7,6,Single,Masters,Asian,Full-time,132,65
4,Male,50,3,2,3,0,1,0,1,0,1,1,1,2,11,3,Married,Bachelor,White,Full-time,205,74
5,Female,42,1,2,2,2,3,3,0,1,0,2,0,1,8,5,Married,Masters,White,Full-time,148,66
6,Male,37,4,3,4,1,2,1,2,0,2,2,2,3,15,5,Married,PhD,White,Full-time,188,71
3,Female,24,0,0,1,2,3,3,0,0,0,0,0,0,3,5,Single,Bachelor,Hispanic,Part-time,110,60
;

/* 70/30 split for model validation */
proc surveyselect data=data out=data_sampled outall samprate=0.7 seed=2;
run;

data data_train data_test;
    set data_sampled;
    if selected then output data_train;
    else output data_test;
run;

/* LASSO variable selection: predict wellness score (POINTS)
   from sex, age, and 12 alcohol consumption variables —
   mirrors the core model in code.sas */
proc glmselect data=data_train testdata=data_test seed=2 plots=none;
    class Sex(split);
    model POINTS = Sex Age Domestic_beer Imported_Beer Craft_Beer
                   Sparkling_Wine Red_Wine White_Wine Scotch
                   Gin Bourbon Vodka Rum Tequila
                   /selection=lasso(choose=cv stop=none)
                   cvmethod=random(5) showpvalues;
    performance buildsscp=incremental;
run;
