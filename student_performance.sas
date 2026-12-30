/* Student performance report: merge, transform and summarise three class datasets */

/* Change this to the folder that contains the .sas7bdat files */
libname data '/path/to/data';

proc sort data=data.class_teachers  out=teachers;  by name; run;
proc sort data=data.class_birthdate out=birthdate; by name; run;
proc sort data=data.class_quiz      out=quiz;      by name; run;

data class_complete;
    merge teachers birthdate quiz;
    by name;

    length subject_id $ 20 teacher_abbr $ 3 quiz_c1-quiz_c5 $ 25;
    subject_id   = catx("_", name, age);
    teacher_abbr = substr(teacher, 1, 3);
    height_m     = height / 39.37;    /* inches to metres */
    weight_kg    = weight / 2.205;    /* pounds to kilograms */

    array quizzes[5] quiz1-quiz5;
    array quiz_chars[5] quiz_c1-quiz_c5;
    do i = 1 to 5;
        /* Professor Smith takes 0.5 points off each quiz */
        if upcase(teacher) = 'SMITH' and not missing(quizzes[i])
            then quizzes[i] = quizzes[i] - 0.5;

        select;
            when (missing(quizzes[i])) quiz_chars[i] = 'Absent';
            when (quizzes[i] < 5.5)    quiz_chars[i] = 'Not good at all';
            when (quizzes[i] < 6.5)    quiz_chars[i] = 'Not very good';
            when (quizzes[i] < 7.5)    quiz_chars[i] = 'Neither good nor bad';
            when (quizzes[i] < 9)      quiz_chars[i] = 'Fairly good';
            when (quizzes[i] < 10)     quiz_chars[i] = 'Very good';
            otherwise                  quiz_chars[i] = 'Excellent';
        end;
    end;
    drop i;

    mean_quiz = mean(of quiz1-quiz5);    /* missing quizzes are ignored */
    length gradestudent $ 4;
    if mean_quiz >= 7 then gradestudent = 'High';
    else gradestudent = 'Low';

    format birthdate ddmmyy10. mean_quiz 5.2 height_m weight_kg 6.2;
    label height_m = 'Height (m)' weight_kg = 'Weight (kg)';
run;

ods pdf file='class_report.pdf';

title 'Class Report: Student Performance';
proc print data=class_complete label noobs;
    var subject_id gender age birthdate height_m weight_kg teacher_abbr
        quiz1-quiz5 quiz_c1-quiz_c5 mean_quiz;
run;

title 'Mean Quiz Score by Gender';
proc means data=class_complete min max mean var maxdec=2;
    class gender;
    var mean_quiz;
run;

title 'Gender by Performance Level';
proc freq data=class_complete;
    tables gender*gradestudent / chisq;
run;

ods pdf close;
title;
