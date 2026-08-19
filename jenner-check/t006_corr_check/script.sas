/* Adapted from Super_Bowl.sas (Rebecca-Calhoun/sas_graduate_projects) */
/* Author's PROC CORR sanity check ("none extremely corr, leave as is") on the
   final lag_* predictor set that feeds the Firth model, run against a
   self-contained inline mock dataset via the same array-lag DATA step used
   elsewhere in the file. Comment preserved verbatim. */

data NFL_merge;
    input Team $ Season def_fum_td off_3rd_md def_pass_td_allowed def_fum_recovered
        def_rush_40plus_allowed normalized_power_rank;
    datalines;
Chiefs 2022 189 79 309 373 295 0.066667
Chiefs 2023 82 197 369 29 369 0.111111
Chiefs 2024 98 34 276 50 216 0.032258
Eagles 2022 67 34 317 270 67 0.142857
Eagles 2023 113 189 183 35 90 0.125
Eagles 2024 337 259 98 115 146 0.076923
49ers 2022 199 380 398 199 70 0.03125
49ers 2023 13 9 20 52 111 0.043478
49ers 2024 354 384 93 169 123 0.083333
Ravens 2022 106 244 77 209 397 0.066667
Ravens 2023 281 13 137 277 251 0.071429
Ravens 2024 242 306 259 51 170 0.2
Bills 2022 153 14 271 292 118 0.25
Bills 2023 55 187 382 237 187 0.142857
Bills 2024 26 339 64 303 141 0.5
Cowboys 2022 216 110 373 246 221 0.035714
Cowboys 2023 28 159 80 254 386 0.038462
Cowboys 2024 325 39 179 302 388 0.166667
;
run;

proc sort data=NFL_merge; by Team Season; run;

data NFL_lag;
    set NFL_merge;
    by Team Season;

    array orig_vars {*}
        def_fum_td off_3rd_md def_pass_td_allowed def_fum_recovered def_rush_40plus_allowed;

    array lag_vars {*}
        lag_def_fum_td lag_off_3rd_md lag_def_pass_td_allowed lag_def_fum_recovered lag_def_rush_40plus_allowed;

    array temp_vars {5} _temporary_;

    do i = 1 to dim(orig_vars);
        temp_vars{i} = lag(orig_vars{i});
        if first.Team then lag_vars{i} = .;
        else lag_vars{i} = temp_vars{i};
    end;

    drop i;
run;

/*check for correlation*/
proc corr data=NFL_lag;
var
normalized_power_rank
lag_def_fum_td
lag_off_3rd_md
lag_def_pass_td_allowed
lag_def_fum_recovered
lag_def_rush_40plus_allowed;
run;

/*none extremely corr, leave as is*/
