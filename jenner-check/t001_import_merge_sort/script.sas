/* Adapted from Super_Bowl.sas (Rebecca-Calhoun/sas_graduate_projects) */
/* Original: FILENAME REFFILE '/home/u63794279/sasuser.v94/NFL_new.csv'; */
/* Original: FILENAME CONFREF '/home/u63794279/sasuser.v94/Conferences.xlsx'; */
/* Adaptation: hardcoded absolute paths -> a small mock CSV written by an
   inline DATA _null_ step (so this bundle is fully self-contained -- the
   runner uploads only script text, not files) with the same column shape
   as a slice of NFL_new.csv, then read back with the author's exact
   PROC IMPORT; xlsx source -> inline datalines carrying the same
   Team/City/State/Conference columns, since the xlsx importer isn't
   needed to exercise the merge/sort logic itself. */

data _null_;
    file './mock_nfl.csv';
    put 'Team,Season,off_pass_td,off_int,def_sacks,def_pass_int_made,made_playoffs,championship_win,normalized_power_rank';
    put 'Chiefs,2022,114,71,343,135,1,0,0.066667';
    put 'Chiefs,2023,290,367,271,58,0,0,0.111111';
    put 'Chiefs,2024,270,310,229,67,1,1,0.032258';
    put 'Eagles,2022,1,199,125,41,0,0,0.142857';
    put 'Eagles,2023,107,367,179,107,0,0,0.125';
    put 'Eagles,2024,55,305,263,215,1,1,0.076923';
    put '49ers,2022,75,335,356,266,1,0,0.03125';
    put '49ers,2023,370,84,346,386,0,0,0.043478';
    put '49ers,2024,331,174,339,249,1,1,0.083333';
    put 'Ravens,2022,301,389,135,76,1,0,0.066667';
    put 'Ravens,2023,58,278,45,295,1,0,0.071429';
    put 'Ravens,2024,357,248,197,136,0,0,0.2';
    put 'Bills,2022,354,203,353,210,1,0,0.25';
    put 'Bills,2023,117,310,241,173,1,0,0.142857';
    put 'Bills,2024,343,380,215,289,1,0,0.5';
    put 'Cowboys,2022,55,251,147,48,0,0,0.035714';
    put 'Cowboys,2023,329,285,154,386,1,0,0.038462';
    put 'Cowboys,2024,160,294,321,372,1,0,0.166667';
run;

FILENAME REFFILE './mock_nfl.csv';

PROC IMPORT DATAFILE=REFFILE
            OUT=NFL
            DBMS=csv
            REPLACE;
    GETNAMES=YES;
RUN;

PROC CONTENTS DATA=NFL;
RUN;

proc print data=NFL;
run;

data conferences;
    length Team $10 City $20 State $6 Conference $10 Conference_Type $3 Conference_Region $5;
    input Team $ City $ State $ Conference $ Conference_Type $ Conference_Region $;
    datalines;
Chiefs Kansas_City MO AFC_West AFC West
Eagles Philadelphia PA NFC_East NFC East
49ers San_Francisco CA NFC_West NFC West
Ravens Baltimore MD AFC_North AFC North
Bills Buffalo NY AFC_East AFC East
Cowboys Dallas TX NFC_East NFC East
;
run;

/*sort both datasets*/
proc sort data=NFL; by Team; run;
proc sort data=conferences; by Team; run;

/*merge both datasets*/
data NFL_merge;
    merge NFL(in=a) conferences(in=b);
    by Team;
    if a;
run;

proc contents data=NFL_merge;
run;

proc print data=NFL_merge;
run;

proc sort data=NFL_merge;
    by Team Season;
run;

proc print data=NFL_merge;
    title "NFL_merge sorted by Team Season";
run;
