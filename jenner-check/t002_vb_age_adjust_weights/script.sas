/* Stand-in for covid.populations_allcounties_allages (county, age, total) */;
DATA covid_populations_allcounties_allages;
	input county :$12. age total;
	datalines;
Adams 2 3001
Adams 7 1833
Adams 15 4979
Adams 25 2731
Adams 35 8917
Adams 45 8164
Adams 55 8537
Adams 65 7019
Adams 75 4239
Adams 85 2337
Boulder 2 8793
Boulder 7 1264
Boulder 15 7186
Boulder 25 7890
Boulder 35 834
Boulder 45 8097
Boulder 55 5163
Boulder 65 4548
Boulder 75 2474
Boulder 85 6000
Denver 2 1301
Denver 7 1165
Denver 15 1216
Denver 25 950
Denver 35 7045
Denver 45 4348
Denver 55 7715
Denver 65 1275
Denver 75 4432
Denver 85 7974
;
RUN;
/* (8B) POPULATION WEIGHTS */;

DATA weights;
	set covid_populations_allcounties_allages;
	format age_group $25.;
	if age >= 0 and age <= 4 then age_Group = '<5'; 
		else if age >=5 and age <= 11 then age_Group = '5-11'; 
		else if age >= 12 and age <= 19 then age_Group = '12-19'; 
		else if age >= 20 and age <= 29 then age_Group = '20-29';
		else if age >= 30 and age <= 39 then age_Group = '30-39';
		else if age >= 40 and age <= 49 then age_Group = '40-49';
		else if age >= 50 and age <= 59 then age_Group = '50-59';
		else if age >= 60 and age <= 69 then age_Group = '60-69';
		else if age >= 70 and age <= 79 then age_Group = '70-79';
		else if age >= 80 then age_Group = '80+';
RUN; 

PROC SQL; 
	create table sum_population_weights as
 	select 	county,
			total,
			age_group, 

	sum(total) as total_age_group

	FROM work.weights
	GROUP BY age_group;
QUIT; 

DATA Pop_weights;
	set sum_population_weights;
	by age_group;

	if first.age_group then output; 
	drop county total;
RUN; 

PROC SQL; 
	create table sum_population_weights as
 	select 	age_group,
			total_age_group,

	sum(total_age_group) as total_pop

	FROM work.pop_weights;
	
QUIT; 

DATA Weights_calc;
	set sum_population_weights; 

	weight = total_age_group/total_pop;
RUN; 

PROC PRINT data=weights_calc; RUN;
